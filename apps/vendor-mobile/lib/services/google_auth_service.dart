import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:vendor/common/widgets/utility.dart';
import 'package:vendor/model/vendor.dart';
import 'package:vendor/services/api_service.dart';
import 'package:vendor/services/auth_service.dart';
import 'package:vendor/utils/cache_manager.dart';
import 'package:vendor/utils/utility.dart';
import 'package:get/get.dart';
import 'package:vendor/routes/routes.dart';

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
    ],
    // Add the web client ID from google-services.json for server-side verification
    serverClientId: '1022196495343-tnfn973ubc67v1ri7ok94kqdaeo3ah8s.apps.googleusercontent.com',
  );

  /// Sign in with Google
  static Future<bool> signInWithGoogle() async {
    try {
      kPrint('Starting Google Sign-In process...');
      
      // Check if Google Play Services is available
      final bool isAvailable = await _googleSignIn.isSignedIn();
      kPrint('Google Sign-In availability check: $isAvailable');
      
      // Trigger the authentication flow
      kPrint('Triggering Google Sign-In...');
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // User cancelled the sign-in
        return false;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Get user details
      final String? email = googleUser.email;
      final String? name = googleUser.displayName;
      final String? photoUrl = googleUser.photoUrl;
      final String? googleId = googleUser.id;

      kPrint('Google Sign-In successful:');
      kPrint('Email: $email');
      kPrint('Name: $name');
      kPrint('Photo URL: $photoUrl');
      kPrint('Google ID: $googleId');

      // Send user data to your backend for authentication
      final success = await _authenticateWithBackend(
        email: email,
        name: name,
        photoUrl: photoUrl,
        googleId: googleId,
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      if (success) {
        showSnackBar('Welcome! Successfully');
        return true;
      } else {
        await signOut(); // Sign out from Google if backend auth fails
        return false;
      }
    } catch (error) {
      kPrint('Google Sign-In error: $error');
      kPrint('Error type: ${error.runtimeType}');
      
      String errorMessage = 'Failed to sign in with Google. Please try again.';
      
      // Handle specific error types
      if (error.toString().contains('SIGN_IN_REQUIRED') || 
          error.toString().contains('API_NOT_AVAILABLE')) {
        errorMessage = 'Google Play Services is not available or needs to be updated.';
      } else if (error.toString().contains('NETWORK_ERROR')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (error.toString().contains('SIGN_IN_CANCELLED')) {
        errorMessage = 'Sign-in was cancelled.';
      } else if (error.toString().contains('SIGN_IN_FAILED')) {
        errorMessage = 'Google Sign-In failed. Please try again.';
      }
      
      showSnackBar(errorMessage);
      return false;
    }
  }

  /// Authenticate with your backend using Google credentials
  static Future<bool> _authenticateWithBackend({
    required String? email,
    required String? name,
    required String? photoUrl,
    required String? googleId,
    required String? accessToken,
    required String? idToken,
  }) async {
    try {
      final data = await ApiService.instance.postRequest(
        endpoint: 'vendor/google-login',
        data: {
          'idToken': idToken,
          'fcmToken' : await FirebaseMessaging.instance.getToken(),
        },
        isMessageVisible: false,
      );

      // Assuming your backend returns a token and user data
      if (data != null && data['status'] == true) {
        // Save authentication data
        AuthService.saveToken(data['data']['token']);
        Vendor vendor = Vendor.fromJson(data['data']['vendor']);
        CacheManager().writeString(key: CacheManager.vendorId, value: vendor.id);
        await CacheManager().writeVendor(vendor);

        await Future.delayed(const Duration(milliseconds: 1500));
        Get.offAllNamed(Routes.dashboard);

        return true;
      }
      
      showSnackBar('Authentication failed. Please try again.');
      return false;
    } catch (e) {
      kPrint('Backend authentication error: $e');
      showSnackBar('Authentication failed. Please try again.');
      return false;
    }
  }

  /// Sign out from Google
  static Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      kPrint('Google Sign-Out successful');
    } catch (error) {
      kPrint('Google Sign-Out error: $error');
    }
  }

  /// Check if user is currently signed in with Google
  static Future<bool> isSignedIn() async {
    return await _googleSignIn.isSignedIn();
  }

  /// Get current Google user
  static GoogleSignInAccount? getCurrentUser() {
    return _googleSignIn.currentUser;
  }

  /// Disconnect from Google (revokes access)
  static Future<void> disconnect() async {
    try {
      await _googleSignIn.disconnect();
      kPrint('Google disconnect successful');
    } catch (error) {
      kPrint('Google disconnect error: $error');
    }
  }
}