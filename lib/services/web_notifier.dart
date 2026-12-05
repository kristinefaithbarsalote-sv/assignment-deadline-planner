// Picks the real browser code on web and an empty version on Android.
export 'web_notifier_stub.dart'
    if (dart.library.js_interop) 'web_notifier_web.dart';