import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';

const host = '127.0.0.1';
const port = Number(process.env.AUTH_PREVIEW_PORT ?? 4173);

const flows = [
  {
    id: 'dogrulama',
    label: 'E-posta doğrulama',
    subject: 'Finmanage e-posta adresini doğrula',
    email: 'confirm-email',
    page: 'email-confirmed',
  },
  {
    id: 'sifre',
    label: 'Şifre sıfırlama',
    subject: 'Finmanage şifreni sıfırla',
    email: 'reset-password',
    page: 'reset-password',
  },
];

const brand = '<div class="brand"><span class="brand-mark" aria-hidden="true"><i></i><i></i><i></i></span>Finmanage</div>';

function document(title, content, pageClass = 'preview') {
  return `<!doctype html>
<html lang="tr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${title} | Finmanage</title>
  <link rel="stylesheet" href="/auth-design.css">
</head>
<body class="${pageClass}"><main class="preview-shell">${content}</main></body>
</html>`;
}

function emailPanel(flow, standalone = false) {
  return `<section class="preview-panel preview-panel--email" aria-labelledby="email-title">
  <header class="panel-heading">
    <h2 id="email-title">${standalone ? flow.label : 'E-posta şablonu'}</h2>
    ${standalone ? '' : `<a href="/eposta/${flow.email}">E-postayı aç</a>`}
    <p class="email-subject">Konu: ${flow.subject}</p>
  </header>
  <iframe title="${flow.label} e-postası" src="/eposta/${flow.email}/icerik"></iframe>
</section>`;
}

function overview(flow) {
  const navigation = flows.map((item) =>
    `<a href="/?akis=${item.id}"${item === flow ? ' aria-current="page"' : ''}>${item.label}</a>`,
  ).join('');

  return document('E-posta akışları', `${brand}
  <h1 class="preview-heading">E-posta akışları</h1>
  <p class="preview-intro">Yerel önizleme · E-postadaki düğme ilgili örnek sayfayı açar.</p>
  <nav class="flow-nav" aria-label="E-posta akışları">${navigation}</nav>
  <div class="preview-grid">
    ${emailPanel(flow)}
    <section class="preview-panel" aria-labelledby="landing-title">
      <header class="panel-heading">
        <h2 id="landing-title">Tarayıcı sayfası</h2>
        <a href="/sayfa/${flow.page}">Sayfayı aç</a>
      </header>
      <iframe title="${flow.label} tarayıcı sayfası" src="/sayfa/${flow.page}"></iframe>
    </section>
  </div>`);
}

async function localFile(path) {
  return readFile(new URL(path, import.meta.url));
}

const routes = new Map([
  ['/auth-design.css', { type: 'text/css; charset=utf-8', body: await localFile('./auth-design.css') }],
  ['/plus-jakarta-sans.ttf', { type: 'font/ttf', body: await localFile('../../assets/fonts/PlusJakartaSans-wght.ttf') }],
]);

for (const flow of flows) {
  const file = await localFile(`./emails/${flow.email}.html`);
  const email = file.toString('utf8').replace(
    'href="{{ .ConfirmationURL }}"',
    `href="/sayfa/${flow.page}" target="_top"`,
  );
  const landing = (await localFile(`./pages/${flow.page}.html`)).toString('utf8')
    .replace('{{APP_URL}}', '#uygulama-onizleme')
    .replace('{{PREVIEW_STATUS}}', '<p id="uygulama-onizleme" class="preview-result" tabindex="-1">Bu düğme canlı e-posta akışında Finmanage’i açar.</p>');

  routes.set(`/eposta/${flow.email}`, { body: document(flow.label, `
    <a class="back-link" href="/?akis=${flow.id}">← E-posta akışları</a>${emailPanel(flow, true)}`,
  'preview preview-document') });
  routes.set(`/eposta/${flow.email}/icerik`, { body: email });
  routes.set(`/sayfa/${flow.page}`, { body: landing });
}

createServer((request, response) => {
  if (request.method !== 'GET' && request.method !== 'HEAD') {
    response.writeHead(405, { Allow: 'GET, HEAD' }).end();
    return;
  }

  const url = new URL(request.url, `http://${host}:${port}`);
  const flow = flows.find((item) => item.id === url.searchParams.get('akis')) ?? flows[0];
  const resource = url.pathname === '/' ? { body: overview(flow) } : routes.get(url.pathname);

  if (!resource) {
    response.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' }).end('Sayfa bulunamadı.');
    return;
  }

  response.writeHead(200, {
    'Content-Type': resource.type ?? 'text/html; charset=utf-8',
    'Cache-Control': 'no-store',
    'Referrer-Policy': 'no-referrer',
    'Content-Security-Policy': "default-src 'none'; style-src 'self' 'unsafe-inline'; font-src 'self'; frame-src 'self'; frame-ancestors 'self'; base-uri 'none'; form-action 'none'",
  });
  response.end(request.method === 'HEAD' ? undefined : resource.body);
}).listen(port, host, () => {
  console.log(`Finmanage e-posta önizlemesi: http://${host}:${port}`);
});
