import assert from 'node:assert/strict';
import { Readable } from 'node:stream';
import { test } from 'node:test';
import { appLinkForCallback } from '../auth-design/callback-link.js';
import { createAuthHandler } from '../src/auth.js';
import { emailRedirectsFor } from '../src/auth-callbacks.js';

function captureResponse() {
  return {
    writeHead(status, headers) {
      Object.assign(this, { status, headers });
      return this;
    },
    end(body) {
      this.body = body;
    },
  };
}

test('email callbacks use the configured hosted origin', () => {
  assert.deepEqual(emailRedirectsFor('https://finmanage.example'), {
    confirm: 'https://finmanage.example/auth/email-confirmed',
    reset: 'https://finmanage.example/auth/reset-password',
  });
  assert.throws(() => emailRedirectsFor('http://finmanage.example'));
});

test('confirmation opens sign-in without forwarding the confirmation code', () => {
  const query = new URLSearchParams('code=test-confirmation-code');
  assert.equal(appLinkForCallback('/auth/email-confirmed', query),
    'com.example.finmanage://auth/email-confirmed');
});

test('recovery forwards only the PKCE code to the app', () => {
  const query = new URLSearchParams('code=test-recovery-code&extra=ignored');
  assert.equal(appLinkForCallback('/auth/reset-password', query),
    'com.example.finmanage://auth/reset?code=test-recovery-code');
});

test('hosted callbacks reject missing, repeated and failed codes', () => {
  for (const [path, query] of [
    ['/auth/email-confirmed', ''],
    ['/auth/reset-password', 'code=first&code=second'],
    ['/auth/reset-password', 'code=present&error_code=otp_expired'],
  ]) {
    assert.equal(appLinkForCallback(path, new URLSearchParams(query)), null);
  }
});

test('the hosted callback handles browser fragments without reflecting errors', () => {
  const query = new URLSearchParams('code=test-recovery-code');
  const fragment = new URLSearchParams('error_code=otp_expired');
  assert.equal(appLinkForCallback('/auth/reset-password', query, fragment), null);
  assert.equal(appLinkForCallback('/unknown', query), null);
});

test('signup and recovery ask Supabase to return to the configured pages', async (t) => {
  const upstream = t.mock.method(globalThis, 'fetch', async () => Response.json({}));
  const sendJson = (response, status) => response.writeHead(status).end();
  const handler = createAuthHandler(new URL('https://project.supabase.co'), 'test-key', sendJson,
    emailRedirectsFor('https://finmanage.example'));

  for (const [route, body, upstreamPath, page, status] of [
    ['register', { name: 'Test', email: 'test@example.com', password: 'test-pass' },
      'signup', 'email-confirmed', 202],
    ['password-reset/request', { email: 'test@example.com', challenge: 'a'.repeat(43) },
      'recover', 'reset-password', 204],
  ]) {
    const path = '/api/v1/auth/' + route;
    const request = Readable.from([Buffer.from(JSON.stringify(body))]);
    Object.assign(request, { method: 'POST', headers: { 'content-type': 'application/json' } });
    const response = captureResponse();
    await handler(request, response, path);

    const [upstreamUrl, options] = upstream.mock.calls.at(-1).arguments;
    assert.equal(upstreamUrl.pathname, '/auth/v1/' + upstreamPath);
    assert.equal(upstreamUrl.searchParams.get('redirect_to'), 'https://finmanage.example/auth/' + page);
    assert.equal(JSON.parse(options.body).code_challenge_method, 's256');
    assert.equal(response.status, status);
  }
});

test('native Google sign-in exchanges Google credentials for a Supabase session', async (t) => {
  const upstream = t.mock.method(globalThis, 'fetch', async () => Response.json({
    user: {
      id: 'account', email: 'test@example.com', app_metadata: { provider: 'google' },
      user_metadata: { full_name: 'murad əliyev' },
    },
    access_token: 'session-access',
    refresh_token: 'session-refresh',
  }));
  const sendJson = (response, status, body) => response.writeHead(status).end(body);
  const handleAuth = createAuthHandler(new URL('https://project.supabase.co'), 'test-key', sendJson);

  const path = '/api/v1/auth/google/sign-in';
  const headers = { 'content-type': 'application/json' };
  const invalid = Object.assign(Readable.from([Buffer.from('{"idToken":"invalid"}')]), {
    method: 'POST', headers,
  });
  const rejected = captureResponse();
  await handleAuth(invalid, rejected, path);
  assert.deepEqual(rejected.body, { error: 'invalid_request' });
  assert.equal(rejected.status, 400);
  assert.equal(upstream.mock.callCount(), 0);

  const request = Object.assign(Readable.from([Buffer.from(JSON.stringify({
    idToken: 'google.token.signature', accessToken: 'google-access',
  }))]), { method: 'POST', headers });
  const accepted = captureResponse();
  await handleAuth(request, accepted, path);

  const [url, options] = upstream.mock.calls[0].arguments;
  assert.equal(url.href, 'https://project.supabase.co/auth/v1/token?grant_type=id_token');
  assert.deepEqual(JSON.parse(options.body), {
    provider: 'google', id_token: 'google.token.signature', access_token: 'google-access',
  });
  assert.equal(accepted.status, 200);
  assert.deepEqual(accepted.body, {
    user: { id: 'account', email: 'test@example.com', name: 'Murad Əliyev' },
    accessToken: 'session-access',
    refreshToken: 'session-refresh',
  });
});
