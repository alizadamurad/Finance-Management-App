import { Readable } from 'node:stream';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createAuthHandler } from '../src/auth.js';

const id = 'cd310c03-f8c3-47c5-a55c-11054cda2890';
const account = 'd57d866e-b884-45c5-8d8e-7ab94dc3ee82';
const tx = { id, kind: 'expense', amountMinor: -1234, categoryCode: 'market', title: 'Ərzaq' };
const row = { account_id: account, id, kind: 'expense', amount_minor: -1234, category_code: 'market',
  title: 'Ərzaq', note: null, occurred_at: '2026-01-01T12:30:00.123456+00:00' };

function api(t, upstream) {
  const calls = [];
  t.mock.method(globalThis, 'fetch', async (url, options) => {
    calls.push({ url, options });
    const result = await upstream(url, options, calls.length);
    return result instanceof Response ? result : Response.json(result);
  });
  const handler = createAuthHandler(new URL('https://example.test'), 'test',
    (res, status, body) => Object.assign(res, { status, body }));
  return async (method, path, body, signedIn = true) => {
    const request = Readable.from(body ? [Buffer.from(JSON.stringify(body))] : []);
    request.method = method;
    request.url = '/api/v1/' + path;
    request.headers = { 'content-type': 'application/json', ...(signedIn && { authorization: 'Bearer session' }) };
    const res = {};
    await handler(request, res, request.url.split('?')[0]);
    return { ...res, calls };
  };
}

test('requires auth, validates fields, methods and cursor before forwarding writes', async t => {
  const run = api(t, () => []);
  assert.equal((await run('GET', 'account', null, false)).status, 401);
  assert.equal((await run('GET', 'transactions?cursor=abcd')).status, 400);
  assert.equal((await run('GET', 'transactions?limit=101')).status, 400);
  assert.equal((await run('PATCH', 'transactions/' + id, { voided_at: null })).status, 400);
  assert.equal((await run('PATCH', 'transactions/' + id, { amountMinor: 1.2 })).status, 400);
  assert.equal((await run('DELETE', 'transactions/not-uuid')).status, 400);
  assert.equal((await run('POST', 'categories')).status, 405);
  assert.equal((await run('POST', 'transactions', { ...tx, amountMinor: 100 })).status, 400);
  assert.equal((await run('POST', 'account/adjust', { id, targetBalanceMinor: 0.123 })).status, 400);
  assert.equal((await run('POST', 'account/setup', {})).calls.length, 0);
});

test('setup posts a single invoker RPC without client-supplied user ID', async t => {
  const run = api(t, () => account);
  const salary = { amountMinor: 80000, payday: 7, repeatsMonthly: false, currencyCode: 'AZN' };
  const result = await run('POST', 'account/setup', { ...salary, openingBalanceMinor: 500, id, userId: id });
  assert.equal(result.status, 201);
  assert.deepEqual(result.body, salary);
  const [{ url, options }] = result.calls;
  assert.equal(url.pathname, '/rest/v1/rpc/setup_finance');
  assert.equal(options.headers.Authorization, 'Bearer session');
  assert.deepEqual(JSON.parse(options.body), { p_amount_minor: 80000, p_payday: 7, p_currency_code: 'AZN',
    p_repeats_monthly: false, p_opening_minor: 500, p_id: id });
});

test('reads account and catalog and updates only display currency', async t => {
  const run = api(t, url => ({
    accounts: [{ id: account, balance_minor: -300, debts: [], savings_goals: [], subscriptions: [planRow] }],
    user_settings: [{ currency_code: 'AZN', daily_limit_minor: 2045 }],
    categories: [{ code: 'market', direction: 'expense', kind: 'expense' }],
  })[url.pathname.split('/').at(-1)]);
  assert.deepEqual((await run('GET','account')).body, { id: account, balanceMinor: -300,
    currencyCode: 'AZN', dailyLimitMinor: 2045, debts: [], savingsGoals: [], subscriptions: [{ ...plan, active: true }] });
  assert.equal((await run('GET','categories')).body.categories[0].code, 'market');
  const saved = await run('PATCH','account/settings',{ currencyCode: 'AZN', user_id: id });
  assert.deepEqual(JSON.parse(saved.calls.at(-1).options.body), { currency_code: 'AZN' });
});

test('limit updates preserve other settings, validate minor units and support clearing', async t => {
  const run = api(t, (_, opts) => [JSON.parse(opts.body)]);
  for (const dailyLimitMinor of [-1, 1.1, '5', null, 100000000000]) {
    assert.equal((await run('PATCH', 'account/settings', { dailyLimitMinor })).status, 400);
  }
  for (const dailyLimitMinor of [2045, 0]) {
    const result = await run('PATCH', 'account/settings', { dailyLimitMinor, user_id: id });
    assert.equal(result.body.dailyLimitMinor, dailyLimitMinor);
    assert.deepEqual(JSON.parse(result.calls.at(-1).options.body), { daily_limit_minor: dailyLimitMinor });
  }
});

