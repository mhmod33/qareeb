import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication _auth = LocalAuthentication();

  /// Check if device supports biometric authentication
  Future<bool> isDeviceSupported() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = await _auth.isDeviceSupported();
      
      return canAuthenticateWithBiometrics && canAuthenticate;
    } catch (e) {
      return false;
    }
  }

  /// Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      return [];
    }
  }

  /// Check if any biometrics are enrolled
  Future<bool> isBiometricEnrolled() async {
    try {
      final availableBiometrics = await getAvailableBiometrics();
      return availableBiometrics.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Authenticate with biometrics
  Future<bool> authenticate({
    String localizedReason = 'استخدم بصمة الإصبع لتسجيل الدخول',
  }) async {
    try {
      final bool authenticated = await _auth.authenticate(
        localizedReason: localizedReason,
      );
      return authenticated;
    } on PlatformException catch (e) {
      // Handle specific biometric errors
      switch (e.code) {
        case 'LockedOut':
        case 'PermanentlyLockedOut':
          // User is locked out, should use password
          return false;
        case 'NotAvailable':
        case 'NotEnrolled':
          // Biometrics not available or not enrolled
          return false;
        case 'UserCanceled':
        case 'SystemCancel':
          // User cancelled the authentication
          return false;
        default:
          return false;
      }
    } catch (e) {
      return false;
    }
  }

  /// Stop authentication
  Future<void> stopAuthentication() async {
    try {
      await _auth.stopAuthentication();
    } catch (e) {
      // Ignore errors when stopping authentication
    }
  }

  /// Get biometric type name in Arabic
  String getBiometricTypeName(BiometricType type) {
    switch (type) {
      case BiometricType.fingerprint:
        return 'بصمة الإصبع';
      case BiometricType.face:
        return 'التعرف على الوجه';
      case BiometricType.iris:
        return 'التعرف على قزحية العين';
      case BiometricType.strong:
        return 'مصادقة قوية';
      case BiometricType.weak:
        return 'مصادقة ضعيفة';
    }
  }

  /// Get authentication method description
  String getAuthenticationMethodDescription(List<BiometricType> availableBiometrics) {
    if (availableBiometrics.contains(BiometricType.face)) {
      return 'الوجه أو بصمة الإصبع';
    } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'بصمة الإصبع';
    } else if (availableBiometrics.isNotEmpty) {
      return 'المصادقة البيومترية';
    } else {
      return 'غير متاح';
    }
  }
}
