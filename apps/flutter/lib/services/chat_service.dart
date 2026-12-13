import 'api_helpers.dart';
import 'backend_client.dart';

class ChatService {
  final BackendClient backend;
  ChatService({BackendClient? backend}) : backend = backend ?? BackendClient();

  Future<String> sendMessages(String userId, String message) async {
    final data = await sendMessageRecord(userId, message);
    return data['botResponse'] as String;
  }

  Future<Map<String, dynamic>> sendMessageRecord(
      String userId, String message) async {
    final response = await backend.request('POST', '/api/v1/chat/add',
        owner: userId, body: {'userId': userId, 'message': message});
    final data = safeJsonDecode(response);
    if (data is! Map ||
        data['botResponse'] is! String ||
        (data['botResponse'] as String).trim().isEmpty) {
      throw BackendException(
          'The server did not return a reply. Please try again.');
    }
    return Map<String, dynamic>.from(data);
  }

  Future<List<dynamic>> getMessages(String userId, String date) async {
    final response = await backend.request('GET',
        '/api/v1/chat/get/${Uri.encodeComponent(userId)}/${Uri.encodeComponent(date)}',
        owner: userId);
    final messages = safeJsonDecode(response);
    if (messages is! List || messages.any((m) => m is! Map)) {
      throw BackendException('Invalid message list format.');
    }
    return messages;
  }
}
