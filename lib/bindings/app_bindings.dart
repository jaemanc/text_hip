import 'package:get/get.dart';
import 'package:flutter/foundation.dart';
import 'package:text_hip/controllers/auth_controller.dart';
import 'package:text_hip/services/auth_service.dart';
import 'package:text_hip/repositories/user_repository.dart';
// import 'package:text_hip/services/mock_services.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    if (kIsWeb) {
      // Web (test mode): avoid initializing any Firebase-dependent services
      return;
    }
    // Mobile/desktop: real services
    Get.lazyPut<UserRepository>(() => UserRepository(), fenix: true);
    Get.lazyPut<AuthService>(() => AuthService(), fenix: true);
    Get.put<AuthController>(AuthController(Get.find<AuthService>()), permanent: true);
  }
}


