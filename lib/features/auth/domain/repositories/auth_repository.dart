import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Stream of auth state changes
  Stream<User?> get authStateChanges;

  /// Get current user entity with role from Firestore
  Future<Either<Failure, UserEntity>> getCurrentUser();

  /// Email/Password sign in
  Future<Either<Failure, UserEntity>> signInWithEmailPassword({
    required String email,
    required String password,
  });

  /// Google Sign-In
  Future<Either<Failure, UserEntity>> signInWithGoogle();

  /// Email/Password registration
  Future<Either<Failure, UserEntity>> registerWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
  });

  /// Send password reset email
  Future<Either<Failure, void>> sendPasswordResetEmail({
    required String email,
  });

  /// Send email verification
  Future<Either<Failure, void>> sendEmailVerification();

  /// Reload user (to check email verification status)
  Future<Either<Failure, bool>> reloadAndCheckEmailVerified();

  /// Sign out
  Future<Either<Failure, void>> signOut();

  /// Get user role from Firestore
  Future<Either<Failure, UserRole>> getUserRole(String uid);
}
