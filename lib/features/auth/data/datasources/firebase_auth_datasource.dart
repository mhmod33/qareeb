import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/user_model.dart';
import '../../domain/entities/user_entity.dart';

abstract class FirebaseAuthDataSource {
  Stream<User?> get authStateChanges;
  Future<UserModel> signInWithEmailPassword(String email, String password);
  Future<UserModel> signInWithGoogle();
  Future<UserModel> registerWithEmailPassword(
      String email, String password, String fullName);
  Future<void> sendPasswordResetEmail(String email);
  Future<void> sendEmailVerification();
  Future<bool> reloadAndCheckEmailVerified();
  Future<void> signOut();
  Future<UserModel> getUserFromFirestore(String uid);
}

class FirebaseAuthDataSourceImpl implements FirebaseAuthDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  FirebaseAuthDataSourceImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  @override
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  @override
  Future<UserModel> signInWithEmailPassword(
      String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;

      // Try to get user from Firestore
      try {
        return await getUserFromFirestore(user.uid);
      } on FirebaseException catch (e) {
        // If Firestore permission denied, create user locally
        if (e.code == 'permission-denied') {
          return UserModel(
            uid: user.uid,
            email: user.email ?? '',
            displayName: user.displayName ?? '',
            photoUrl: user.photoURL,
            emailVerified: user.emailVerified,
            role: UserRole.user,
          );
        }
        rethrow;
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: _mapFirebaseAuthError(e.code),
        code: e.code,
      );
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(message: 'حدث خطأ ما، يرجى المحاولة مرة أخرى');
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw AuthException(message: 'تم إلغاء تسجيل الدخول بـ Google');
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user!;

      // Create/update user document in Firestore
      final userDoc =
          await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        try {
          await _createUserDocument(
            uid: user.uid,
            email: user.email ?? '',
            fullName: user.displayName ?? '',
            photoUrl: user.photoURL,
          );
        } on FirebaseException catch (e) {
          // If Firestore write fails due to permissions, still return user
          // but with basic info from Firebase Auth
          if (e.code == 'permission-denied') {
            return UserModel(
              uid: user.uid,
              email: user.email ?? '',
              displayName: user.displayName ?? '',
              photoUrl: user.photoURL,
              emailVerified: user.emailVerified,
              role: UserRole.user,
            );
          }
          rethrow;
        }
      }

      return await getUserFromFirestore(user.uid);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: _mapFirebaseAuthError(e.code),
        code: e.code,
      );
    } on AuthException {
      rethrow;
    } on Exception catch (e) {
      // Handle Google Sign-In specific errors
      if (e.toString().contains('SecurityException') ||
          e.toString().contains('DEVELOPER_ERROR')) {
        throw AuthException(
          message: 'خطأ في إعدادات Google Sign-In. تأكد من:\n'
                   '1. إضافة SHA-1 certificate في Firebase Console\n'
                   '2. تفعيل Google Sign-In في Authentication settings',
          code: 'google-config-error',
        );
      }
      throw AuthException(message: 'حدث خطأ ما، يرجى المحاولة مرة أخرى');
    }
  }

  @override
  Future<UserModel> registerWithEmailPassword(
      String email, String password, String fullName) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;

      await user.updateDisplayName(fullName);
      await _createUserDocument(
        uid: user.uid,
        email: email,
        fullName: fullName,
      );
      await user.sendEmailVerification();

      return await getUserFromFirestore(user.uid);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: _mapFirebaseAuthError(e.code),
        code: e.code,
      );
    } catch (e) {
      throw AuthException(message: 'حدث خطأ ما، يرجى المحاولة مرة أخرى');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: _mapFirebaseAuthError(e.code),
        code: e.code,
      );
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
      }
    } on FirebaseAuthException catch (e) {
      throw AuthException(
        message: _mapFirebaseAuthError(e.code),
        code: e.code,
      );
    }
  }

  @override
  Future<bool> reloadAndCheckEmailVerified() async {
    try {
      await _firebaseAuth.currentUser?.reload();
      return _firebaseAuth.currentUser?.emailVerified ?? false;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await Future.wait([
        _firebaseAuth.signOut(),
        _googleSignIn.signOut(),
      ]);
    } catch (e) {
      throw AuthException(message: 'حدث خطأ أثناء تسجيل الخروج');
    }
  }

  @override
  Future<UserModel> getUserFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) {
        throw AuthException(message: 'بيانات المستخدم غير موجودة');
      }
      final firebaseUser = _firebaseAuth.currentUser;
      return UserModel.fromFirestore(
        doc,
        emailVerified: firebaseUser?.emailVerified ?? false,
      );
    } on FirebaseException catch (e) {
      throw ServerException(
        message: 'خطأ في قاعدة البيانات: ${e.message}',
        code: e.code,
      );
    }
  }

  Future<void> _createUserDocument({
    required String uid,
    required String email,
    required String fullName,
    String? photoUrl,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'uid': uid,
      'email': email,
      'displayName': fullName,
      'photoUrl': photoUrl,
      'role': 'user',
      'createdAt': FieldValue.serverTimestamp(),
      'lastLoginAt': FieldValue.serverTimestamp(),
    });
  }

  String _mapFirebaseAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'المستخدم غير موجود';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'user-disabled':
        return 'تم تعطيل هذا الحساب';
      case 'too-many-requests':
        return 'محاولات كثيرة جداً، يرجى الانتظار';
      case 'operation-not-allowed':
        return 'هذه العملية غير مسموح بها';
      case 'network-request-failed':
        return 'تعذر الاتصال بالإنترنت';
      case 'invalid-credential':
        return 'بيانات الاعتماد غير صالحة';
      case 'account-exists-with-different-credential':
        return 'يوجد حساب بنفس البريد الإلكتروني بطريقة تسجيل مختلفة';
      default:
        return 'حدث خطأ ما، يرجى المحاولة مرة أخرى';
    }
  }
}
