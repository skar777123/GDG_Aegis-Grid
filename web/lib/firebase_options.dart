// File generated based on Firebase project: aegis-grid-77d81
// DO NOT commit this file to public repositories — it contains API keys.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCRZJqh0p4XZfhKjQrlcwdSVhoJyRd0gNg',
    authDomain: 'aegis-grid-77d81.firebaseapp.com',
    databaseURL:
        'https://aegis-grid-77d81-default-rtdb.asia-southeast1.firebasedatabase.app',
    projectId: 'aegis-grid-77d81',
    storageBucket: 'aegis-grid-77d81.firebasestorage.app',
    messagingSenderId: '769282225384',
    appId: '1:769282225384:web:c82df6cf7409764d75455d',
    measurementId: 'G-HMNH2FZZ36',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBt6sS9ZJVZwJOuJRVuOOIuuj_lO-VKKQc',
    authDomain: 'aegis-grid-77d81.firebaseapp.com',
    databaseURL:
        'https://aegis-grid-77d81-default-rtdb.asia-southeast1.firebasedatabase.app',
    projectId: 'aegis-grid-77d81',
    storageBucket: 'aegis-grid-77d81.firebasestorage.app',
    messagingSenderId: '769282225384',
    appId: '1:769282225384:android:placeholder', // Replace with Android appId from google-services.json
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyC4AsUbYjGIjHs4gDc6jhWRfbWa5deiMRA',
    authDomain: 'aegis-grid-77d81.firebaseapp.com',
    databaseURL:
        'https://aegis-grid-77d81-default-rtdb.asia-southeast1.firebasedatabase.app',
    projectId: 'aegis-grid-77d81',
    storageBucket: 'aegis-grid-77d81.firebasestorage.app',
    messagingSenderId: '769282225384',
    appId: '1:769282225384:ios:placeholder', // Replace with iOS appId from GoogleService-Info.plist
    iosClientId: 'YOUR_IOS_CLIENT_ID', // From GoogleService-Info.plist > CLIENT_ID
    iosBundleId: 'aegisgridios.com',
  );
}
