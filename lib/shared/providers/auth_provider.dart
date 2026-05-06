import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/network/connectivity_checker.dart';
import '../../features/auth/data/datasources/firebase_auth_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_usecase.dart';
import '../../features/auth/domain/usecases/google_signin_usecase.dart';

// Secure storage provider
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
});

// Data source provider
final authDataSourceProvider = Provider<FirebaseAuthDataSource>((ref) {
  return FirebaseAuthDataSourceImpl();
});

// Repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    dataSource: ref.watch(authDataSourceProvider),
    connectivityChecker: ref.watch(connectivityCheckerProvider),
  );
});

// Use case providers
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  return ResetPasswordUseCase(ref.watch(authRepositoryProvider));
});

final googleSignInUseCaseProvider = Provider<GoogleSignInUseCase>((ref) {
  return GoogleSignInUseCase(ref.watch(authRepositoryProvider));
});

// Firebase auth state stream
final authStateProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

// Current user entity provider
final currentUserProvider = FutureProvider<UserEntity?>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      final repo = ref.watch(authRepositoryProvider);
      final result = await repo.getCurrentUser();
      return result.fold((_) => null, (entity) => entity);
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// Auth controller notifier
class AuthNotifier extends StateNotifier<AsyncValue<UserEntity?>> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;
  final GoogleSignInUseCase _googleSignInUseCase;
  final AuthRepository _authRepository;

  Timer? _inactivityTimer;
  static const _inactivityDuration = Duration(minutes: 30);

  AuthNotifier({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
    required GoogleSignInUseCase googleSignInUseCase,
    required AuthRepository authRepository,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _logoutUseCase = logoutUseCase,
        _resetPasswordUseCase = resetPasswordUseCase,
        _googleSignInUseCase = googleSignInUseCase,
        _authRepository = authRepository,
        super(const AsyncValue.loading());

  void resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(_inactivityDuration, () async {
      await signOut();
    });
  }

  Future<String?> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    final result = await _loginUseCase(email: email, password: password);
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (user) {
        state = AsyncValue.data(user);
        resetInactivityTimer();
        return null;
      },
    );
  }

  Future<String?> signInWithGoogle() async {
    state = const AsyncValue.loading();
    final result = await _googleSignInUseCase();
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (user) {
        state = AsyncValue.data(user);
        resetInactivityTimer();
        return null;
      },
    );
  }

  Future<String?> register(
      String email, String password, String fullName) async {
    state = const AsyncValue.loading();
    final result = await _registerUseCase(
        email: email, password: password, fullName: fullName);
    return result.fold(
      (failure) {
        state = const AsyncValue.data(null);
        return failure.message;
      },
      (user) {
        state = AsyncValue.data(user);
        return null;
      },
    );
  }

  Future<String?> resetPassword(String email) async {
    final result = await _resetPasswordUseCase(email: email);
    return result.fold(
      (failure) => failure.message,
      (_) => null,
    );
  }

  Future<void> signOut() async {
    _inactivityTimer?.cancel();
    await _logoutUseCase();
    state = const AsyncValue.data(null);
  }

  Future<String?> sendEmailVerification() async {
    final result = await _authRepository.sendEmailVerification();
    return result.fold((f) => f.message, (_) => null);
  }

  Future<bool> checkEmailVerified() async {
    final result = await _authRepository.reloadAndCheckEmailVerified();
    return result.fold((_) => false, (verified) => verified);
  }

  Future<void> signInAsGuest() async {
    // Create a guest user entity for state management
    final guestUser = UserEntity(
      uid: 'guest_user',
      email: 'guest@qareeb.com',
      displayName: 'ضيف',
      emailVerified: false,
      role: UserRole.guest,
      createdAt: DateTime.now(),
      lastLoginAt: DateTime.now(),
    );
    state = AsyncValue.data(guestUser);
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserEntity?>>((ref) {
  return AuthNotifier(
    loginUseCase: ref.watch(loginUseCaseProvider),
    registerUseCase: ref.watch(registerUseCaseProvider),
    logoutUseCase: ref.watch(logoutUseCaseProvider),
    resetPasswordUseCase: ref.watch(resetPasswordUseCaseProvider),
    googleSignInUseCase: ref.watch(googleSignInUseCaseProvider),
    authRepository: ref.watch(authRepositoryProvider),
  );
});
