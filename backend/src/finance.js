import { isSalaryInput, supportedCurrencies } from './current-user.js';
import { accountItems, accountQuery, saveItem } from './savings-debts.js';
import { saveSubscription, subscription, subscriptionColumns } from './subscriptions.js';

const uuid = /^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/i;
const timestamp = /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(?:\.\d{1,6})?(?:Z|[+-]\d\d:\d\d)$/;
const columns = 'id,kind,amount_minor,category_code,title,note,occurred_at,savings_goal_id,debt_id';
const editable = ['income', 'expense', 'salary', 'subscription'];

export class FinanceError extends Error {
  constructor(status, code) {
    super(code);
    this.status = status;
  }
}

export function dataError(code) {
  if (code === '23505') return new FinanceError(409, 'already_recorded');
  if (code === '42501') return new FinanceError(403, 'forbidden');
  if (['23503', '23514', '23502', '22023', '22003', '22008', '22007', '22P02'].includes(code)) {
    return new FinanceError(400, 'invalid_request');
  }
  return new FinanceError(503, 'finance_unavailable');
}

function check(condition) {
  if (!condition) throw new FinanceError(400, 'invalid_request');
}

function idOf(value) {
  check(typeof value === 'string' && uuid.test(value));
  return value.toLowerCase();
}

function validTime(value) {
  return typeof value === 'string' && timestamp.test(value) && Number.isFinite(Date.parse(value));
}

function money(value) {
  check(Number.isSafeInteger(value));
  return value;
}

function entry(row) {
  if (!row) throw new FinanceError(404, 'transaction_not_found');
  return {
    id: row.id, kind: row.savings_goal_id ? 'savings' : row.debt_id ? 'debt' : row.kind,
    amountMinor: row.amount_minor,
    ...(row.savings_goal_id || row.debt_id ? { sourceId: row.savings_goal_id ?? row.debt_id } : {}),
    categoryCode: row.category_code, title: row.title, note: row.note,
    occurredAt: row.occurred_at,
  };
}

function fields(body) {
  const values = {};
  if ('categoryCode' in body) {
    check(typeof body.categoryCode === 'string' && /^[a-z_]{1,48}$/.test(body.categoryCode));
    values.category_code = body.categoryCode;
  }
  if ('amountMinor' in body) {
    check(money(body.amountMinor) !== 0);
    values.amount_minor = body.amountMinor;
  }
  if ('occurredAt' in body) {
    check(validTime(body.occurredAt) && Date.parse(body.occurredAt) <= Date.now());
    values.occurred_at = body.occurredAt;
  }
  for (const [field, max] of [['title', 120], ['note', 500]]) {
    if (!(field in body)) continue;
    const value = body[field];
    check(value == null || (typeof value === 'string' && [...value].length <= max));
    values[field] = value?.trim() || null;
  }
  check(Object.keys(values).length > 0);
  return values;
}

function pageOptions(url) {
  const params = new URLSearchParams(url.split('?')[1]);
  const limit = params.get('limit') ?? '30';
  check(/^(?:[1-9]\d?|100)$/.test(limit));
  const query = { select: columns, voided_at: 'is.null', order: 'occurred_at.desc,id.desc',
    limit: Number(limit) + 1 };
  if (params.has('cursor')) {
    const cursor = params.get('cursor');
    check(/^[A-Za-z0-9_-]{1,160}$/.test(cursor));
    const [time, id, ...extra] = Buffer.from(cursor, 'base64url').toString().split('|');
    check(validTime(time) && !extra.length);
    query.or = '(occurred_at.lt.' + time + ',and(occurred_at.eq.' + time + ',id.lt.' + idOf(id) + '))';
  }
  if (params.has('goalId')) query.savings_goal_id = 'eq.' + idOf(params.get('goalId'));
  if (params.has('debtId')) query.debt_id = 'eq.' + idOf(params.get('debtId'));
  return { limit: Number(limit), query };
}

async function record(data, body) {
  try {
    const [row] = await data('transactions', { select: columns }, body);
    return entry(row);
  } catch (error) {
    if (error.status !== 409) throw error;
    // A lost response is safe to retry only for exactly the same active entry.
    const [saved] = await data('transactions', {
      account_id: 'eq.' + body.account_id, id: 'eq.' + body.id, voided_at: 'is.null',
    });
    if (!saved || !Object.entries(body).every(([key, value]) =>
      key === 'occurred_at' ? Date.parse(saved[key]) === Date.parse(value) : saved[key] === value)) {
      throw error;
    }
    return entry(saved);
  }
}

const routes = {
  '/api/v1/account': ['GET'],
  '/api/v1/account/setup': ['POST'],
  '/api/v1/account/adjust': ['POST'],
  '/api/v1/account/settings': ['PATCH'],
  '/api/v1/categories': ['GET'],
  '/api/v1/transactions': ['GET', 'POST'],
};

