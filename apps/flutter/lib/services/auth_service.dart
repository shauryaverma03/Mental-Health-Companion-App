import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'auth_errors.dart';

class AuthService {
  final FirebaseAuth? _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  AuthService({FirebaseAuth? auth, GoogleSignIn? googleSignIn})
      : _firebaseAuth = auth,
        _googleSignIn = googleSignIn ?? GoogleSignIn(scopes: ['email']);

  FirebaseAuth get _auth => _firebaseAuth ?? FirebaseAuth.instance;

  Future<UserCredential?> signInWithEmailPassword(
      String email, String password) {
    return _auth.signInWithEmailAndPassword(
        email: email.trim(), password: password);
  }

  Future<UserCredential?> signUpWithEmailPassword(
      String email, String password, String name) async {
    final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    try {
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
    } catch (_) {
      // The account exists even if the profile update fails. Never delete it or
      // invite a second signup attempt that would report email-already-in-use.
      await _auth.signOut();
      throw const AuthFlowException('profile-update-failed');
    }
    return credential;
  }

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return null;
      final tokens = await account.authentication;
      if (tokens.idToken == null || tokens.idToken!.isEmpty) {
        throw const AuthFlowException('google-token-missing');
      }
      return await _auth.signInWithCredential(GoogleAuthProvider.credential(
          accessToken: tokens.accessToken, idToken: tokens.idToken));
    } on PlatformException catch (error) {
      if (error.code == 'sign_in_canceled' ||
          error.code == 'sign_in_cancelled') {
        return null;
      }
      rethrow;
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      // Keep the response the same for existing and unknown accounts.
      if (error.code != 'user-not-found') rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } finally {
      await _auth.signOut();
    }
  }
}
