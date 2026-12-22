import 'package:url_launcher/url_launcher.dart';

class UrlLauncher {
  static openUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri,mode: LaunchMode.inAppWebView)) {
      throw Exception('Could not launch $uri');
    }
  }
}
