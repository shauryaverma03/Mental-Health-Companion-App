import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:saathi/pages/login.dart';
import 'package:saathi/services/auth_errors.dart';
import 'package:saathi/services/auth_service.dart';

class TestUser extends Fake implements User {
  String? name;
  bool failProfile = false;
  @override
  Future<void> updateDisplayName(String? value) async {
    if (failProfile)
      throw FirebaseAuthException(code: 'network-request-failed');
    name = value;
  }

  @override
  Future<void> reload() async {}
}

class TestCredential extends Fake implements UserCredential {
  @override
  final User user;
  TestCredential(this.user);
}

class TestAuth extends Fake implements FirebaseAuth {
  final profile = TestUser();
  String? email;
  String? password;
  AuthCredential? googleCredential;
  bool signedOut = false;
  Object? resetError;
  int emailCalls = 0;
  Completer<UserCredential>? pending;
  @override
  Future<UserCredential> signInWithEmailAndPassword(
      {required String email, required String password}) {
    emailCalls++;
    this.email = email;
    this.password = password;
    return pending?.future ?? Future.value(TestCredential(profile));
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword(
      {required String email, required String password}) async {
    this.email = email;
    this.password = password;
    return TestCredential(profile);
  }

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    googleCredential = credential;
    return TestCredential(profile);
  }

  @override
  Future<void> sendPasswordResetEmail(
      {required String email, ActionCodeSettings? actionCodeSettings}) async {
    this.email = email;
    if (resetError != null) throw resetError!;
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
  }
}

class TestGoogleTokens extends Fake implements GoogleSignInAuthentication {
  @override
  String? get idToken => 'synthetic-google-id-token';
  @override
  String? get accessToken => 'synthetic-google-access-token';
}

class TestGoogleAccount extends Fake implements GoogleSignInAccount {
  @override
  Future<GoogleSignInAuthentication> get authentication async =>
      TestGoogleTokens();
}

class TestGoogle extends Fake implements GoogleSignIn {
  GoogleSignInAccount? account;
  Object? error;
  @override
  Future<GoogleSignInAccount?> signIn() async {
    if (error != null) throw error!;
    return account;
  }
}

void main() {
  test('email is normalized but password whitespace is preserved', () async {
    final auth = TestAuth();
    final service = AuthService(auth: auth, googleSignIn: TestGoogle());
    await service.signInWithEmailPassword(' alice@example.test ', ' secret ');
    expect(auth.email, 'alice@example.test');
    expect(auth.password, ' secret ');
    await service.signUpWithEmailPassword(
        ' alice@example.test ', ' secret ', ' Alice ');
    expect(auth.profile.name, 'Alice');
    expect(auth.password, ' secret ');
  });

  test('profile failure reports that the account already exists', () async {
    final auth = TestAuth()..profile.failProfile = true;
    await expectLater(
        AuthService(auth: auth, googleSignIn: TestGoogle())
            .signUpWithEmailPassword('alice@example.test', 'secret', 'Alice'),
        throwsA(isA<AuthFlowException>()
            .having((e) => e.code, 'code', 'profile-update-failed')));
    expect(auth.signedOut, true);
  });

  test('Google cancellation never authenticates with Firebase', () async {
    final auth = TestAuth();
    final google = TestGoogle();
    final service = AuthService(auth: auth, googleSignIn: google);
    expect(await service.signInWithGoogle(), isNull);
    google.error = PlatformException(code: 'sign_in_canceled');
    expect(await service.signInWithGoogle(), isNull);
    expect(auth.googleCredential, isNull);
  });

  test('Google tokens are exchanged for a Firebase credential', () async {
    final auth = TestAuth();
    final google = TestGoogle()..account = TestGoogleAccount();
    await AuthService(auth: auth, googleSignIn: google).signInWithGoogle();
    expect(auth.googleCredential?.providerId, 'google.com');
    expect(auth.googleCredential?.signInMethod, 'google.com');
  });

  test('reset does not reveal whether an email exists', () async {
    final auth = TestAuth()
      ..resetError = FirebaseAuthException(code: 'user-not-found');
    await AuthService(auth: auth, googleSignIn: TestGoogle())
        .sendPasswordReset(' alice@example.test ');
    expect(auth.email, 'alice@example.test');
    auth.resetError = FirebaseAuthException(code: 'network-request-failed');
    await expectLater(
        AuthService(auth: auth, googleSignIn: TestGoogle())
            .sendPasswordReset('alice@example.test'),
        throwsA(isA<FirebaseAuthException>()));
  });

  test('auth errors do not expose raw provider details', () {
    expect(authErrorMessage(FirebaseAuthException(code: 'invalid-credential')),
        contains('email or password'));
    expect(
        authErrorMessage(FirebaseAuthException(code: 'network-request-failed'),
            localMode: true),
        contains('local sign-in service is offline'));
    expect(
        authErrorMessage(PlatformException(
            code: 'unknown', message: 'private-provider-detail')),
        isNot(contains('private-provider-detail')));
  });

  Future<void> showLogin(WidgetTester tester, TestAuth auth) async {
    await tester.pumpWidget(MaterialApp(
        home: LoginPage(
            authService: AuthService(auth: auth, googleSignIn: TestGoogle()))));
  }

  testWidgets('invalid input is rejected before sign-in', (tester) async {
    final auth = TestAuth();
    await showLogin(tester, auth);
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(auth.emailCalls, 0);
  });

  testWidgets('busy form prevents duplicate requests and switching modes',
      (tester) async {
    final auth = TestAuth()..pending = Completer<UserCredential>();
    await showLogin(tester, auth);
    await tester.enterText(
        find.byType(TextFormField).at(0), 'alice@example.test');
    await tester.enterText(find.byType(TextFormField).at(1), ' secret ');
    await tester.tap(find.text('Sign In'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text("Don't have an account? Sign up"));
    await tester.pump();
    expect(find.text('Welcome back, Saathi!'), findsOneWidget);
    expect(auth.emailCalls, 1);
    expect(auth.password, ' secret ');
    auth.pending!
        .completeError(FirebaseAuthException(code: 'invalid-credential'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('The email or password is incorrect. Please try again.'),
        findsOneWidget);
  });

  testWidgets('signup requires matching password confirmation', (tester) async {
    final auth = TestAuth();
    await showLogin(tester, auth);
    await tester.tap(find.text("Don't have an account? Sign up"));
    await tester.pump();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alice');
    await tester.enterText(fields.at(1), 'alice@example.test');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'different');
    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pump();
    expect(find.text('Passwords must match.'), findsOneWidget);
    expect(auth.email, isNull);
  });
}
