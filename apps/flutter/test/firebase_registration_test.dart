import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:saathi/firebase_options.dart';

void main() {
  test('Android Firebase options match the Play app registration', () {
    final config =
        jsonDecode(File('android/app/google-services.json').readAsStringSync());
    final client = (config['client'] as List).singleWhere((entry) =>
        entry['client_info']['android_client_info']['package_name'] ==
        'com.company.Saathi');
    expect(DefaultFirebaseOptions.android.appId,
        client['client_info']['mobilesdk_app_id']);
    expect(DefaultFirebaseOptions.android.projectId,
        config['project_info']['project_id']);
    expect(
        (client['oauth_client'] as List)
            .any((item) => item['client_type'] == 3),
        isTrue);
  });
}
