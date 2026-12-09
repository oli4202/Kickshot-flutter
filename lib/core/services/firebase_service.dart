import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Handles safe Firebase initialization with graceful fallback when
/// platform configuration files (google-services.json / firebase_options.dart)
/// are not yet present.
class FirebaseService {
  FirebaseService._();

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  static Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Firebase.initializeApp();
      _initialized = true;
      debugPrint('Firebase initialized successfully.');
    } catch (e) {
      _initialized = false;
      debugPrint(
        'Firebase not configured yet (running in local fallback mode): $e',
      );
    }
  }
}