export function createFinanceHandler({ callData, readBody, readBearer, sendJson }) {
  return async (request, response, path) => {
    const transaction = /^\/api\/v1\/transactions\/([^/]+)(\/restore)?$/.exec(path);
    const id = transaction?.[1];
    const restore = Boolean(transaction?.[2]);
    const item = /^\/api\/v1\/(savings-goals|debts|subscriptions)(?:\/([^/]+))?$/.exec(path);
    const allowed = restore ? ['POST'] : id || item?.[2] ? ['PATCH', 'DELETE'] : item ? ['POST'] : routes[path];
    if (!allowed) throw new FinanceError(404, 'not_found');
    const method = request.method;
    if (!allowed.includes(method)) {
      return sendJson(response, 405, { error: 'method_not_allowed' }, { Allow: allowed.join(', ') });
    }
    // PostgREST authenticates the caller's JWT. All rows are scoped by RLS.
    const accessToken = readBearer(request);
    const data = (table, params, body, verb = body ? 'POST' : 'GET') =>
      callData(table + '?' + new URLSearchParams(params), {
        accessToken, method: verb, body, prefer: body || verb === 'DELETE' ? 'return=representation' : undefined,
      });
    const send = (payload, status = 200) => sendJson(response, status, payload);
    const body = ['POST', 'PATCH'].includes(method) ? await readBody(request) : {};
    if (item) {
      const save = item[1] === 'subscriptions' ? saveSubscription : saveItem;
      const saved = await save({ data, check, idOf, method, resource: item[1], itemId: item[2], body });
      if (!saved) throw new FinanceError(404, 'not_found');
      return send(saved, method === 'POST' ? 201 : 200);
    }
    if (id) {
      const query = {
        id: 'eq.' + idOf(id), voided_at: restore ? 'not.is.null' : 'is.null', select: columns,
      };
      let changes;
      if (restore) {
        check(Object.keys(body).length === 0);
        changes = { voided_at: null };
      } else if (method === 'DELETE') {
        // PostgreSQL assigns the deletion time, independent of client clocks.
        changes = { voided_at: 'now' };
      } else {
        changes = fields(body);
      }
      const [row] = await data('transactions', query, changes, 'PATCH');
      return send(entry(row));
    }
    if (path === '/api/v1/categories') {
      return send({ categories: await data('categories', {
        select: 'code,kind,direction', order: 'direction,sort_order',
      }) });
    }
    if (path === '/api/v1/account/setup') {
      check(isSalaryInput(body));
      const { amountMinor, currencyCode, payday, repeatsMonthly } = body;
      await data('rpc/setup_finance', {}, {
        p_id: idOf(body.id), p_amount_minor: amountMinor, p_currency_code: currencyCode,
        p_payday: payday, p_repeats_monthly: repeatsMonthly,
        p_opening_minor: money(body.openingBalanceMinor),
      });
      return send({ amountMinor, currencyCode, payday, repeatsMonthly }, 201);
    }
    if (path === '/api/v1/account/settings') {
      const settings = {};
      if ('currencyCode' in body) {
        check(supportedCurrencies.has(body.currencyCode));
        settings.currency_code = body.currencyCode;
      }
      if ('dailyLimitMinor' in body) {
        const limit = money(body.dailyLimitMinor);
        check(limit >= 0 && limit <= 99999999999);
        settings.daily_limit_minor = limit;
      }
      check(Object.keys(settings).length);
      const [row] = await data('user_settings', { select: 'currency_code,daily_limit_minor', user_id: 'not.is.null' },
        settings, 'PATCH');
      if (!row) throw new FinanceError(404, 'account_not_found');
      return send({ currencyCode: row.currency_code, dailyLimitMinor: row.daily_limit_minor });
    }
    if (path === '/api/v1/transactions' && method === 'GET') {
      const { query, limit } = pageOptions(request.url);
      const rows = await data('transactions', query);
      const items = rows.slice(0, limit).map(entry);
      const last = items.at(-1);
      const nextCursor = rows.length > limit
        ? Buffer.from(last.occurredAt + '|' + last.id).toString('base64url') : null;
      return send({ items, nextCursor });
    }

    const adjustment = path === '/api/v1/account/adjust';
    let input;
    if (adjustment) {
      input = { id: idOf(body.id), kind: 'balance_adjustment', target_balance_minor: money(body.targetBalanceMinor) };
    } else if (method === 'POST' && ['savings', 'debt'].includes(body.kind)) {
      check(!('categoryCode' in body) && money(body.amountMinor) !== 0);
      const saving = body.kind === 'savings';
      const credit = body.amountMinor > 0;
      const kind = saving ? (credit ? 'savings_withdrawal' : 'savings_deposit')
        : (credit ? 'debt_collection' : 'debt_payment');
      input = { id: idOf(body.id), kind, ...fields(body),
        [saving ? 'savings_goal_id' : 'debt_id']: idOf(body.sourceId) };
    } else if (method === 'POST') {
      check(editable.includes(body.kind) && body.categoryCode && money(body.amountMinor) !== 0);
      check((body.amountMinor > 0) === ['salary', 'income'].includes(body.kind));
      input = { id: idOf(body.id), kind: body.kind, ...fields(body) };
    }
    const [account] = await data('accounts', path === '/api/v1/account' ? {
      ...accountQuery, select: accountQuery.select + ',subscriptions(' + subscriptionColumns + ')',
      'subscriptions.order': 'created_at.desc,id.desc',
    } : { select: 'id' });
    if (!account) throw new FinanceError(404, 'account_not_found');
    if (path === '/api/v1/account') {
      const [settings] = await data('user_settings', { select: 'currency_code,daily_limit_minor' });
      return send({ id: account.id, balanceMinor: account.balance_minor, currencyCode: settings.currency_code,
        dailyLimitMinor: settings.daily_limit_minor, ...accountItems(account),
        subscriptions: account.subscriptions.map(subscription) });
    }
    return send(await record(data, { account_id: account.id, ...input }), 201);
  };
}
