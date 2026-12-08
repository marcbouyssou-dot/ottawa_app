const prefix = 'ottawa-static-';
const cacheName = prefix + '__VERSION__';
const files = __ASSETS__;
const urls = new Set(files.map(path => new URL(path, self.registration.scope).href));
const index = new URL('index.html', self.registration.scope).href;

self.addEventListener('install', event => {
  event.waitUntil(caches.open(cacheName).then(cache =>
    cache.addAll([...urls].map(url => new Request(url, { cache: 'reload' })))
  ));
});

self.addEventListener('activate', event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(
    keys.filter(key => key.startsWith(prefix) && key !== cacheName)
      .map(key => caches.delete(key))
  )).then(() => self.clients.claim()));
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith(self.registration.scope)) return;

  const url = request.mode === 'navigate' ? index : request.url;
  if (!urls.has(url)) return;
  event.respondWith(caches.open(cacheName).then(async cache =>
    (await cache.match(url)) ?? fetch(request)
  ));
});
