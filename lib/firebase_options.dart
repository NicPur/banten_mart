
// ignore_for_file: type=lint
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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
    apiKey: 'AIzaSyA9CuKevM2vqaEcKruASbQPkJCp1YYaFmE',
    appId: '1:813160821806:web:21d84560e7551734549bbf',
    messagingSenderId: '813160821806',
    projectId: 'banten-mart-umkm',
    authDomain: 'banten-mart-umkm.firebaseapp.com',
    storageBucket: 'banten-mart-umkm.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB9ijsM3DLo-9yCu7iY4YRfMGUXF45TGRQ',
    appId: '1:813160821806:android:eb772ac82e958041549bbf',
    messagingSenderId: '813160821806',
    projectId: 'banten-mart-umkm',
    storageBucket: 'banten-mart-umkm.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA9CuKevM2vqaEcKruASbQPkJCp1YYaFmE',
    appId: '1:813160821806:web:de09a4520835e30b549bbf',
    messagingSenderId: '813160821806',
    projectId: 'banten-mart-umkm',
    authDomain: 'banten-mart-umkm.firebaseapp.com',
    storageBucket: 'banten-mart-umkm.firebasestorage.app',
  );
}
