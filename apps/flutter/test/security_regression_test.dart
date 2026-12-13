import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:saathi/services/account_storage.dart';
import 'package:saathi/services/backend_client.dart';
import 'package:saathi/services/chat_service.dart';
import 'package:saathi/services/contact_service.dart';

class FailingStorage extends FlutterSecureStorage {
  const FailingStorage();
  @override
  Future<void> write(
      {required String key,
      required String? value,
      IOSOptions? iOptions,
      AndroidOptions? aOptions,
      LinuxOptions? lOptions,
      WebOptions? webOptions,
      MacOsOptions? mOptions,
      WindowsOptions? wOptions}) async {
    throw PlatformException(code: 'storage_unavailable');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('journal and buddy keys isolate accounts and never read legacy data',
      () async {
    FlutterSecureStorage.setMockInitialValues(
        {'user_journal_entries': 'legacy private data'});
    final alice = AccountStorage('alice');
    final bob = AccountStorage('bob');
    expect(await alice.read('journal_entries'), isNull);
    await alice.write('journal_entries', 'Alice private entry');
    await alice.write('buddy_phone', '123456789');
    expect(await bob.read('journal_entries'), isNull);
    expect(await bob.read('buddy_phone'), isNull);
    await bob.write('journal_entries', 'Bob private entry');
    await alice.deletePersonalData();
    expect(await alice.read('journal_entries'), isNull);
    expect(await bob.read('journal_entries'), 'Bob private entry');
  });

  test('storage write errors propagate rather than reporting saved', () async {
    await expectLater(
        AccountStorage('alice', storage: const FailingStorage())
            .write('journal_entries', 'draft'),
        throwsA(isA<PlatformException>()));
  });

  test('chat sends authenticated account and token', () async {
    final backend = BackendClient(
      serviceUrl: 'https://test.invalid',
      identity: () async => const BackendIdentity('alice', 'test-token'),
      client: MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(jsonDecode(request.body)['userId'], 'alice');
        return http.Response(jsonEncode({'botResponse': 'Hello'}), 200,
            headers: {'content-type': 'application/json'});
      }),
    );
    expect(await ChatService(backend: backend).sendMessages('alice', 'Hi'),
        'Hello');
  });

  test('cross-account chat request is rejected before touching network',
      () async {
    var called = false;
    final backend = BackendClient(
      serviceUrl: 'https://test.invalid',
      identity: () async => const BackendIdentity('alice', 'test-token'),
      client: MockClient((_) async {
        called = true;
        return http.Response('[]', 200);
      }),
    );
    await expectLater(
        ChatService(backend: backend).getMessages('bob', '2026-12-11'),
        throwsException);
    expect(called, isFalse);
  });

  test('dialer launches a tel URI and reports missing handlers', () async {
    Uri? launched;
    await ContactService(launch: (uri) async {
      launched = uri;
      return true;
    }).dial('+1 (234) 567-8900');
    expect(launched.toString(), 'tel:+12345678900');
    await expectLater(ContactService(launch: (_) async => false).dial('123456'),
        throwsStateError);
    await expectLater(
        ContactService(launch: (_) async => true).dial('not-a-number'),
        throwsArgumentError);
  });
}
