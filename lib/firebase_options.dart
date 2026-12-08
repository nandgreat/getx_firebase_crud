// PLACEHOLDER — replace this file by running `flutterfire configure`
// (see README.md). The values below are not a real Firebase project, so the
// app will fail at Firebase.initializeApp until you regenerate it.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform. '
          'Run `flutterfire configure` to add it.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'REPLACE_ME',
    appId: 'REPLACE_ME',
    messagingSenderId: 'REPLACE_ME',
    projectId: 'REPLACE_ME',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCOOggsIgVVXD-CsXMhL3cU-YtVSO9hIPE',
    appId: '1:869761385676:android:32e054567e2487252d6e69',
    messagingSenderId: '869761385676',
    projectId: 'project--2178294633734323869',
    databaseURL: 'https://project--2178294633734323869.firebaseio.com',
    storageBucket: 'project--2178294633734323869.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA7XaUPeT2hFXP2-uXbY-38NOjHY-mcCQg',
    appId: '1:869761385676:ios:f21c808923fbef872d6e69',
    messagingSenderId: '869761385676',
    projectId: 'project--2178294633734323869',
    databaseURL: 'https://project--2178294633734323869.firebaseio.com',
    storageBucket: 'project--2178294633734323869.firebasestorage.app',
    androidClientId: '869761385676-274uk1of8ov4ebkna7fbbut72r1pt7co.apps.googleusercontent.com',
    iosClientId: '869761385676-slk5nealuh5v6n6tp4q8q20k331jm4h7.apps.googleusercontent.com',
    iosBundleId: 'com.example.getxFirebaseCrud',
  );

}