import { confirmationPath, recoveryPath } from '../auth-design/callback-link.js';

export function emailRedirectsFor(value) {
  if (!value) return undefined;
  const origin = URL.parse(value);
  const local = origin?.protocol === 'http:' && ['127.0.0.1', 'localhost'].includes(origin.hostname);
  if ((!local && origin?.protocol !== 'https:') || origin.pathname !== '/' ||
      origin.username || origin.password || origin.search || origin.hash) {
    throw new Error('Set AUTH_CALLBACK_ORIGIN to an HTTPS origin or an HTTP loopback origin.');
  }
  return { confirm: origin.origin + confirmationPath, reset: origin.origin + recoveryPath };
}
