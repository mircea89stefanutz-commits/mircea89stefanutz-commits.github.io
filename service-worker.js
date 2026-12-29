const CACHE = 'zidavo-static-v2';
const assets = ['icon.svg','manifest.webmanifest'].map(p => new URL(p,self.registration.scope).href);
self.addEventListener('install', e => e.waitUntil(caches.open(CACHE).then(c => c.addAll(assets))));
self.addEventListener('activate', e => e.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => (k.startsWith('buildconnect-static-') || k.startsWith('zidavo-static-')) && k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  const r=e.request;
  if(r.method !== 'GET' || !assets.includes(r.url)) return;
  e.respondWith(caches.match(r).then(cached => cached || fetch(r)));
});
