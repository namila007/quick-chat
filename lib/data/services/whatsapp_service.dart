import 'package:url_launcher/url_launcher.dart';

class WhatsAppService {
  /// Opens [link] outside the app. Returns false instead of throwing.
  Future<bool> open(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
