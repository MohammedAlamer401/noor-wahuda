// عامل خدمة «نور وهدى»: يشغّل التطبيق دون إنترنت، ويعرض الإشعارات القادمة من الخادم.
// يُولَّد sw.js من هذا القالب بعد كل بناء (tool/make_sw.py) ويحمل رقم نسخة فيتحدّث عند أي تغيير.
'use strict';

const VERSION = '9a91bd7cdc';
const CACHE = 'noor-wahuda-' + VERSION;
const PRECACHE = [".last_build_id", "assets/AssetManifest.bin", "assets/AssetManifest.bin.json", "assets/FontManifest.json", "assets/NOTICES", "assets/assets/data/README.md", "assets/assets/data/adhkar.json", "assets/assets/data/audio/afasy.json", "assets/assets/data/audio/basit.json", "assets/assets/data/audio/husary.json", "assets/assets/data/audio/maher.json", "assets/assets/data/audio/minshawi.json", "assets/assets/data/audio/shatri.json", "assets/assets/data/audio/shuraym.json", "assets/assets/data/audio/sudais.json", "assets/assets/data/quran.json", "assets/assets/data/tafsir_jalalayn.json", "assets/assets/data/tafsir_muyassar.json", "assets/assets/fonts/AmiriQuran-Regular.ttf", "assets/assets/fonts/Cairo-Variable.ttf", "assets/assets/icons/add.svg", "assets/assets/icons/adhkar.svg", "assets/assets/icons/alarm.svg", "assets/assets/icons/alarm_off.svg", "assets/assets/icons/apps.svg", "assets/assets/icons/audio.svg", "assets/assets/icons/backup.svg", "assets/assets/icons/badge.svg", "assets/assets/icons/bell.svg", "assets/assets/icons/bell_active.svg", "assets/assets/icons/bell_off.svg", "assets/assets/icons/booking.svg", "assets/assets/icons/bookmark.svg", "assets/assets/icons/brush.svg", "assets/assets/icons/calendar.svg", "assets/assets/icons/calendar_busy.svg", "assets/assets/icons/chat.svg", "assets/assets/icons/check.svg", "assets/assets/icons/clients.svg", "assets/assets/icons/clock.svg", "assets/assets/icons/close.svg", "assets/assets/icons/cloud.svg", "assets/assets/icons/cloud_off.svg", "assets/assets/icons/collections.svg", "assets/assets/icons/compass.svg", "assets/assets/icons/copy.svg", "assets/assets/icons/dashboard.svg", "assets/assets/icons/delete.svg", "assets/assets/icons/devices.svg", "assets/assets/icons/doc.svg", "assets/assets/icons/download.svg", "assets/assets/icons/edit.svg", "assets/assets/icons/emergency.svg", "assets/assets/icons/export.svg", "assets/assets/icons/eye.svg", "assets/assets/icons/eye_off.svg", "assets/assets/icons/filter.svg", "assets/assets/icons/fingerprint.svg", "assets/assets/icons/flag.svg", "assets/assets/icons/globe.svg", "assets/assets/icons/heart.svg", "assets/assets/icons/help.svg", "assets/assets/icons/history.svg", "assets/assets/icons/home.svg", "assets/assets/icons/inbox.svg", "assets/assets/icons/info.svg", "assets/assets/icons/kaaba.svg", "assets/assets/icons/key.svg", "assets/assets/icons/layers.svg", "assets/assets/icons/location.svg", "assets/assets/icons/lock.svg", "assets/assets/icons/logout.svg", "assets/assets/icons/map.svg", "assets/assets/icons/more.svg", "assets/assets/icons/mosque.svg", "assets/assets/icons/navigation.svg", "assets/assets/icons/person_add.svg", "assets/assets/icons/phone.svg", "assets/assets/icons/play.svg", "assets/assets/icons/profile.svg", "assets/assets/icons/pulse.svg", "assets/assets/icons/quran.svg", "assets/assets/icons/refresh.svg", "assets/assets/icons/reports.svg", "assets/assets/icons/search.svg", "assets/assets/icons/services.svg", "assets/assets/icons/settings.svg", "assets/assets/icons/share.svg", "assets/assets/icons/shield.svg", "assets/assets/icons/sms.svg", "assets/assets/icons/sparkles.svg", "assets/assets/icons/star.svg", "assets/assets/icons/sun.svg", "assets/assets/icons/text_size.svg", "assets/assets/icons/theme.svg", "assets/assets/icons/timer.svg", "assets/assets/icons/tune.svg", "assets/assets/icons/user_lock.svg", "assets/assets/icons/wallet.svg", "assets/assets/icons/warning.svg", "assets/assets/icons/widgets.svg", "assets/assets/icons/wind.svg", "assets/assets/images/icon-rounded.png", "assets/assets/images/logo-emblem.png", "assets/assets/images/splash-bg.jpg", "assets/fonts/MaterialIcons-Regular.otf", "assets/packages/cupertino_icons/assets/CupertinoIcons.ttf", "assets/packages/material_ui/shaders/ink_sparkle.frag", "assets/packages/wakelock_plus/assets/no_sleep.js", "assets/shaders/ink_sparkle.frag", "assets/shaders/stretch_effect.frag", "canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm", "canvaskit/chromium/canvaskit.js", "canvaskit/chromium/canvaskit.wasm", "favicon.png", "flutter.js", "flutter_bootstrap.js", "icons/Icon-192.png", "icons/Icon-512.png", "icons/Icon-maskable-192.png", "icons/Icon-maskable-512.png", "icons/logo-emblem.png", "index.html", "main.dart.js", "manifest.json", "push.js", "version.json"];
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
