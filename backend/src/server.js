import { createServer } from 'node:http';
import { createAuthHandler } from './auth.js';
import { createAuthCallbackHandler, emailRedirectsFor } from './auth-callbacks.js';

const {
  HOST = '127.0.0.1',
  PORT = '3000',
  SUPABASE_URL: supabaseUrl,
  SUPABASE_PUBLISHABLE_KEY: publishableKey,
  AUTH_CALLBACK_ORIGIN: callbackOrigin,
} = process.env;

const projectUrl = URL.parse(supabaseUrl ?? '');
if (!projectUrl || !['http:', 'https:'].includes(projectUrl.protocol)) {
  throw new Error('Set SUPABASE_URL to the Supabase project URL.');
}
if (!/^sb_publishable_[\w-]+$/.test(publishableKey ?? '')) {
  throw new Error('Set SUPABASE_PUBLISHABLE_KEY to a publishable Supabase key.');
}

const port = Number(PORT);
if (!Number.isInteger(port) || port < 1 || port > 65535) {
  throw new Error('Set PORT to an integer between 1 and 65535.');
}

const authSettingsUrl = new URL('/auth/v1/settings', projectUrl);

function sendJson(response, status, body, headers = {}) {
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    ...headers,
  });
  response.end(JSON.stringify(body));
}

const handleAuth = createAuthHandler(
  projectUrl, publishableKey, sendJson, emailRedirectsFor(callbackOrigin),
);
const handleAuthCallback = await createAuthCallbackHandler();

const server = createServer({ requestTimeout: 15_000 }, async (request, response) => {
  const path = request.url?.split('?')[0];
  if (handleAuthCallback(request, response, path)) return;
  if (path?.startsWith('/api/v1/auth/')) {
    await handleAuth(request, response, path);
    return;
  }
  if (request.url !== '/health') {
    sendJson(response, 404, { error: 'not_found' });
    return;
  }
  if (request.method !== 'GET') {
    sendJson(response, 405, { error: 'method_not_allowed' }, { Allow: 'GET' });
    return;
  }

  try {
    const result = await fetch(authSettingsUrl, {
      headers: { apikey: publishableKey },
      redirect: 'error',
      signal: AbortSignal.timeout(5000),
    });
    await result.body?.cancel();
    if (result.ok) {
      sendJson(response, 200, { status: 'ok' });
      return;
    }
  } catch {
    // Keep network errors and upstream details out of the public response.
  }
  sendJson(response, 503, { status: 'unavailable' });
});

server.listen(port, HOST, () => {
  console.log(`Finmanage API listening on ${HOST}:${port}`);
});
