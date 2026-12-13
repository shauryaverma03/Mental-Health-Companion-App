import 'api_helpers.dart';
import 'backend_client.dart';

class PrivacyService {
  static const version = '2026-12-12';
  final BackendClient backend;
  PrivacyService({BackendClient? backend})
      : backend = backend ?? BackendClient();
  Future<Map<String, dynamic>> account() async {
    final data =
        safeJsonDecode(await backend.request('GET', '/api/v1/account'));
    if (data is! Map<String, dynamic>)
      throw BackendException('Invalid account response.');
    return data;
  }

  Future<void> consent({required bool ai}) async {
    await backend.request('POST', '/api/v1/account/consent',
        body: {'version': version, 'terms': true, 'ai': ai});
  }

  Future<void> deleteAccount() async {
    final data = safeJsonDecode(await backend.request(
        'POST', '/api/v1/account/delete',
        body: {'confirmation': 'DELETE'}));
    if (data is! Map || data['deleted'] != true)
      throw BackendException(
          'Account deletion did not complete. Please retry.');
  }

  Future<void> report(String type, String contentId, String reason) async {
    await backend.request('POST', '/api/v1/reports',
        body: {'type': type, 'contentId': contentId, 'reason': reason});
  }

  Future<void> block(String userId, {bool blocked = true}) async {
    await backend.request('POST', '/api/v1/blocks',
        body: {'targetUserId': userId, 'blocked': blocked});
  }
}
