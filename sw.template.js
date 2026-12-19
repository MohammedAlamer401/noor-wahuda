// عامل خدمة «نور وهدى»: يشغّل التطبيق دون إنترنت، ويعرض الإشعارات القادمة من الخادم.
// يُولَّد sw.js من هذا القالب بعد كل بناء (tool/make_sw.py) ويحمل رقم نسخة فيتحدّث عند أي تغيير.
'use strict';

const VERSION = '__VERSION__';
const CACHE = 'noor-wahuda-' + VERSION;
const PRECACHE = __FILES__;
const NETWORK_TIMEOUT_MS = 3500;

const scopeUrl = (path) => new URL(path, self.registration.scope).href;

self.addEventListener('install', (event) => {
  event.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE);
      // نحمّل كل الملفات الأساسية ليعمل التطبيق كاملًا بعد أول فتح دون إنترنت.
      const failed = [];
      for (const path of PRECACHE) {
        try {
          const response = await fetch(new Request(scopeUrl(path), { cache: 'reload' }));
          if (!response.ok) throw new Error(String(response.status));
          await cache.put(scopeUrl(path), response);
        } catch (_) {
          failed.push(path);
        }
      }
      // فشل ملف أساسي (لا اتصال أثناء التثبيت مثلًا) يُلغي التثبيت ليُعاد لاحقًا.
      if (failed.some((p) => p === 'index.html' || p === 'main.dart.js' || p === 'flutter_bootstrap.js')) {
        await caches.delete(CACHE);
        throw new Error('precache failed');
      }
      await self.skipWaiting();
    })(),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((k) => k.startsWith('noor-wahuda-') && k !== CACHE).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

// الشبكة أولًا (لتصل التحديثات) بمهلة قصيرة، ثم النسخة المحفوظة عند الانقطاع أو بطء الشبكة.
self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin || url.pathname.startsWith('/api/')) return;
  if (request.headers.has('range')) return; // الصوت وغيره: دع المتصفح يتولاه

  event.respondWith(
    (async () => {
      const cache = await caches.open(CACHE);
      const fromCache = async () => {
        const hit = await cache.match(request, { ignoreSearch: true });
        if (hit) return hit;
        if (request.mode === 'navigate') {
          const shell = (await cache.match(scopeUrl('index.html'))) || (await cache.match(scopeUrl('./')));
          if (shell) return shell;
        }
        return null;
      };
      const network = fetch(request).then((response) => {
        if (response.ok) cache.put(request, response.clone());
        return response;
      });
      try {
        const timeout = new Promise((_, reject) => setTimeout(() => reject(new Error('timeout')), NETWORK_TIMEOUT_MS));
        return await Promise.race([network, timeout]);
      } catch (_) {
        const cached = await fromCache();
        if (cached) return cached;
        network.catch(() => {});
        return Response.error();
      }
    })(),
  );
});

self.addEventListener('push', (event) => {
  let data = {};
  try {
    data = event.data ? event.data.json() : {};
  } catch (_) {
    data = { title: 'نور وهدى', body: event.data ? event.data.text() : '' };
  }
  event.waitUntil(
    self.registration.showNotification(data.title || 'نور وهدى', {
      body: data.body || '',
      tag: data.id != null ? `reminder-${data.id}` : undefined,
      lang: 'ar',
      dir: 'rtl',
      icon: 'icons/Icon-192.png',
      badge: 'icons/Icon-192.png',
      data: { id: data.id, route: data.route || '' },
    }),
  );
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const route = (event.notification.data && event.notification.data.route) || '';
  event.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then((windows) => {
      for (const client of windows) {
        if ('focus' in client) return client.focus();
      }
      return self.clients.openWindow('./' + (route ? '#' + route : ''));
    }),
  );
});
