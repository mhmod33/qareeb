import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/services/biometric_service.dart';
import 'auth_provider.dart';

// Biometric service provider
final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});

// Biometric settings provider
final biometricSettingsProvider = StateNotifierProvider<BiometricSettingsNotifier, BiometricSettings>((ref) {
  return BiometricSettingsNotifier(ref.watch(secureStorageProvider));
});

class BiometricSettings {
  final bool isEnabled;
  final bool isAvailable;
  final String lastUsedMethod;
  final DateTime? lastUsedTime;

  const BiometricSettings({
    this.isEnabled = false,
    this.isAvailable = false,
    this.lastUsedMethod = '',
    this.lastUsedTime,
  });

  BiometricSettings copyWith({
    bool? isEnabled,
    bool? isAvailable,
    String? lastUsedMethod,
    DateTime? lastUsedTime,
  }) {
    return BiometricSettings(
      isEnabled: isEnabled ?? this.isEnabled,
      isAvailable: isAvailable ?? this.isAvailable,
      lastUsedMethod: lastUsedMethod ?? this.lastUsedMethod,
      lastUsedTime: lastUsedTime ?? this.lastUsedTime,
    );
  }
}

class BiometricSettingsNotifier extends StateNotifier<BiometricSettings> {
  final FlutterSecureStorage _storage;
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _biometricMethodKey = 'biometric_method';
  static const String _biometricLastUsedKey = 'biometric_last_used';

  BiometricSettingsNotifier(this._storage) : super(const BiometricSettings()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final isEnabled = await _storage.read(key: _biometricEnabledKey) == 'true';
      final lastUsedMethod = await _storage.read(key: _biometricMethodKey) ?? '';
      final lastUsedTimeStr = await _storage.read(key: _biometricLastUsedKey);
      
      final lastUsedTime = lastUsedTimeStr != null 
          ? DateTime.tryParse(lastUsedTimeStr) 
          : null;

      state = state.copyWith(
        isEnabled: isEnabled,
        lastUsedMethod: lastUsedMethod,
        lastUsedTime: lastUsedTime,
      );
    } catch (e) {
      // Keep default settings if loading fails
    }
  }

  Future<void> updateAvailability(bool isAvailable) async {
    state = state.copyWith(isAvailable: isAvailable);
  }

  Future<void> enableBiometric(String method) async {
    try {
      await _storage.write(key: _biometricEnabledKey, value: 'true');
      await _storage.write(key: _biometricMethodKey, value: method);
      
      state = state.copyWith(
        isEnabled: true,
        lastUsedMethod: method,
        lastUsedTime: DateTime.now(),
      );
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> disableBiometric() async {
    try {
      await _storage.delete(key: _biometricEnabledKey);
      await _storage.delete(key: _biometricMethodKey);
      await _storage.delete(key: _biometricLastUsedKey);
      
      state = state.copyWith(
        isEnabled: false,
        lastUsedMethod: '',
        lastUsedTime: null,
      );
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> updateLastUsed(String method) async {
    try {
      await _storage.write(key: _biometricMethodKey, value: method);
      await _storage.write(key: _biometricLastUsedKey, value: DateTime.now().toIso8601String());
      
      state = state.copyWith(
        lastUsedMethod: method,
        lastUsedTime: DateTime.now(),
      );
    } catch (e) {
      // Handle error silently
    }
  }
}

// Biometric authentication provider
final biometricAuthProvider = StateNotifierProvider<BiometricAuthNotifier, AsyncValue<bool>>((ref) {
  return BiometricAuthNotifier(
    ref.watch(biometricServiceProvider),
    ref.watch(biometricSettingsProvider.notifier),
  );
});

class BiometricAuthNotifier extends StateNotifier<AsyncValue<bool>> {
  final BiometricService _biometricService;
  final BiometricSettingsNotifier _settingsNotifier;

  BiometricAuthNotifier(this._biometricService, this._settingsNotifier) 
      : super(const AsyncValue.data(false));

  Future<bool> checkAvailability() async {
    try {
      final isSupported = await _biometricService.isDeviceSupported();
      final isEnrolled = await _biometricService.isBiometricEnrolled();
      final isAvailable = isSupported && isEnrolled;
      
      await _settingsNotifier.updateAvailability(isAvailable);
      return isAvailable;
    } catch (e) {
      await _settingsNotifier.updateAvailability(false);
      return false;
    }
  }

  Future<bool> authenticate({String? customReason}) async {
    if (state.isLoading) return false;

    state = const AsyncValue.loading();
    
    try {
      final authenticated = await _biometricService.authenticate(
        localizedReason: customReason ?? 'استخدم بصمة الإصبع لتسجيل الدخول',
      );
      
      if (authenticated) {
        // Get the available biometric type for logging
        final availableBiometrics = await _biometricService.getAvailableBiometrics();
        final method = availableBiometrics.isNotEmpty 
            ? _biometricService.getBiometricTypeName(availableBiometrics.first)
            : 'Biometric';
        
        await _settingsNotifier.updateLastUsed(method);
      }
      
      state = AsyncValue.data(authenticated);
      return authenticated;
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  Future<void> enableBiometric() async {
    try {
      final availableBiometrics = await _biometricService.getAvailableBiometrics();
      if (availableBiometrics.isNotEmpty) {
        final method = _biometricService.getBiometricTypeName(availableBiometrics.first);
        await _settingsNotifier.enableBiometric(method);
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> disableBiometric() async {
    try {
      await _settingsNotifier.disableBiometric();
      state = const AsyncValue.data(false);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  void reset() {
    state = const AsyncValue.data(false);
  }
}
