import { createHash, randomBytes } from 'node:crypto';

const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const maxRequestBytes = 16 * 1024;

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

function readCredentials({ email, password }) {
  const address = typeof email === 'string' ? email.trim() : '';
  if (address.length > 254 || !emailPattern.test(address) ||
      typeof password !== 'string' || password.length === 0) {
    throw new AuthError(400, 'invalid_request');
  }
  return { email: address, password };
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
      name: typeof user.user_metadata?.full_name === 'string'
        ? user.user_metadata.full_name
        : '',
    },
    accessToken,
    refreshToken,
  };
}

export function createAuthHandler(projectUrl, publishableKey, sendJson) {
  async function callAuth(path, body, accessToken) {
    const response = await fetch(new URL('/auth/v1/' + path, projectUrl), {
      method: 'POST',
      headers: {
        apikey: publishableKey,
        ...(body && { 'Content-Type': 'application/json' }),
        ...(accessToken && { Authorization: 'Bearer ' + accessToken }),
      },
      body: body && JSON.stringify(body),
      redirect: 'error',
      signal: AbortSignal.timeout(8000),
    });
    if (response.status === 204) return;
    const data = await response.json().catch(() => null);
    if (!response.ok) {
      // Older Auth responses use a numeric code and a separate string error_code.
      throw publicAuthError(response.status, data?.error_code ?? data?.code);
    }
    if (!data) throw new AuthError(503, 'auth_unavailable');
    return data;
  }

  const routes = {
    '/api/v1/auth/register': async (request, response) => {
      const body = await readBody(request);
      const credentials = readCredentials(body);
      const name = typeof body.name === 'string' ? body.name.trim() : '';
      if (!name || name.length > 120) throw new AuthError(400, 'invalid_request');
      if (credentials.password.length < 8 || Buffer.byteLength(credentials.password) > 72) {
        throw new AuthError(400, 'weak_password');
      }

      // Confirmation verifies the address. Sign-in after confirmation creates the session.
      // PKCE keeps session tokens out of the browser redirect.
      const verifier = randomBytes(32).toString('base64url');
      const data = await callAuth('signup', {
        ...credentials,
        data: { full_name: name },
        code_challenge: createHash('sha256').update(verifier).digest('base64url'),
        code_challenge_method: 's256',
      });
      if (data.access_token) {
        sendJson(response, 201, sessionFrom(data));
      } else {
        sendJson(response, 202, { status: 'email_confirmation_required' });
      }
    },
    '/api/v1/auth/login': async (request, response) => {
      const credentials = readCredentials(await readBody(request));
      const data = await callAuth('token?grant_type=password', credentials);
      sendJson(response, 200, sessionFrom(data));
    },
    '/api/v1/auth/refresh': async (request, response) => {
      const { refreshToken } = await readBody(request);
      if (typeof refreshToken !== 'string' || !refreshToken.trim()) {
        throw new AuthError(400, 'invalid_request');
      }
      const data = await callAuth('token?grant_type=refresh_token', { refresh_token: refreshToken });
      sendJson(response, 200, sessionFrom(data));
    },
    '/api/v1/auth/logout': async (request, response) => {
      const token = /^Bearer ([^\s]+)$/i.exec(request.headers.authorization ?? '')?.[1];
      if (!token) throw new AuthError(401, 'session_expired');
      await callAuth('logout?scope=local', undefined, token);
      response.writeHead(204, { 'Cache-Control': 'no-store' }).end();
    },
  };

  return async function handleAuth(request, response, path) {
    if (!Object.hasOwn(routes, path)) {
      sendJson(response, 404, { error: 'not_found' });
      return;
    }
    if (request.method !== 'POST') {
      sendJson(response, 405, { error: 'method_not_allowed' }, { Allow: 'POST' });
      return;
    }
    try {
      await routes[path](request, response);
    } catch (error) {
      if (error instanceof AuthError) {
        sendJson(response, error.status, { error: error.message });
      } else {
        sendJson(response, 503, { error: 'auth_unavailable' });
      }
    }
  };
}
