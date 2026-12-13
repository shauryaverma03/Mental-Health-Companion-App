import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'api_helpers.dart';

class BackendIdentity {
  final String userId;
  final String token;
  const BackendIdentity(this.userId, this.token);
}

/// The server MUST verify the bearer token and enforce ownership independently.
class BackendClient {
  static const baseUrl =
      String.fromEnvironment('BACKEND_URL', defaultValue: '');
  final http.Client client;
  final String serviceUrl;
  final Future<BackendIdentity> Function() identity;
  static const timeout = Duration(seconds: 30);

  BackendClient(
      {http.Client? client,
      String? serviceUrl,
      Future<BackendIdentity> Function()? identity})
      : client = client ?? http.Client(),
        serviceUrl = serviceUrl ?? baseUrl,
        identity = identity ?? currentIdentity;

  static Future<BackendIdentity> currentIdentity() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw BackendException('Please sign in again.');
    final token = await user.getIdToken();
    if (token == null ||
        token.isEmpty ||
        FirebaseAuth.instance.currentUser?.uid != user.uid) {
      throw BackendException('Your session changed. Please sign in again.');
    }
    return BackendIdentity(user.uid, token);
  }

  Future<http.Response> request(String method, String path,
      {Map<String, dynamic>? body, String? owner}) async {
    final origin = Uri.tryParse(serviceUrl);
    final localDebugServer = kDebugMode &&
        const bool.fromEnvironment('ALLOW_LOCAL_BACKEND') &&
        origin?.scheme == 'http' &&
        const ['127.0.0.1', 'localhost', '::1'].contains(origin?.host);
    if (origin == null ||
        origin.host.isEmpty ||
        origin.userInfo.isNotEmpty ||
        origin.hasQuery ||
        origin.hasFragment ||
        (origin.scheme != 'https' && !localDebugServer)) {
      throw BackendException('The secure service has not been configured.');
    }
    final session = await identity();
    if (owner != null && owner != session.userId) {
      throw BackendException('This record belongs to another account.');
    }
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${session.token}',
    };
    final uri = Uri.parse('$serviceUrl$path');
    final response = method == 'GET'
        ? await client.get(uri, headers: headers).timeout(timeout)
        : await client
            .post(uri, headers: headers, body: jsonEncode(body))
            .timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BackendException(
          'The request could not be completed. Please try again.',
          statusCode: response.statusCode);
    }
    return response;
  }
}
