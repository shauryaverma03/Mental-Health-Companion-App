// Explicit emulator entry point. Never use this target for a store build.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'main.dart' as app;

Future<void> main() async {
  if (!kDebugMode) {
    throw StateError('The emulator entry point is debug-only.');
  }
  await app.launchApp(configureAuth: () async {
    final auth = FirebaseAuth.instance;
    await auth.useAuthEmulator('127.0.0.1', 9098, automaticHostMapping: false);
    await auth.signOut();
    if (!const bool.fromEnvironment('LOCAL_AUTO_SIGN_IN')) return;
    try {
      await auth.signInWithEmailAndPassword(
          email: 'tester@saathi.local', password: 'SaathiLocal123!');
    } on FirebaseAuthException catch (error) {
      if (error.code != 'user-not-found' &&
          error.code != 'invalid-credential') {
        rethrow;
      }
      await auth.createUserWithEmailAndPassword(
          email: 'tester@saathi.local', password: 'SaathiLocal123!');
    }
  });
}
