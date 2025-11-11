import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/foundation.dart';

class FirebaseEnv {
  FirebaseEnv._();

  static FirebaseOptions get options {
    if (kIsWeb) {
      return FirebaseOptions(
        apiKey: dotenv.env['WEB_API_KEY'] ?? '',
        authDomain: dotenv.env['WEB_AUTH_DOMAIN'],
        projectId: dotenv.env['PROJECT_ID'] ?? '',
        storageBucket: dotenv.env['WEB_STORAGE_BUCKET'] ?? '',
        messagingSenderId: dotenv.env['WEB_MESSAGING_SENDER_ID'] ?? '',
        appId: dotenv.env['WEB_APP_ID'] ?? '',
        measurementId: dotenv.env['WEB_MEASUREMENT_ID'] ?? '',
      );
    }
    // Default (Android) - extend if you add iOS/MacOS
    return FirebaseOptions(
      apiKey: dotenv.env['ANDROID_API_KEY'] ?? '',
      appId: dotenv.env['ANDROID_APP_ID'] ?? '',
      messagingSenderId: dotenv.env['ANDROID_MESSAGING_SENDER_ID'] ?? '',
      projectId: dotenv.env['PROJECT_ID'] ?? '',
      storageBucket: dotenv.env['ANDROID_STORAGE_BUCKET'],
    );
  }
}
