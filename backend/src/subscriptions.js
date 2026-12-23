export const subscriptionColumns = 'id,name,amount_minor,renew_day,cycle,category,active,anchor_date,next_due_on';

export function subscription(row) {
  return {
    id: row.id, name: row.name, amountMinor: row.amount_minor, renewDay: row.renew_day,
    ...(row.next_due_on && { nextDueOn: row.next_due_on }),
    cycle: row.cycle, category: row.category, active: row.active, anchorDate: row.anchor_date,
  };
}

function fields(body, check) {
  check(typeof body.name === 'string' && body.name.trim() && [...body.name.trim()].length <= 120);
  check(Number.isSafeInteger(body.amountMinor) && body.amountMinor > 0 && body.amountMinor <= 99999999999);
  check(Number.isInteger(body.renewDay) && body.renewDay >= 1 && body.renewDay <= 31);
  check(['monthly', 'weekly', 'quarterly', 'yearly'].includes(body.cycle));
  check(['digital', 'ai', 'sport', 'bill', 'other'].includes(body.category));
  const date = body.anchorDate ?? null;
  if (body.cycle === 'monthly') {
    check(date === null);
  } else {
    check(typeof date === 'string' && /^[1-9]\d{3}-\d\d-\d\d$/.test(date)
      && Number.isFinite(Date.parse(date)) && new Date(date).toISOString().slice(0, 10) === date
      && Number(date.slice(-2)) === body.renewDay);
  }
  return {
    name: body.name.trim(), amount_minor: body.amountMinor, renew_day: body.renewDay,
    cycle: body.cycle, category: body.category, anchor_date: date,
  };
}

export async function saveSubscription({ data, check, idOf, method, itemId, body }) {
  const create = method === 'POST';
  const id = idOf(create ? body.id : itemId);
  const query = { select: subscriptionColumns, id: 'eq.' + id };
  if (!create) {
    let values;
    if (method === 'PATCH') {
      // A concurrent price edit must not resume a paused subscription.
      if ('active' in body) {
        check(typeof body.active === 'boolean' && Object.keys(body).length === 1);
        values = { active: body.active };
      } else {
        values = fields(body, check);
      }
    }
    const [row] = await data('subscriptions', query, values, method);
    return row ? subscription(row) : null;
  }
  check(!('active' in body));
  const values = fields(body, check);
  const [account] = await data('accounts', { select: 'id' });
  if (!account) return null;
  const input = { id, account_id: account.id, ...values };
  try {
    const [row] = await data('subscriptions', { select: subscriptionColumns }, input);
    return subscription(row);
  } catch (error) {
    if (error.status !== 409) throw error;
    // A retry with the same id can recover a lost response, never overwrite a plan.
    const [saved] = await data('subscriptions', query);
    if (!saved || !Object.entries(values).every(([k, v]) => saved[k] === v)) throw error;
    return subscription(saved);
  }
}
