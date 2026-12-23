import assert from 'node:assert/strict';
import { Readable } from 'node:stream';
import { test } from 'node:test';
import { createAuthHandler } from '../src/auth.js';

const user = {
  id: '00000000-0000-4000-8000-000000000001',
  email: 'test@example.com',
  user_metadata: { full_name: 'Test User' },
};

const createHandler = () => createAuthHandler(
  new URL('https://project.supabase.co'), 'publishable-key',
  (response, status, body) => Object.assign(response, { status, body }),
);

async function request(handler, method, path, { token, body } = {}) {
  const response = {};
  const request = Readable.from(body ? [Buffer.from(JSON.stringify(body))] : []);
  Object.assign(request, {
    method,
    headers: {
      'content-type': 'application/json',
      ...(token && { authorization: 'Bearer ' + token }),
    },
  });
  await handler(request, response, path);
  return response;
}

test('me reads the name and email from Auth and restores the saved salary', async (t) => {
  let authUser = user;
  let salary = null;
  t.mock.method(globalThis, 'fetch', async (url, options) => {
    assert.equal(options.headers.Authorization, 'Bearer signed-in');
    if (url.pathname === '/auth/v1/user') return Response.json(authUser);
    assert.equal(url.pathname, '/rest/v1/salaries');
    if (options.method === 'GET') {
      assert.equal(url.searchParams.get('user_id'), 'eq.' + user.id);
      assert.equal(url.searchParams.get('select'), 'amount_minor,currency_code,payday,repeats_monthly,next_due_on');
      return Response.json(salary ? [salary] : []);
    }
    assert.equal(options.method, 'POST');
    const payload = JSON.parse(options.body);
    assert.equal(payload.user_id, user.id);
    assert.match(options.headers.Prefer, /merge-duplicates/);
    salary = payload;
    return Response.json([salary], { status: 201 });
  });

  const handler = createHandler();
  const token = 'signed-in';
  const initial = await request(handler, 'GET', '/api/v1/me', { token });
  assert.deepEqual(initial, {
    status: 200,
    body: { id: user.id, name: 'Test User', email: user.email, salary: null },
  });

  const settings = { amountMinor: 105099, currencyCode: 'AZN', payday: 17, repeatsMonthly: false };
  const saved = await request(handler, 'PUT', '/api/v1/me/salary', {
    token, body: { ...settings, user_id: 'client-supplied-id' },
  });
  assert.deepEqual(saved, { status: 200, body: settings });
  salary = { ...salary, repeats_monthly: true, next_due_on: '2027-01-17' };
  authUser = { ...user, email: 'updated@example.com', user_metadata: { full_name: 'Updated Name' } };
  const restored = await request(handler, 'GET', '/api/v1/me', { token });
  assert.deepEqual(restored, {
    status: 200,
    body: { id: user.id, name: 'Updated Name', email: 'updated@example.com', salary: { ...settings, repeatsMonthly: true, nextDueOn: '2027-01-17' } },
  });
});

test('me rejects unauthenticated requests and invalid salary values', async (t) => {
  const upstream = t.mock.method(globalThis, 'fetch', async () =>
    Response.json({ error_code: 'bad_jwt' }, { status: 401 }));
  const handler = createHandler();
  const unauthenticated = await request(handler, 'GET', '/api/v1/me');
  const invalid = await request(handler, 'PUT', '/api/v1/me/salary', {
    token: 'signed-in',
    body: { amountMinor: 0, currencyCode: 'AZN', payday: 1, repeatsMonthly: true },
  });
  assert.equal(unauthenticated.status, 401);
  assert.equal(invalid.status, 400);
  assert.equal(upstream.mock.callCount(), 0);

  const expired = await request(handler, 'GET', '/api/v1/me', { token: 'expired' });
  assert.deepEqual(expired, { status: 401, body: { error: 'session_expired' } });
  assert.equal(upstream.mock.callCount(), 1);
});

test('name edits preserve the spelling and update Auth metadata for the signed-in user only', async (t) => {
  const originalName = 'ilham əliyev-şirvanlı';
  let metadata = { name: originalName, full_name: originalName, locale: 'az-AZ' };
  const googleUser = { ...user, app_metadata: { provider: 'google' } };
  const upstream = t.mock.method(globalThis, 'fetch', async (url, options) => {
    assert.equal(options.headers.Authorization, 'Bearer signed-in');
    if (url.pathname === '/rest/v1/salaries') return Response.json([]);
    assert.equal(url.pathname, '/auth/v1/user');
    if (options.method === 'PUT') {
      const body = JSON.parse(options.body);
      assert.deepEqual(body, {
        data: { name: 'iLham Əliyev', full_name: 'iLham Əliyev', display_name: 'iLham Əliyev' },
      });
      metadata = { ...metadata, ...body.data };
    }
    return Response.json({ ...googleUser, user_metadata: metadata });
  });

  const handler = createHandler();
  const token = 'signed-in';
  const path = '/api/v1/me/name';
  assert.equal((await request(handler, 'PUT', path, { token, body: { name: ' ' } })).status, 400);
  assert.equal((await request(handler, 'PUT', path, { body: { name: 'Another name' } })).status, 401);
  assert.equal(upstream.mock.callCount(), 0);

  const initial = await request(handler, 'GET', '/api/v1/me', { token });
  assert.equal(initial.body.name, 'İlham Əliyev-Şirvanlı');
  const saved = await request(handler, 'PUT', path, {
    token,
    body: { name: '  iLham Əliyev  ', email: 'other@example.com', user_id: 'someone-else' },
  });
  assert.deepEqual(saved, { status: 200, body: { name: 'iLham Əliyev' } });
  const restored = await request(handler, 'GET', '/api/v1/me', { token });
  assert.equal(restored.body.name, 'iLham Əliyev');
  assert.equal(restored.body.email, user.email);

  // A later Google sign-in can return the original provider name again.
  metadata = { ...metadata, name: originalName, full_name: originalName };
  const nextLogin = await request(handler, 'GET', '/api/v1/me', { token });
  assert.equal(nextLogin.body.name, 'iLham Əliyev');
});

test('name edits require Auth to confirm all three name fields', async (t) => {
  const handler = createHandler();
  let metadata;
  t.mock.method(globalThis, 'fetch', async () => Response.json({ ...user, user_metadata: metadata }));
  for (const key of ['name', 'full_name', 'display_name']) {
    metadata = { name: 'Əli', full_name: 'Əli', display_name: 'Əli', [key]: 'Old name' };
    const result = await request(handler, 'PUT', '/api/v1/me/name', {
      token: 'signed-in', body: { name: 'Əli' },
    });
    assert.deepEqual(result, { status: 503, body: { error: 'auth_unavailable' } });
  }
});
