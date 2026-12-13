import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saathi/pages/cbt/cbt.dart';
import 'package:saathi/services/backend_client.dart';
import 'package:saathi/services/privacy_service.dart';

void main() {
  test('unconfigured service does not transmit data', () async {
    var called = false;
    final backend = BackendClient(
        serviceUrl: '',
        identity: () async => const BackendIdentity('alice', 'token'),
        client: MockClient((_) async {
          called = true;
          return http.Response('{}', 200);
        }));
    await expectLater(
        backend
            .request('POST', '/api/v1/chat/add', body: {'message': 'private'}),
        throwsException);
    expect(called, false);
  });
  test('unsafe backend origins never receive an account token', () async {
    for (final origin in [
      'http://external.invalid',
      'ftp://external.invalid',
      'https://user:password@external.invalid',
      'https://external.invalid?token=private',
      'https://external.invalid#fragment',
      'https://',
    ]) {
      var identityRead = false;
      var networkCalled = false;
      final backend = BackendClient(
          serviceUrl: origin,
          identity: () async {
            identityRead = true;
            return const BackendIdentity('alice', 'private-token');
          },
          client: MockClient((_) async {
            networkCalled = true;
            return http.Response('{}', 200);
          }));
      await expectLater(
          backend.request('GET', '/api/v1/account'), throwsException);
      expect(identityRead, false, reason: origin);
      expect(networkCalled, false, reason: origin);
    }
  });
  test('deletion is confirmed only by an explicit successful server response',
      () async {
    for (final result in [
      {},
      {'deleted': false},
      {'deleted': true}
    ]) {
      final backend = BackendClient(
          serviceUrl: 'https://test.invalid',
          identity: () async => const BackendIdentity('alice', 'token'),
          client: MockClient((req) async {
            expect(req.url.path, '/api/v1/account/delete');
            expect(jsonDecode(req.body), {'confirmation': 'DELETE'});
            expect(req.headers['Authorization'], 'Bearer token');
            return http.Response(jsonEncode(result), 200,
                headers: {'content-type': 'application/json'});
          }));
      if (result['deleted'] == true) {
        await PrivacyService(backend: backend).deleteAccount();
      } else {
        await expectLater(
            PrivacyService(backend: backend).deleteAccount(), throwsException);
      }
    }
  });
  test('withdrawing AI consent uses a false value and current terms version',
      () async {
    final backend = BackendClient(
        serviceUrl: 'https://test.invalid',
        identity: () async => const BackendIdentity('alice', 'token'),
        client: MockClient((req) async {
          expect(jsonDecode(req.body),
              {'version': PrivacyService.version, 'terms': true, 'ai': false});
          return http.Response('{}', 200,
              headers: {'content-type': 'application/json'});
        }));
    await PrivacyService(backend: backend).consent(ai: false);
  });
  testWidgets('unanswered assessments cannot produce a reassuring zero result',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await tester.pumpWidget(MaterialApp(home: CBTTestPage()));
    await tester.scrollUntilVisible(find.text('Submit'), 600,
        scrollable: find.byType(Scrollable).first, maxScrolls: 50);
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(
        find.text(
            'Please answer and confirm all questions before viewing results.'),
        findsOneWidget);
    expect(find.text('CBT Results'), findsNothing);
  });
}
