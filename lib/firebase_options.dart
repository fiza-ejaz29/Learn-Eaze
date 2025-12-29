import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) throw UnsupportedError('Web not configured');
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Platform not supported');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY_HERE',               // Get this from General Settings
    appId: '1:1016729698588:android:0672f618e077bb7cdcbad9',
    messagingSenderId: '1016729698588',
    projectId: 'learn-eaze-app',
    storageBucket: '', // Leave this empty since we aren't using Storage
  );
}