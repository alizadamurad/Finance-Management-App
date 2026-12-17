// One account query gives the balance and its related records in the same snapshot.
const goals = 'id,title,icon_key,target_minor,saved_minor,completed';
const debts = 'id,title,receivable,total_minor,paid_minor,due_date';

export const accountQuery = {
  select: `id,balance_minor,savings_goals(${goals}),debts(${debts})`,
  'savings_goals.archived_at': 'is.null',
  'savings_goals.order': 'created_at.desc,id.desc',
  'debts.archived_at': 'is.null',
  'debts.order': 'due_date.asc,id.asc',
};

function goal(row) {
  return { id: row.id, title: row.title, iconKey: row.icon_key,
    targetMinor: row.target_minor, savedMinor: row.saved_minor, completed: row.completed };
}

function debt(row) {
  return { id: row.id, title: row.title, receivable: row.receivable,
    totalMinor: row.total_minor, paidMinor: row.paid_minor, dueDate: row.due_date };
}

export function accountItems(account) {
  return { savingsGoals: account.savings_goals.map(goal), debts: account.debts.map(debt) };
}

const icons = new Set(['car', 'phone', 'home', 'land', 'trip', 'emergency']);
const amount = n => Number.isSafeInteger(n) && n >= 0 && n <= 99999999999;
const day = value => typeof value === 'string' && /^\d{4}-\d\d-\d\d$/.test(value)
  && Number.isFinite(Date.parse(value)) && new Date(value).toISOString().slice(0, 10) === value;

export async function saveItem({ data, check, idOf, method, resource, itemId, body }) {
  const isGoal = resource === 'savings-goals';
  const table = isGoal ? 'savings_goals' : 'debts';
  const create = method === 'POST';
  const id = idOf(create ? body.id : itemId);
  const values = {};
  if (method === 'DELETE') {
    // Archive the parent, preserving its transfers without moving money.
    values.archived_at = 'now';
  } else {
    check(typeof body.title === 'string' && body.title.trim() && [...body.title.trim()].length <= 120);
    values.title = body.title.trim();
    if (isGoal) {
      check(icons.has(body.iconKey) && amount(body.targetMinor) && body.targetMinor > 0);
      values.icon_key = body.iconKey;
      values.target_minor = body.targetMinor;
      if (create) {
        check(amount(body.savedMinor));
        values.saved_minor = body.savedMinor;
      } else {
        check(!('savedMinor' in body) && typeof body.completed === 'boolean');
        values.completed = body.completed;
      }
    } else {
      check(day(body.dueDate) && amount(body.totalMinor) && body.totalMinor > 0);
      values.due_date = body.dueDate;
      values.total_minor = body.totalMinor;
      if (create) {
        check(typeof body.receivable === 'boolean' && amount(body.paidMinor) && body.paidMinor <= body.totalMinor);
        values.receivable = body.receivable;
        values.paid_minor = body.paidMinor;
      } else {
        check(!('paidMinor' in body) && !('receivable' in body));
      }
    }
  }
  const query = { select: isGoal ? goals : debts };
  if (create) {
    const [account] = await data('accounts', { select: 'id' });
    if (!account) return null;
    values.account_id = account.id;
    values.id = id;
  } else {
    query.id = 'eq.' + id;
    query.archived_at = 'is.null';
  }
  const [row] = await data(table, query, values, create ? 'POST' : 'PATCH');
  return row ? (isGoal ? goal(row) : debt(row)) : null;
}
