import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

enum Role { rider, driver }

/// Set with --dart-define=EMULATOR=10.0.2.2 to use the local Firebase
/// emulators instead of the real project.
const emulatorHost = String.fromEnvironment('EMULATOR');

const _projectId = 'ahmad-taxi-app';

/// Address suffix for the internal login behind each phone number.
const loginDomain = '$_projectId.firebaseapp.com';

FirebaseOptions firebaseOptions(Role role) => FirebaseOptions(
      apiKey: 'AIzaSyB9QCTXksddsJhLGNnlvLsfm3Nz6ZwMhOM',
      appId: role == Role.rider
          ? '1:927963060679:android:83fa1a9eb9d4378d8061e2'
          : '1:927963060679:android:2841e613ba9bf5248061e2',
      messagingSenderId: '927963060679',
      projectId: _projectId,
      storageBucket: '$_projectId.firebasestorage.app',
    );

Future<void> startFirebase(Role role) async {
  await Firebase.initializeApp(options: firebaseOptions(role));
  if (emulatorHost.isNotEmpty) {
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
  }
}
