import 'package:share_plus/share_plus.dart';

class ShareUtils {
  static void shareContact(String name, String phoneNumber) {
    Share.share('Contact: $name, Phone: $phoneNumber');
  }

  static void shareText(String text) {
    Share.share(text);
  }
}
