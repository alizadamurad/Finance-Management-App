import { createHash, randomBytes } from 'node:crypto';
import { authCodePattern } from '../auth-design/callback-link.js';
import { createCurrentUserStore, displayName, isSalaryInput } from './current-user.js';
import { createFinanceHandler, FinanceError, dataError } from './finance.js';

const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const maxRequestBytes = 16 * 1024;
const googleRedirect = 'com.example.finmanage://auth/google';
const recoveryRedirect = 'com.example.finmanage://auth/reset';

class AuthError extends Error {
  constructor(status, code) {
    super(code);
    this.status = status;
  }
}

async function readBody(request) {
  const contentType = request.headers['content-type']?.split(';')[0].trim();
  if (contentType !== 'application/json') {
    throw new AuthError(415, 'invalid_request');
  }

  const chunks = [];
  let size = 0;
  for await (const chunk of request.iterator({ destroyOnReturn: false })) {
    size += chunk.length;
    if (size > maxRequestBytes) {
      request.resume();
      throw new AuthError(413, 'invalid_request');
    }
    chunks.push(chunk);
  }

  let body;
  try {
    body = JSON.parse(Buffer.concat(chunks).toString('utf8'));
  } catch {
    throw new AuthError(400, 'invalid_request');
  }
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    throw new AuthError(400, 'invalid_request');
  }
  return body;
}

function readEmail(value) {
  const email = typeof value === 'string' ? value.trim() : '';
  if (email.length > 254 || !emailPattern.test(email)) {
    throw new AuthError(400, 'invalid_request');
  }
  return email;
}

function readCredentials({ email, password }) {
  if (typeof password !== 'string' || password.length === 0) {
    throw new AuthError(400, 'invalid_request');
  }
  return { email: readEmail(email), password };
}

function validateNewPassword(password) {
  if (typeof password !== 'string' ||
      password.length < 8 || Buffer.byteLength(password) > 72) {
    throw new AuthError(400, 'weak_password');
  }
}

function readChallenge(challenge) {
  if (typeof challenge !== 'string' || !/^[A-Za-z0-9_-]{43}$/.test(challenge)) {
    throw new AuthError(400, 'invalid_request');
  }
  return challenge;
}

function readBearer(request) {
  const token = /^Bearer ([^\s]+)$/i.exec(request.headers.authorization ?? '')?.[1];
  if (!token) throw new AuthError(401, 'session_expired');
  return token;
}

function sendNoContent(response) {
  response.writeHead(204, { 'Cache-Control': 'no-store' }).end();
}

function publicAuthError(status, code) {
  if (status === 429) return new AuthError(429, 'rate_limited');
  switch (code) {
    case 'invalid_credentials':
    case 'user_not_found':
      return new AuthError(401, 'invalid_credentials');
    case 'email_not_confirmed':
      return new AuthError(403, 'email_not_confirmed');
    case 'weak_password':
      return new AuthError(400, 'weak_password');
    case 'same_password':
      return new AuthError(422, 'same_password');
    case 'flow_state_expired':
    case 'flow_state_not_found':
    case 'bad_code_verifier':
    case 'otp_expired':
      return new AuthError(400, 'invalid_auth_link');
    case 'provider_disabled':
      return new AuthError(503, 'google_unavailable');
    case 'email_address_not_authorized':
      return new AuthError(422, 'email_delivery_unavailable');
    case 'refresh_token_not_found':
    case 'refresh_token_already_used':
    case 'session_not_found':
    case 'session_expired':
    case 'bad_jwt':
      return new AuthError(401, 'session_expired');
    default:
      return status >= 400 && status < 500
        ? new AuthError(400, 'auth_rejected')
        : new AuthError(503, 'auth_unavailable');
  }
}

function sessionFrom({ user, access_token: accessToken, refresh_token: refreshToken }) {
  if (!user?.id || !user.email || !accessToken || !refreshToken) {
    throw new AuthError(503, 'auth_unavailable');
  }
  return {
    user: {
      id: user.id,
      email: user.email,
      name: displayName(user),
    },
    accessToken,
    refreshToken,
  };
}

