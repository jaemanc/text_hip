import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show User; // type reference only
import 'package:text_hip/models/app_user.dart';
import 'package:text_hip/repositories/user_repository.dart';
import 'package:text_hip/services/auth_service.dart';

class MockAuthService implements AuthService {
  MockAuthService();

  final StreamController<User?> _authStreamController = StreamController<User?>.broadcast();

  @override
  Stream<User?> get authStateChanges => _authStreamController.stream;

  @override
  User? get currentUser => null;

  @override
  Future<AppUser?> signUpWithEmail({required String email, required String password, required String nickname}) async {
    return AppUser(
      id: 'mock',
      email: email,
      phone: null,
      nickname: nickname,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<AppUser?> signInWithEmail({required String email, required String password}) async {
    return AppUser(
      id: 'mock',
      email: email,
      phone: null,
      nickname: 'Mock User',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<_PhoneAuthSession> startPhoneNumberVerification({required String phoneNumber, Duration timeout = const Duration(seconds: 60)}) async {
    throw UnimplementedError('Mock phone auth not implemented');
  }

  @override
  Future<AppUser?> confirmSmsCodeAndLinkOrSignIn({required String verificationId, required String smsCode, String? nicknameIfNew}) {
    throw UnimplementedError('Mock phone auth not implemented');
  }

  @override
  Stream<AppUser?> watchCurrentUserProfile() => const Stream<AppUser?>.empty();
}

class MockUserRepository implements UserRepository {
  MockUserRepository();

  @override
  Future<void> createIfNotExists(AppUser user) async {}

  @override
  Future<AppUser?> fetchUser(String userId) async => null;

  @override
  Stream<AppUser?> watchUser(String userId) => const Stream<AppUser?>.empty();

  @override
  Future<void> upsert(AppUser user) async {}

  @override
  Future<void> updateNickname(String userId, String nickname) async {}
}

