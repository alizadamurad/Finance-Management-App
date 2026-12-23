export const supportedCurrencies = new Set(['TRY', 'USD', 'EUR', 'AZN', 'RUB']);
const salaryFields = 'amount_minor,currency_code,payday,repeats_monthly,next_due_on';

export function isSalaryInput({ amountMinor, currencyCode, payday, repeatsMonthly }) {
  return Number.isSafeInteger(amountMinor) && amountMinor >= 1 && amountMinor <= 99_999_999_999 &&
    supportedCurrencies.has(currencyCode) &&
    Number.isInteger(payday) && payday >= 1 && payday <= 31 &&
    typeof repeatsMonthly === 'boolean';
}

function cleanName(value) {
  return typeof value === 'string' ? Array.from(value.trim()).slice(0, 120).join('') : '';
}

export function displayName(user) {
  const metadata = user.user_metadata;
  const preferred = cleanName(metadata?.display_name);
  if (preferred) return preferred;

  const name = cleanName(metadata?.full_name) || cleanName(metadata?.name);
  if (!name) return user.email.split('@')[0];
  if (user.app_metadata?.provider !== 'google') return name;

  const locale = typeof metadata?.locale === 'string'
    ? /^(az|tr)(?:[-_]|$)/i.exec(metadata.locale)?.[1].toLowerCase()
    : undefined;
  return name.replace(/(^|[\s\p{Pd}])(\p{Ll})/gu,
    (_, boundary, first) => boundary + first.toLocaleUpperCase(locale));
}

function salaryFrom(row) {
  if (row === null) return null;
  const salary = {
    amountMinor: row.amount_minor,
    currencyCode: row.currency_code,
    payday: row.payday,
    repeatsMonthly: row.repeats_monthly,
    ...(row.next_due_on && { nextDueOn: row.next_due_on }),
  };
  if (!isSalaryInput(salary)) throw new Error('Unexpected salary response');
  return salary;
}

export function createCurrentUserStore(callData) {
  return {
    async get(user, accessToken) {
      const query = new URLSearchParams({ user_id: 'eq.' + user.id, select: salaryFields });
      const [salary = null] = await callData('salaries?' + query, { accessToken, method: 'GET' });
      return { id: user.id, name: displayName(user), email: user.email, salary: salaryFrom(salary) };
    },

    async saveSalary(user, accessToken, salary) {
      const [saved] = await callData('salaries?on_conflict=user_id', {
        accessToken,
        method: 'POST',
        prefer: 'resolution=merge-duplicates,return=representation',
        body: {
          user_id: user.id,
          amount_minor: salary.amountMinor,
          currency_code: salary.currencyCode,
          payday: salary.payday,
          repeats_monthly: salary.repeatsMonthly,
        },
      });
      return salaryFrom(saved);
    },
  };
}
