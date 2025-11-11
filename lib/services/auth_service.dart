import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:text_hip/models/app_user.dart';
import 'package:text_hip/repositories/user_repository.dart';

class AuthService {
  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    UserRepository? userRepository,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _userRepository = userRepository ?? UserRepository();

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final UserRepository _userRepository;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<AppUser?> signUpWithEmail({
    required String email,
    required String password,
    required String nickname,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = cred.user;
    if (user == null) return null;

    await user.updateDisplayName(nickname);
    final now = DateTime.now();
    final appUser = AppUser(
      id: user.uid,
      email: user.email,
      phone: user.phoneNumber,
      nickname: nickname,
      createdAt: now,
      updatedAt: now,
    );
    await _userRepository.createIfNotExists(appUser);
    return appUser;
  }

  Future<AppUser?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = cred.user;
    if (user == null) return null;
    final profile = await _userRepository.fetchUser(user.uid);
    if (profile != null) return profile;
    final now = DateTime.now();
    final appUser = AppUser(
      id: user.uid,
      email: user.email,
      phone: user.phoneNumber,
      nickname: user.displayName ?? '',
      createdAt: now,
      updatedAt: now,
    );
    await _userRepository.createIfNotExists(appUser);
    return appUser;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Phone auth (two-step, UI must call both)
  Future<_PhoneAuthSession> startPhoneNumberVerification({
    required String phoneNumber,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final session = _PhoneAuthSession._();
    final completer = Completer<_PhoneAuthSession>();

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: timeout,
      verificationCompleted: (PhoneAuthCredential credential) async {
        session._autoCredential = credential;
        // Optional: You can auto-sign in here if desired.
      },
      verificationFailed: (FirebaseAuthException e) {
        session._error = e;
        if (!completer.isCompleted) completer.completeError(e);
      },
      codeSent: (String verificationId, int? resendToken) {
        session._verificationId = verificationId;
        session._resendToken = resendToken;
        if (!completer.isCompleted) completer.complete(session);
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        session._verificationId = verificationId;
      },
      forceResendingToken: session._resendToken,
    );

    return completer.future;
  }

  Future<AppUser?> confirmSmsCodeAndLinkOrSignIn({
    required String verificationId,
    required String smsCode,
    String? nicknameIfNew,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    User? user = _auth.currentUser;
    if (user == null) {
      final cred = await _auth.signInWithCredential(credential);
      user = cred.user;
    } else {
      await user.linkWithCredential(credential);
    }

    if (user == null) return null;

    final profile = await _userRepository.fetchUser(user.uid);
    if (profile != null) return profile;

    final now = DateTime.now();
    final appUser = AppUser(
      id: user.uid,
      email: user.email,
      phone: user.phoneNumber,
      nickname: nicknameIfNew ?? user.displayName ?? '',
      createdAt: now,
      updatedAt: now,
    );
    await _userRepository.createIfNotExists(appUser);
    return appUser;
  }

  Stream<AppUser?> watchCurrentUserProfile() {
    return _auth.authStateChanges().switchMap((user) {
      if (user == null) return Stream<AppUser?>.value(null);
      return _userRepository.watchUser(user.uid);
    });
  }
}

extension _StreamSwitchMap<T> on Stream<T> {
  Stream<R> switchMap<R>(Stream<R> Function(T value) project) {
    StreamSubscription<T>? inputSub;
    StreamSubscription<R>? innerSub;
    final controller = StreamController<R>();
    void onDone() {
      controller.close();
    }

    inputSub = listen((event) {
      innerSub?.cancel();
      innerSub = project(event).listen(
        controller.add,
        onError: controller.addError,
      );
    }, onError: controller.addError, onDone: onDone);

    controller.onCancel = () async {
      await innerSub?.cancel();
      await inputSub?.cancel();
    };
    return controller.stream;
  }
}

class _PhoneAuthSession {
  _PhoneAuthSession._();
  String? _verificationId;
  int? _resendToken;
  PhoneAuthCredential? _autoCredential;
  Object? _error;

  String? get verificationId => _verificationId;
  int? get resendToken => _resendToken;
  PhoneAuthCredential? get autoCredential => _autoCredential;
  Object? get error => _error;
}


