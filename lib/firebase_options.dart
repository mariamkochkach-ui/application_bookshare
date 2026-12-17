
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Firebase is not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDcuSKuALb4ciko7cSNj22ulT565_VPLds',
    appId: '1:953987290498:web:eb2f8709d77697459fab9b',
    messagingSenderId: '953987290498',
    projectId: 'application-bookshare',
    authDomain: 'application-bookshare.firebaseapp.com',
    storageBucket: 'application-bookshare.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDLAg8Gz05oWqEv-WONOGYjVsld3KXnC8g',
    appId: '1:953987290498:android:76658f5e220143dd9fab9b',
    messagingSenderId: '953987290498',
    projectId: 'application-bookshare',
    storageBucket: 'application-bookshare.firebasestorage.app',
  );
}
