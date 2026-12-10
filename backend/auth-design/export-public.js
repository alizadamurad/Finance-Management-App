import { copyFile, mkdir, readFile, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { confirmationPath, recoveryPath, signInLink } from './callback-link.js';

const root = new URL('../../build/finmanage-auth-pages/', import.meta.url);
const resources = new Map([
  ['auth-design.css', './auth-design.css'],
  ['callback-link.js', './callback-link.js'],
  ['public-callback.js', './public-callback.js'],
  ['plus-jakarta-sans.ttf', '../../assets/fonts/PlusJakartaSans-wght.ttf'],
  ['OFL.txt', '../../assets/fonts/OFL.txt'],
]);
const pages = new Map([
  [confirmationPath, 'email-confirmed.html'],
  [recoveryPath, 'reset-password.html'],
]);
const headers = `/*
  Cache-Control: no-store
  Referrer-Policy: no-referrer
  Content-Security-Policy: default-src 'none'; script-src 'self'; style-src 'self'; font-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'
  X-Content-Type-Options: nosniff
  X-Robots-Tag: noindex, nofollow
`;

function readPage(filename) {
  return readFile(new URL(`./pages/${filename}`, import.meta.url), 'utf8');
}

const unavailable = (await readPage('link-unavailable.html')).replace('{{APP_URL}}', signInLink);
await mkdir(root, { recursive: true });
await Promise.all([
  ...Array.from(resources, ([filename, asset]) =>
    copyFile(new URL(asset, import.meta.url), new URL(filename, root))),
  writeFile(new URL('index.html', root), unavailable),
  writeFile(new URL('_headers', root), headers),
  ...Array.from(pages, async ([path, filename]) => {
    const directory = new URL(`${path.slice(1)}/`, root);
    const page = await readPage(filename);
    const card = /<section\b[\s\S]*?<\/section>/.exec(page)?.[0];
    if (!card) throw new Error(`Missing landing card in ${filename}`);
    const result = unavailable.replace('</main>', `  <template id="auth-success" data-callback-path="${path}">
      ${card.replace('{{APP_URL}}', signInLink).replace('{{PREVIEW_STATUS}}', '')}
    </template>
    <script src="/public-callback.js" type="module"></script>
  </main>`);
    await mkdir(directory, { recursive: true });
    await writeFile(new URL('index.html', directory), result);
  }),
]);

console.log(`Public authentication pages: ${fileURLToPath(root)}`);
