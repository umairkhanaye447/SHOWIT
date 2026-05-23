import 'package:url_launcher/url_launcher.dart';

class PushPurchaseService {
  PushPurchaseService._();

  static Future<bool> openPurchasePage(String token) async {
    final uri = Uri.https(
      'cmionline.net',
      '/pushes/purchase',
      <String, String>{'token': token},
    );

    try {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
