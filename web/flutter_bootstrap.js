{{flutter_js}}
{{flutter_build_config}}

// No serviceWorkerSettings on purpose: Flutter's legacy service worker unregisters itself and
// reloads the page, which collides with sw.js (registered by push.js) and caused endless reloads.
_flutter.loader.load();
