/// Empty version used on Android. Browser notifications do nothing here.
class WebNotifier {
  static String get permission => 'denied';

  static Future<String> requestPermission() async => 'denied';

  static void show(String title, String body) {}
}