test('goals and debts restrict edits and archive without deleting history', async t => {
  const run = api(t, (url, opts) => url.pathname.endsWith('accounts') ? [{ id: account }] : [JSON.parse(opts.body)]);
  const goal = { id, title: 'Home', iconKey: 'home', targetMinor: 200, savedMinor: 50 };
  const loan = { id, title: 'Loan', receivable: false, totalMinor: 450, paidMinor: 25, dueDate: '2027-01-15' };
  assert.equal((await run('POST', 'debts', { ...loan, paidMinor: 451 })).status, 400);
  assert.equal((await run('POST', 'debts', { ...loan, dueDate: '2027-02-30' })).status, 400);
  assert.equal((await run('POST', 'savings-goals', { ...goal, iconKey: 'bad' })).status, 400);
  assert.equal((await run('POST', 'savings-goals', goal)).body.savedMinor, 50);
  assert.equal((await run('POST', 'debts', loan)).body.paidMinor, 25);
  for (const [resource, item] of [['savings-goals', goal], ['debts', loan]]) {
    assert.equal((await run('PATCH', resource + '/' + id, item)).status, 400);
    const saved = await run('DELETE', resource + '/' + id);
    assert.equal(saved.calls.at(-1).options.method, 'PATCH');
    assert.deepEqual(JSON.parse(saved.calls.at(-1).options.body), { archived_at: 'now' });
  }
});

test('linked amounts use a single ledger write and map back to their source', async t => {
  const run = api(t, (url, opts) => url.pathname.endsWith('accounts') ? [{ id: account }] : [JSON.parse(opts.body)]);
  for (const [kind, amountMinor, expected] of [['debt', -1, 'debt_payment'], ['debt', 1, 'debt_collection'],
    ['savings', -2, 'savings_deposit'], ['savings', 2, 'savings_withdrawal']]) {
    const result = await run('POST', 'transactions', { kind, amountMinor, id, sourceId: id });
    const saved = JSON.parse(result.calls.at(-1).options.body);
    assert.equal(saved.account_id, account);
    assert.equal(saved.kind, expected);
    assert.equal(result.body.sourceId, id);
    assert.equal(result.body.kind, kind);
  }
});

test('create, edit, void and correction use the account and an explicit column allow-list', async t => {
  const run = api(t, url => url.pathname.endsWith('accounts') ? [{ id: account }] : [row]);
  const created = await run('POST', 'transactions', { ...tx, account_id: id, voided_at: 'now' });
  assert.equal(created.status, 201);
  assert.equal(created.body.title, 'Ərzaq');
  assert.deepEqual(JSON.parse(created.calls.at(-1).options.body),
    { account_id: account, id, kind: 'expense', category_code: 'market', amount_minor: -1234, title: 'Ərzaq' });
  const edited = await run('PATCH','transactions/' + id, { title: null, account_id: id });
  assert.deepEqual(JSON.parse(edited.calls.at(-1).options.body), { title: null });
  const removed = await run('DELETE','transactions/' + id);
  const last = removed.calls.at(-1);
  assert.equal(last.options.method,'PATCH');
  assert.equal(last.url.searchParams.get('voided_at'),'is.null');
  assert.equal(last.url.searchParams.get('id'),'eq.' + id);
  assert.deepEqual(JSON.parse(last.options.body), { voided_at: 'now' });
  const adjusted = await run('POST', 'account/adjust', { id, targetBalanceMinor: -125 });
  assert.deepEqual(JSON.parse(adjusted.calls.at(-1).options.body),
    { account_id: account, id, kind: 'balance_adjustment', target_balance_minor: -125 });
  assert.ok(adjusted.calls.every(c => c.options.headers.Authorization === 'Bearer session'));
});

test('restore only updates the original voided row with the caller session', async t => {
  const run = api(t, (_, __, n) => n === 1 ? [row] : []);
  const path = 'transactions/' + id + '/restore';
  assert.equal((await run('POST', path, {}, false)).status, 401);
  assert.equal((await run('DELETE', path)).status, 405);
  assert.equal((await run('POST', path, { amountMinor: -100 })).status, 400);
  const restored = await run('POST', path, {});
  assert.equal(restored.status, 200);
  assert.equal(restored.body.id, id);
  assert.equal(restored.calls.length, 1);
  const [{ url, options }] = restored.calls;
  assert.equal(url.pathname, '/rest/v1/transactions');
  assert.equal(url.searchParams.get('id'), 'eq.' + id);
  assert.equal(url.searchParams.get('voided_at'), 'not.is.null');
  assert.equal(options.method, 'PATCH');
  assert.equal(options.headers.Authorization, 'Bearer session');
  assert.deepEqual(JSON.parse(options.body), { voided_at: null });
  assert.equal((await run('POST', path, {})).status, 404);
});

test('cursor preserves microseconds and ID for equal timestamps', async t => {
  const run = api(t, (_, __, n) => n === 1 ? [row, { ...row, id: account }] : [{ ...row, id: account }]);
  const page = await run('GET', 'transactions?limit=1');
  assert.equal(page.body.items.length, 1);
  assert.equal(page.calls[0].url.searchParams.get('limit'), '2');
  assert.equal(page.calls[0].url.searchParams.get('voided_at'), 'is.null');
  const next = await run('GET', 'transactions?limit=1&cursor=' + page.body.nextCursor);
  assert.equal(next.body.nextCursor, null);
  assert.equal(next.calls.at(-1).url.searchParams.get('or'),
    '(occurred_at.lt.' + row.occurred_at + ',and(occurred_at.eq.' + row.occurred_at + ',id.lt.' + id + '))');
});

