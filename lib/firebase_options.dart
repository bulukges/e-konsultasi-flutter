// File: lib/firebase_options.dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase App.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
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

  // --- INI KONFIGURASI WEB (Sesuai data yang kamu kirim) ---
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDFRmA7_6iLPAvHW-BHZ8R9QbqJDATW7l8',
    appId: '1:847789851180:web:6714dd4a8f41ed591dc789',
    messagingSenderId: '847789851180',
    projectId: 'absensi-mhs-baru',
    authDomain: 'absensi-mhs-baru.firebaseapp.com',
    storageBucket: 'absensi-mhs-baru.firebasestorage.app',
    measurementId: 'G-ZSHQSVMS43',
  );

  // --- KONFIGURASI ANDROID ---
  // (Karena kamu belum kirim data Android, bagian ini saya isi dummy/kosong dulu)
  // (PENTING: Kalau dijalankan di HP Android asli, ini akan error. Tapi untuk Web Chrome ini AMAN)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'ISI_API_KEY_ANDROID_DISINI', // Belum ada datanya
    appId: 'ISI_APP_ID_ANDROID_DISINI', // Belum ada datanya
    messagingSenderId: '847789851180',
    projectId: 'absensi-mhs-baru',
    storageBucket: 'absensi-mhs-baru.firebasestorage.app',
  );
}
