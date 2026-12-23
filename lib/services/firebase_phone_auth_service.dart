import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebasePhoneAuthException implements Exception {
  final String message;

  const FirebasePhoneAuthException(this.message);

  @override
  String toString() => message;
}

/// Real SMS OTP authentication powered by Firebase Phone Auth.
class FirebasePhoneAuthService {
  FirebasePhoneAuthService._();

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> _ensureInitialized() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  }

  /// Requests Firebase to send a real 6-digit SMS OTP to [phoneE164]
  /// (e.g. `+919876543210`).
  static Future<void> sendOtp({
    required String phoneE164,
    int? forceResendingToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String verifiedPhone) onAutoVerified,
    required void Function(String errorMessage) onFailed,
  }) async {
    if (!isSupported) {
      onFailed('Firebase Phone Auth is configured for Android devices.');
      return;
    }

    try {
      await _ensureInitialized();
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: phoneE164,
        timeout: const Duration(seconds: 60),
        forceResendingToken: forceResendingToken,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            final userCred =
                await FirebaseAuth.instance.signInWithCredential(credential);
            final verified = userCred.user?.phoneNumber ?? phoneE164;
            onAutoVerified(verified);
          } catch (e) {
            onFailed(_friendlyMessage(e));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('Firebase Phone Auth failed: ${e.code} - ${e.message}');
          onFailed(_friendlyFirebaseError(e));
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          // Keep verificationId active; user can still type the SMS code.
        },
      );
    } catch (e) {
      onFailed(_friendlyMessage(e));
    }
  }

  /// Verifies the 6-digit [smsCode] against [verificationId] and signs into Firebase.
  static Future<String> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      await _ensureInitialized();
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode.trim(),
      );
      final userCred =
          await FirebaseAuth.instance.signInWithCredential(credential);
      return userCred.user?.phoneNumber ?? '';
    } on FirebaseAuthException catch (e) {
      throw FirebasePhoneAuthException(_friendlyFirebaseError(e));
    } catch (e) {
      throw FirebasePhoneAuthException(_friendlyMessage(e));
    }
  }

  static String _friendlyFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'Please enter a valid 10-digit mobile number.';
      case 'invalid-verification-code':
        return 'Incorrect OTP code. Please check your SMS and try again.';
      case 'session-expired':
        return 'OTP session expired. Please tap Resend OTP.';
      case 'too-many-requests':
        return 'Too many OTP requests. Please wait a few minutes and try again.';
      case 'quota-exceeded':
        return 'Firebase SMS quota exceeded. Try again later or use Gmail Email OTP.';
      case 'operation-not-allowed':
        return 'Enable Phone sign-in in Firebase Console (project e-com-e41a4 → Build → Authentication → Sign-in method → Phone).';
      case 'billing-not-enabled':
        return 'Firebase requires enabling Blaze billing (or adding a test phone number) in Firebase Console → Authentication → Phone.';
      case 'app-not-authorized':
      case 'missing-client-identifier':
        return 'SHA fingerprint / Play Integrity check failed. Verify SHA-1 & SHA-256 in Firebase Console.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network and try again.';
      default:
        return e.message ?? 'Phone verification failed (${e.code}).';
    }
  }

  static String _friendlyMessage(Object e) {
    if (e is FirebaseAuthException) return _friendlyFirebaseError(e);
    return e.toString().replaceAll('Exception: ', '');
  }
}