test('identical retries return prior result while conflicts and hidden rows stay distinct', async t => {
  const run = api(t, (url, options) => {
    if (url.pathname.endsWith('accounts')) return [{ id: account }];
    if (options.method === 'POST') return Response.json({ code: '23505' }, { status: 409 });
    return options.method === 'GET' ? [row] : [];
  });
  assert.equal((await run('POST', 'transactions', tx)).body.id, id);
  assert.equal((await run('POST', 'transactions', { ...tx, amountMinor: -500 })).status, 409);
  assert.equal((await run('DELETE', 'transactions/' + id)).status, 404);
});

const plan = { id, name: 'Musiqi', amountMinor: 1299, cycle: 'monthly', renewDay: 31,
  category: 'digital', anchorDate: null };
const planRow = { id, name: 'Musiqi', amount_minor: 1299, cycle: 'monthly', renew_day: 31,
  category: 'digital', anchor_date: null, active: true };

test('subscription constraints, invalid schedules and missing auth are rejected before writes', async t => {
  const run = api(t, () => []);
  assert.equal((await run('POST', 'subscriptions', plan, false)).status, 401);
  for (const invalid of [{ amountMinor: 0 }, { amountMinor: 0.1 }, { amountMinor: 100000000000 },
    { name: '   ' }, { name: 'a'.repeat(121) }, { renewDay: 0 }, { renewDay: 32 }, { category: 'wrong' },
    { cycle: 'weekly' }, { cycle: 'yearly', anchorDate: '2027-02-29', renewDay: 29 },
    { cycle: 'weekly', anchorDate: '2026-12-29' }, { anchorDate: '2026-12-31' }, { active: true }]) {
    assert.equal((await run('POST', 'subscriptions', { ...plan, ...invalid })).status, 400);
  }
  assert.equal((await run('PATCH','subscriptions/' + id, { active: false, amountMinor: 100 })).status, 400);
  assert.equal((await run('DELETE','subscriptions/wrong')).calls.length, 0);
});

test('subscriptions use the authenticated account, separate active flag and return the deleted row', async t => {
  const run = api(t, (url, options) => {
    if (url.pathname === '/rest/v1/accounts') return [{ id: account }];
    assert.equal(url.pathname, '/rest/v1/subscriptions');
    assert.equal(options.headers.Prefer, 'return=representation');
    assert.equal(options.headers.Authorization, 'Bearer session');
    if (options.method !== 'POST') assert.equal(url.searchParams.get('id'), 'eq.' + id);
    return [{ ...planRow, ...(options.body && JSON.parse(options.body)) }];
  });
  const created = await run('POST', 'subscriptions', { ...plan, account_id: id });
  assert.equal(created.status, 201);
  assert.equal(JSON.parse(created.calls[1].options.body).account_id, account);
  assert.deepEqual(created.body, { ...plan, active: true });
  const path = 'subscriptions/' + id;
  const edited = await run('PATCH', path, { ...plan, cycle: 'quarterly', anchorDate: '2026-12-31' });
  assert.equal(edited.body.anchorDate, '2026-12-31');
  assert.equal('active' in JSON.parse(edited.calls.at(-1).options.body), false);
  for (const active of [false, true]) {
    const result = await run('PATCH', path, { active });
    assert.equal(result.body.active, active);
    assert.deepEqual(JSON.parse(result.calls.at(-1).options.body), { active });
  }
  const removed = await run('DELETE', path);
  assert.equal(removed.calls.at(-1).options.method, 'DELETE');
  assert.equal(removed.body.id, id);
});

test('subscription creation retries only match the same saved plan', async t => {
  const run = api(t, (url, options) => {
    if (url.pathname === '/rest/v1/accounts') return [{ id: account }];
    if (options.method === 'POST') return Response.json({ code: '23505' }, { status: 409 });
    return options.method === 'GET' ? [planRow] : [];
  });
  assert.equal((await run('POST', 'subscriptions', plan)).status, 201);
  assert.equal((await run('POST', 'subscriptions', { ...plan, name: 'Different' })).status, 409);
  assert.equal((await run('DELETE', 'subscriptions/' + id)).status, 404);
});

test('the server returns schedule dates without accepting client billing overrides', async t => {
  const run = api(t, (url, options) => {
    if (url.pathname === '/rest/v1/accounts') return [{ id: account }];
    assert.match(url.searchParams.get('select'), /next_due_on/);
    assert.equal('next_due_on' in JSON.parse(options.body), false);
    return [{ ...planRow, next_due_on: '2027-02-28' }];
  });
  const saved = await run('POST','subscriptions',{...plan, nextDueOn:'2026-01-01'});
  assert.equal(saved.body.nextDueOn, '2027-02-28');
});
