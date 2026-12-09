import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Centralized Firebase project configuration for IPS(T) Academy (`academic-aa915`).
class DefaultFirebaseOptions {
  DefaultFirebaseOptions._();

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCo7M7Y4O3-3KFuI7BcpW55io1XZze4sTc',
    appId: '1:933381052839:android:d23d8a238c64eb4b3b7e82',
    messagingSenderId: '933381052839',
    projectId: 'academic-aa915',
    storageBucket: 'academic-aa915.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD7V0OD2zvK24D8PnpG3IKwI4UD8SDPpKI',
    appId: '1:933381052839:web:0415f714fd61c6f83b7e82',
    messagingSenderId: '933381052839',
    projectId: 'academic-aa915',
    authDomain: 'academic-aa915.firebaseapp.com',
    storageBucket: 'academic-aa915.firebasestorage.app',
    measurementId: 'G-HKX15EBZX7',
  );
}
