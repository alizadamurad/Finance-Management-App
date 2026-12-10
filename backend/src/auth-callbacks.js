import { readFile } from 'node:fs/promises';
import {
  appLinkForCallback, confirmationPath, recoveryPath, signInLink,
} from '../auth-design/callback-link.js';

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

function readAsset(path) {
  return readFile(new URL(path, import.meta.url));
}

function renderPage(template, appUrl) {
  return template.replace('{{APP_URL}}', appUrl).replace('{{PREVIEW_STATUS}}', '');
}

export async function createAuthCallbackHandler() {
  const [confirmation, recovery, invalid, css, font] = await Promise.all([
    readAsset('../auth-design/pages/email-confirmed.html'),
    readAsset('../auth-design/pages/reset-password.html'),
    readAsset('../auth-design/pages/link-unavailable.html'),
    readAsset('../auth-design/auth-design.css'),
    readAsset('../../assets/fonts/PlusJakartaSans-wght.ttf'),
  ]);

  const pages = new Map([
    [confirmationPath, confirmation.toString('utf8')],
    [recoveryPath, recovery.toString('utf8')],
  ]);
  const assets = new Map([
    ['/auth-design.css', { type: 'text/css; charset=utf-8', body: css }],
    ['/plus-jakarta-sans.ttf', { type: 'font/ttf', body: font }],
  ]);
  const invalidPage = renderPage(invalid.toString('utf8'), signInLink);

  return function handleAuthCallback(request, response, path) {
    if (!pages.has(path) && !assets.has(path)) return false;

    if (request.method !== 'GET' && request.method !== 'HEAD') {
      response.writeHead(405, { Allow: 'GET, HEAD' }).end();
      return true;
    }

    const asset = assets.get(path);
    if (asset) {
      response.writeHead(200, { 'Content-Type': asset.type, 'Cache-Control': 'no-cache' });
      response.end(request.method === 'HEAD' ? undefined : asset.body);
      return true;
    }

    const params = new URL(request.url, 'http://127.0.0.1').searchParams;
    const appUrl = appLinkForCallback(path, params);
    const body = appUrl ? renderPage(pages.get(path), appUrl) : invalidPage;

    response.writeHead(appUrl ? 200 : 400, {
      'Content-Type': 'text/html; charset=utf-8',
      'Cache-Control': 'no-store',
      'Referrer-Policy': 'no-referrer',
      'Content-Security-Policy': "default-src 'none'; style-src 'self'; font-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'",
      'X-Content-Type-Options': 'nosniff',
    });
    response.end(request.method === 'HEAD' ? undefined : body);
    return true;
  };
}
