import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Shows notifications through the browser's own Notification API.
class WebNotifier {
  /// 'granted', 'denied' or 'default'.
  static String get permission {
    try {
      return web.Notification.permission;
    } catch (_) {
      return 'denied';
    }
  }

  static Future<String> requestPermission() async {
    try {
      final JSString result = await web.Notification.requestPermission().toDart;

      return result.toDart;
    } catch (_) {
      return 'denied';
    }
  }

  static void show(String title, String body) {
    web.Notification(
      title,
      web.NotificationOptions(
        body: body,
        requireInteraction: true,
      ),
    );
  }
}