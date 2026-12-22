import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';

class GoogleSignInUtil {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    // clientId: '1022196495343-jm2i83geg0mrs7r7d6h12abud7pr4vvf.apps.googleusercontent.com',
    scopes: [
      'email',
      'profile',
    ],
  );

  /// Initiates Google Sign-In flow and returns the GoogleSignInAccount on success.
  static Future<GoogleSignInAccount?> signIn() async {
    try {
      // First check if a silent sign-in is possible

      GoogleSignInAccount? account = await _googleSignIn.signInSilently();

      // If silent sign-in fails, try interactive sign-in
      account ??= await _googleSignIn.signIn();

      return account;
    } catch (error) {
      // Log the specific error for debugging
      debugPrint('Google sign-in error: $error');

      // Handle API exception 10 specifically
      if (error.toString().contains('api exception 10') ||
          error.toString().contains('API exception 10')) {
        throw Exception(
            'Google Play Services error. Please make sure Google Play Services is updated on your device.');
      }

      throw Exception('Google sign-in failed: $error');
    }
  }

  /// Signs out the currently signed-in Google user.
  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (error) {
      debugPrint('Google sign-out error: $error');
      throw Exception('Google sign-out failed: $error');
    }
  }
}
