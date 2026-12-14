import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

class AuthFlowException implements Exception {
  final String code;
  const AuthFlowException(this.code);
}

String authErrorMessage(Object error, {bool localMode = false}) {
  final code = switch (error) {
    FirebaseAuthException e => e.code,
    PlatformException e => e.code,
    AuthFlowException e => e.code,
    _ => 'unknown',
  };
  switch (code) {
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'invalid-credential':
    case 'invalid-login-credentials':
    case 'wrong-password':
    case 'user-not-found':
      return 'The email or password is incorrect. Please try again.';
    case 'email-already-in-use':
      return 'An account already uses this email. Sign in or reset your password.';
    case 'weak-password':
    case 'password-does-not-meet-requirements':
      return 'Choose a stronger password with at least 6 characters.';
    case 'user-disabled':
      return 'This account is disabled. Please contact support.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait a few minutes and try again.';
    case 'network-request-failed':
    case 'network_error':
      return localMode
          ? 'The local sign-in service is offline. Restart the development services.'
          : 'Unable to connect. Check your internet connection and try again.';
    case 'operation-not-allowed':
    case 'configuration-not-found':
      return 'This sign-in method is not enabled. Please contact support.';
    case 'account-exists-with-different-credential':
      return 'Sign in using the method you originally used for this email.';
    case 'google-token-missing':
      return 'Google could not verify your sign-in. Please try again.';
    case 'profile-update-failed':
      return 'Your account was created, but your name could not be saved. Sign in to continue.';
    case 'sign_in_failed':
    case 'google-sign-in-configuration':
      return 'Google sign-in could not complete. Check this app’s Google authentication configuration.';
    default:
      return 'Sign-in could not complete. Please try again.';
  }
}
