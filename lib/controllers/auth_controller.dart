import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:text_hip/models/app_user.dart';
import 'package:text_hip/services/auth_service.dart';

class AuthController extends GetxController {
  AuthController(this._authService);

  final AuthService _authService;

  final Rxn<User> firebaseUser = Rxn<User>();
  final Rxn<AppUser> profile = Rxn<AppUser>();

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_authService.authStateChanges);
    ever<User?>(firebaseUser, (u) {
      if (u == null) {
        profile.value = null;
      } else {
        profile.bindStream(_authService.watchCurrentUserProfile());
      }
    });
  }

  // Email/password
  Future<AppUser?> signUpWithEmail({
    required String email,
    required String password,
    required String nickname,
  }) {
    return _authService.signUpWithEmail(
      email: email,
      password: password,
      nickname: nickname,
    );
  }

  Future<AppUser?> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _authService.signInWithEmail(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() => _authService.signOut();

  Future<void> sendEmailVerification() => _authService.sendEmailVerification();

  Future<void> sendPasswordResetEmail(String email) =>
      _authService.sendPasswordResetEmail(email);

  // Phone
  Future<_PhoneSessionPublic> startPhoneNumberVerification({
    required String phoneNumber,
  }) async {
    final session =
        await _authService.startPhoneNumberVerification(phoneNumber: phoneNumber);
    return _PhoneSessionPublic(
      verificationId: session.verificationId,
      resendToken: session.resendToken,
      hasAutoCredential: session.autoCredential != null,
    );
  }

  Future<AppUser?> confirmSmsCode({
    required String verificationId,
    required String smsCode,
    String? nicknameIfNew,
  }) {
    return _authService.confirmSmsCodeAndLinkOrSignIn(
      verificationId: verificationId,
      smsCode: smsCode,
      nicknameIfNew: nicknameIfNew,
    );
  }
}

class _PhoneSessionPublic {
  _PhoneSessionPublic({
    required this.verificationId,
    required this.resendToken,
    required this.hasAutoCredential,
  });
  final String? verificationId;
  final int? resendToken;
  final bool hasAutoCredential;
}


