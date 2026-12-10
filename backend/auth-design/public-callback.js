import { appLinkForCallback } from './callback-link.js';

const template = document.querySelector('#auth-success');
const destination = appLinkForCallback(
  template.dataset.callbackPath,
  new URLSearchParams(location.search),
  new URLSearchParams(location.hash.slice(1)),
);

if (destination) {
  const card = template.content.cloneNode(true);
  card.querySelector('.primary-action').setAttribute('href', destination);
  document.title = `${card.querySelector('h1').textContent} | Finmanage`;
  document.querySelector('.landing-card').replaceWith(card);
}
