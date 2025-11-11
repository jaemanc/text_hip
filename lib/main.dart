import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:text_hip/bindings/app_bindings.dart';
import 'package:text_hip/theme/app_theme.dart';
import 'package:text_hip/ui/auth/login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // 복잡한 객체를 저장하려면 JSON 인코딩 사용
import 'package:text_hip/ui/navigation/main_nav.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:text_hip/config/firebase_env.dart';

// If you have FlutterFire generated options, import and use them here.
// import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool envLoaded = false;
  try {
    await dotenv.load(fileName: ".env");
    envLoaded = true;
  } catch (e) {
    // ignore: avoid_print
    print('환경 변수(.env) 로드 실패: $e');
  }
  if (envLoaded) {
    await Firebase.initializeApp(options: FirebaseEnv.options);
    runApp(const MyApp());
    return;
  }
  runApp(const _EnvErrorApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TextHip',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialBinding: AppBindings(),
      home: const _RootGate(),
    );
  }
}

// Removed demo counter page; app now starts at MainNav.

class _EnvErrorApp extends StatelessWidget {
  const _EnvErrorApp();
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TextHip - Setup',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.warning_amber_rounded, size: 48),
                SizedBox(height: 12),
                Text('.env 파일을 찾을 수 없습니다.'),
                SizedBox(height: 8),
                Text('프로젝트 루트에 .env를 생성하고, env.example을 참고해 값을 채운 뒤'),
                SizedBox(height: 8),
                Text('flutter pub get → flutter run을 다시 실행하세요.'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RootGate extends StatelessWidget {
  const _RootGate();

  Future<Map<String, String?>> _getLoginInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('authToken');
    final userId = prefs.getString('currentUserId');
    if (token != null && userId != null) {
      // ignore: avoid_print
      print('로그인 저장 정보 감지: token=$token, userId=$userId');
      return {'token': token, 'userId': userId};
    }
    // ignore: avoid_print
    print('저장된 로그인 정보 없음');
    return {'token': null, 'userId': null};
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, String?>>(
      future: _getLoginInfo(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final token = snapshot.data?['token'];
        final userId = snapshot.data?['userId'];
        if (token != null && userId != null) {
          return const MainNav();
        }
        return const LoginScreen();
      },
    );
  }
}
