import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAAoI7BXJpuUzDzNtvtiJLMZ3aUaNQKgOI',
    appId: '1:944944117072:web:fe6855ptmate1a542',
    messagingSenderId: '944944117072',
    projectId: 'ptmate-1a542',
    authDomain: 'ptmate-1a542.firebaseapp.com',
    storageBucket: 'ptmate-1a542.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAAoI7BXJpuUzDzNtvtiJLMZ3aUaNQKgOI',
    appId: '1:944944117072:android:fe6855ptmate1a542',
    messagingSenderId: '944944117072',
    projectId: 'ptmate-1a542',
    storageBucket: 'ptmate-1a542.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAAoI7BXJpuUzDzNtvtiJLMZ3aUaNQKgOI',
    appId: '1:944944117072:ios:9cdfcc0e51fba0c6fe6855',
    messagingSenderId: '944944117072',
    projectId: 'ptmate-1a542',
    storageBucket: 'ptmate-1a542.firebasestorage.app',
    iosBundleId: 'kr.ptmate.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAAoI7BXJpuUzDzNtvtiJLMZ3aUaNQKgOI',
    appId: '1:944944117072:ios:9cdfcc0e51fba0c6fe6855',
    messagingSenderId: '944944117072',
    projectId: 'ptmate-1a542',
    storageBucket: 'ptmate-1a542.firebasestorage.app',
    iosBundleId: 'kr.ptmate.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyAAoI7BXJpuUzDzNtvtiJLMZ3aUaNQKgOI',
    appId: '1:944944117072:web:fe6855ptmate1a542',
    messagingSenderId: '944944117072',
    projectId: 'ptmate-1a542',
    authDomain: 'ptmate-1a542.firebaseapp.com',
    storageBucket: 'ptmate-1a542.firebasestorage.app',
  );
}