export function createAuthHandler(projectUrl, publishableKey, sendJson, emailRedirects) {
  async function callSupabase(path, { body, accessToken, method = 'POST', timeout = 8000, prefer } = {}) {
    const response = await fetch(new URL(path, projectUrl), {
      method,
      headers: {
        apikey: publishableKey,
        ...(body && { 'Content-Type': 'application/json' }),
        ...(accessToken && { Authorization: 'Bearer ' + accessToken }),
        ...(prefer && { Prefer: prefer }),
      },
      body: body && JSON.stringify(body),
      redirect: 'error',
      signal: AbortSignal.timeout(timeout),
    });
    if (response.status === 204) return;
    const data = await response.json().catch(() => null);
    if (!response.ok) {
      if (response.status === 401 && accessToken) throw new AuthError(401, 'session_expired');
      if (path.startsWith('/rest/v1/')) throw dataError(data?.code);
      // Older Auth responses use a numeric code and a separate string error_code.
      throw publicAuthError(response.status, data?.error_code ?? data?.code);
    }
    if (!data) throw new AuthError(503, 'auth_unavailable');
    return data;
  }

  const callAuth = (path, options) => callSupabase('/auth/v1/' + path, options);
  const callData = (path, options) => callSupabase('/rest/v1/' + path, options);
  const currentUser = createCurrentUserStore(callData);
  const finance = createFinanceHandler({ callData, readBody, readBearer, sendJson });

  async function readSessionUser(accessToken) {
    const user = await callAuth('user', { accessToken, method: 'GET' });
    if (typeof user?.id !== 'string' ||
        !/^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$/i.test(user.id) ||
        typeof user.email !== 'string' || !user.email) {
      throw new AuthError(401, 'session_expired');
    }
    return user;
  }

  async function exchangeCode(request) {
    const { code, verifier } = await readBody(request);
    if (typeof code !== 'string' || !authCodePattern.test(code) ||
        typeof verifier !== 'string' || !/^[A-Za-z0-9_-]{43}$/.test(verifier)) {
      throw new AuthError(400, 'invalid_auth_link');
    }
    return callAuth('token?grant_type=pkce', {
      body: { auth_code: code, code_verifier: verifier },
    });
  }

  const routes = {
    '/api/v1/me': async (request, response) => {
      const accessToken = readBearer(request);
      const user = await readSessionUser(accessToken);
      sendJson(response, 200, await currentUser.get(user, accessToken));
    },
    '/api/v1/me/name': async (request, response) => {
      const accessToken = readBearer(request);
      const body = await readBody(request);
      const name = typeof body.name === 'string' ? body.name.trim() : '';
      if (!name || Array.from(name).length > 120 || /[\p{Cc}\p{Zl}\p{Zp}]/u.test(name)) {
        throw new AuthError(400, 'invalid_request');
      }

      // Supabase Studio prefers name, while Finmanage prefers display_name.
      const data = { name, full_name: name, display_name: name };
      const user = await callAuth('user', {
        method: 'PUT', accessToken, body: { data },
      });
      if (Object.keys(data).some((key) => user.user_metadata?.[key] !== data[key])) {
        throw new AuthError(503, 'auth_unavailable');
      }
      sendJson(response, 200, { name });
    },
    '/api/v1/me/salary': async (request, response) => {
      const accessToken = readBearer(request);
      const salary = await readBody(request);
      if (!isSalaryInput(salary)) throw new AuthError(400, 'invalid_request');
      const user = await readSessionUser(accessToken);
      sendJson(response, 200, await currentUser.saveSalary(user, accessToken, salary));
    },
    '/api/v1/auth/register': async (request, response) => {
      const body = await readBody(request);
      const credentials = readCredentials(body);
      const name = typeof body.name === 'string' ? body.name.trim() : '';
      if (!name || name.length > 120) throw new AuthError(400, 'invalid_request');
      validateNewPassword(credentials.password);

      // Confirmation verifies the address. Sign-in after confirmation creates the session.
      // PKCE keeps session tokens out of the browser redirect.
      const verifier = randomBytes(32).toString('base64url');
      const query = emailRedirects
        ? '?' + new URLSearchParams({ redirect_to: emailRedirects.confirm })
        : '';
      const data = await callAuth('signup' + query, {
        body: {
          ...credentials,
          data: { full_name: name },
          code_challenge: createHash('sha256').update(verifier).digest('base64url'),
          code_challenge_method: 's256',
        },
      });
      if (data.access_token) {
        sendJson(response, 201, sessionFrom(data));
      } else {
        sendJson(response, 202, { status: 'email_confirmation_required' });
      }
    },
    '/api/v1/auth/login': async (request, response) => {
      const credentials = readCredentials(await readBody(request));
      const data = await callAuth('token?grant_type=password', { body: credentials });
      sendJson(response, 200, sessionFrom(data));
    },
    '/api/v1/auth/refresh': async (request, response) => {
      const { refreshToken } = await readBody(request);
      if (typeof refreshToken !== 'string' || !refreshToken.trim()) {
        throw new AuthError(400, 'invalid_request');
      }
      const data = await callAuth('token?grant_type=refresh_token', {
        body: { refresh_token: refreshToken },
      });
      sendJson(response, 200, sessionFrom(data));
    },
    '/api/v1/auth/logout': async (request, response) => {
      await callAuth('logout?scope=local', { accessToken: readBearer(request) });
      sendNoContent(response);
    },
    '/api/v1/auth/google/start': async (request, response) => {
      const { challenge } = await readBody(request);
      const codeChallenge = readChallenge(challenge);
      const settings = await callAuth('settings', { method: 'GET' });
      if (settings.external?.google !== true) {
        throw new AuthError(503, 'google_unavailable');
      }
      const url = new URL('/auth/v1/authorize', projectUrl);
      url.search = new URLSearchParams({
        provider: 'google',
        redirect_to: googleRedirect,
        code_challenge: codeChallenge,
        code_challenge_method: 's256',
        prompt: 'select_account',
      });
      sendJson(response, 200, { url: url.href });
    },
    '/api/v1/auth/google/complete': async (request, response) => {
      sendJson(response, 200, sessionFrom(await exchangeCode(request)));
    },
    '/api/v1/auth/google/sign-in': async (request, response) => {
      const { idToken, accessToken } = await readBody(request);
      if (typeof idToken !== 'string' || !/^[\w-]+\.[\w-]+\.[\w-]+$/.test(idToken) ||
          typeof accessToken !== 'string' || !/^[!-~]+$/.test(accessToken)) {
        throw new AuthError(400, 'invalid_request');
      }
      const data = await callAuth('token?grant_type=id_token', {
        body: { provider: 'google', id_token: idToken, access_token: accessToken },
      });
      sendJson(response, 200, sessionFrom(data));
    },
    '/api/v1/auth/password-reset/request': async (request, response) => {
      const { email, challenge } = await readBody(request);
      const query = new URLSearchParams({
        redirect_to: emailRedirects?.reset ?? recoveryRedirect,
      });
      await callAuth('recover?' + query, {
        body: {
          email: readEmail(email),
          code_challenge: readChallenge(challenge),
          code_challenge_method: 's256',
        },
      });
      sendNoContent(response);
    },
    '/api/v1/auth/password-reset/exchange': async (request, response) => {
      const { user, access_token: accessToken } = await exchangeCode(request);
      if (!user?.id || !user.email || !accessToken) {
        throw new AuthError(503, 'auth_unavailable');
      }
      sendJson(response, 200, { accountId: user.id, email: user.email, accessToken });
    },
    '/api/v1/auth/password-reset/complete': async (request, response) => {
      const accessToken = readBearer(request);
      const { password } = await readBody(request);
      validateNewPassword(password);
      await callAuth('user', { method: 'PUT', body: { password }, accessToken });
      // The password has already changed. A logout failure must not mask that.
      await callAuth('logout?scope=local', { accessToken, timeout: 2000 }).catch(() => {});
      sendNoContent(response);
    },
  };

  return async function handleAuth(request, response, path) {
    const isFinance = !Object.hasOwn(routes, path);
    try {
      if (isFinance) {
        await finance(request, response, path);
        return;
      }
      const method = path === '/api/v1/me' ? 'GET' : path.startsWith('/api/v1/me/') ? 'PUT' : 'POST';
      if (request.method !== method) {
        sendJson(response, 405, { error: 'method_not_allowed' }, { Allow: method });
        return;
      }
      await routes[path](request, response);
    } catch (error) {
      if (error instanceof AuthError || error instanceof FinanceError) {
        sendJson(response, error.status, { error: error.message });
      } else {
        sendJson(response, 503, { error: isFinance ? 'finance_unavailable' : 'auth_unavailable' });
      }
    }
  };
}
