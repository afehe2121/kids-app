// Rihla offline cache.
//
// Flutter's generated worker only unregisters itself, so the app ships its own.
// It precaches the whole shell — the HTML, the engine, the canvaskit wasm, the
// bundled Quran text, fonts and avatars — so a reload with no connection still
// opens the app. Downloaded ayah audio lives in its own cache
// (rihla-quran-audio-v1) and is never touched here.
//
// tools/make_sw.py rewrites PRECACHE from the actual build output at deploy
// time; the list below is the fallback for a plain `flutter build web`.
const VERSION = 'rihla-v3';
const KEEP = [VERSION, 'rihla-quran-audio-v1'];
const PRECACHE = [
  './',
  'index.html',
  'manifest.json',
  'version.json',
  'flutter_bootstrap.js',
  'flutter.js',
  'main.dart.js',
  'assets/app_icon.png',
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(VERSION);
      // One missing file must not fail the whole install.
      await Promise.all(
        PRECACHE.map(async (url) => {
          try {
            const response = await fetch(new Request(url, { cache: 'reload' }));
            if (response && (response.ok || response.type === 'opaque')) {
              await cache.put(url, response);
            }
          } catch (_) {}
        })
      );
      await self.skipWaiting();
    })()
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const keys = await caches.keys();
      await Promise.all(
        keys
          .filter((key) => key.startsWith('rihla-') && !KEEP.includes(key))
          .map((key) => caches.delete(key))
      );
      await self.clients.claim();
    })()
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  event.respondWith(
    (async () => {
      const cache = await caches.open(VERSION);
      const cached = await cache.match(request, { ignoreSearch: true });
      if (cached) {
        // Serve from the device, refresh quietly for the next visit.
        fetch(request)
          .then((response) => {
            if (response && response.ok) cache.put(request, response.clone());
          })
          .catch(() => {});
        return cached;
      }
      try {
        const response = await fetch(request);
        if (response && response.ok) cache.put(request, response.clone());
        return response;
      } catch (error) {
        if (request.mode === 'navigate') {
          const shell = await cache.match('index.html', { ignoreSearch: true });
          if (shell) return shell;
        }
        throw error;
      }
    })()
  );
});
