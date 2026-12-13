import 'package:url_launcher/url_launcher.dart';

class ContactService {
  final Future<bool> Function(Uri) launch;
  ContactService({Future<bool> Function(Uri)? launch})
      : launch = launch ??
            ((uri) => launchUrl(uri, mode: LaunchMode.externalApplication));

  static bool isValidPhone(String value) {
    final phone = value.replaceAll(RegExp(r'[\s().-]'), '');
    return RegExp(r'^\+?[0-9]{3,15}$').hasMatch(phone);
  }

  Future<void> dial(String phone) async {
    if (!isValidPhone(phone)) throw ArgumentError('Invalid phone number');
    final uri =
        Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[\s().-]'), ''));
    if (!await launch(uri)) throw StateError('The dialer could not be opened.');
  }
}
