import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/connectivity_checker.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _dataSource;
  final ConnectivityChecker _connectivityChecker;

  AuthRepositoryImpl({
    required FirebaseAuthDataSource dataSource,
    required ConnectivityChecker connectivityChecker,
  })  : _dataSource = dataSource,
        _connectivityChecker = connectivityChecker;

  @override
  Stream<User?> get authStateChanges => _dataSource.authStateChanges;

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        return const Left(AuthFailure('المستخدم غير مسجل الدخول'));
      }
      final userModel = await _dataSource.getUserFromFirestore(firebaseUser.uid);
      return Right(userModel.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (!await _connectivityChecker.isConnected()) {
      return const Left(NetworkFailure());
    }
    try {
      final userModel = await _dataSource.signInWithEmailPassword(email, password);
      return Right(userModel.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    if (!await _connectivityChecker.isConnected()) {
      return const Left(NetworkFailure());
    }
    try {
      final userModel = await _dataSource.signInWithGoogle();
      return Right(userModel.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, UserEntity>> registerWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
  }) async {
    if (!await _connectivityChecker.isConnected()) {
      return const Left(NetworkFailure());
    }
    try {
      final userModel = await _dataSource.registerWithEmailPassword(
          email, password, fullName);
      return Right(userModel.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail({
    required String email,
  }) async {
    if (!await _connectivityChecker.isConnected()) {
      return const Left(NetworkFailure());
    }
    try {
      await _dataSource.sendPasswordResetEmail(email);
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> sendEmailVerification() async {
    try {
      await _dataSource.sendEmailVerification();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, bool>> reloadAndCheckEmailVerified() async {
    try {
      final verified = await _dataSource.reloadAndCheckEmailVerified();
      return Right(verified);
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _dataSource.signOut();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, UserRole>> getUserRole(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!doc.exists) return const Right(UserRole.guest);
      final roleStr = doc.data()?['role'] as String? ?? 'user';
      switch (roleStr) {
        case 'admin':
          return const Right(UserRole.admin);
        case 'guest':
          return const Right(UserRole.guest);
        default:
          return const Right(UserRole.user);
      }
    } on FirebaseException catch (e) {
      return Left(ServerFailure(e.message ?? 'خطأ في قاعدة البيانات'));
    } catch (e) {
      return const Left(UnknownFailure());
    }
  }
}
