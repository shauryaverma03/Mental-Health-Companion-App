import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Local private data belongs to a Firebase account, never to the installation.
/// Legacy unscoped keys are deliberately not migrated: their owner is unknown.
class AccountStorage {
  final String userId;
  final FlutterSecureStorage storage;

  AccountStorage(this.userId, {this.storage = const FlutterSecureStorage()}) {
    if (userId.isEmpty) throw ArgumentError('A signed-in account is required.');
  }

  String key(String name) => 'account:${Uri.encodeComponent(userId)}:$name';
  Future<String?> read(String name) => storage.read(key: key(name));
  Future<void> write(String name, String value) =>
      storage.write(key: key(name), value: value);
  Future<void> deletePersonalData() async {
    for (final name in [
      'journal_entries',
      'buddy_name',
      'buddy_phone',
      'blocked_users'
    ]) {
      await storage.delete(key: key(name));
    }
  }
}
