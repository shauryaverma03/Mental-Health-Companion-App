import 'package:firebase_auth/firebase_auth.dart';
import 'api_helpers.dart';
import 'backend_client.dart';

class CommunityService {
  final BackendClient backend;
  CommunityService({BackendClient? backend})
      : backend = backend ?? BackendClient();

  Future<void> createCommunityMessage(String userId, String message) async {
    await backend.request('POST', '/api/v1/community/create',
        owner: userId, body: {'userId': userId, 'message': message});
  }

  Future<void> addComment(String userId, String comment,
      {required String postId}) async {
    // Route uses the authenticated author, with an explicit target post in body.
    // Backend must validate both and persist the association.
    await backend.request(
        'POST', '/api/v1/community/addComment/${Uri.encodeComponent(userId)}',
        owner: userId,
        body: {'userId': userId, 'postId': postId, 'comment': comment});
  }

  Future<List<dynamic>> getCommunityMessages() => _get('/api/v1/community/get');
  Future<List<dynamic>> getCommunityMessagesById(String userId) =>
      _get('/api/v1/community/get/${Uri.encodeComponent(userId)}',
          owner: userId);

  Future<List<dynamic>> _get(String path, {String? owner}) async {
    final response = await backend.request('GET', path, owner: owner);
    final messages = safeJsonDecode(response);
    if (messages is! List || messages.any((m) => m is! Map)) {
      throw BackendException('Invalid community messages format.');
    }
    return messages;
  }

  Future<void> reportPost(String postId, String reason, String details) =>
      reportContent('community', postId, reason, details);

  Future<void> reportContent(
      String type, String contentId, String reason, String details) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw BackendException('Please sign in again.');
    if (contentId.isEmpty)
      throw BackendException(
          'This content has no report identifier. Please refresh.');
    await backend.request('POST', '/api/v1/reports', body: {
      'type': type == 'community' ? 'post' : type,
      'contentId': contentId,
      'reason': reason,
      'details': details,
    });
  }
}
