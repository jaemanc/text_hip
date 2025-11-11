import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:text_hip/bindings/app_bindings.dart';
import 'package:text_hip/theme/app_theme.dart';
import 'package:text_hip/ui/auth/login_screen.dart';

// If you have FlutterFire generated options, import and use them here.
// import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // On web, Firebase.initializeApp requires explicit FirebaseOptions.
  // For now, skip Firebase init on web to allow the app to run the test login UI.
  if (!kIsWeb) {
    await Firebase.initializeApp(
        // options: DefaultFirebaseOptions.currentPlatform, // uncomment if using flutterfire
        );
  }
  
  runApp(const MyApp());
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
      home: const LoginScreen(),
    );
  }
}

// Removed demo counter page; app now starts at MainNav.
