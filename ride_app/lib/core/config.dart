import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

enum Role { rider, driver }

/// Set with --dart-define=EMULATOR=10.0.2.2 to use the local Firebase
/// emulators instead of the real project.
const emulatorHost = String.fromEnvironment('EMULATOR');

const _projectId = 'ahmad-taxi-fd028';

/// Address suffix for the internal login behind each phone number.
const loginDomain = '$_projectId.firebaseapp.com';

FirebaseOptions firebaseOptions(Role role) => FirebaseOptions(
      apiKey: 'AIzaSyCMb_MYTAn7urqlcL47zXzs8vUEeomw1GQ',
      appId: role == Role.rider
          ? '1:187704837216:android:eab254ebc5f43b00a7ef05'
          : '1:187704837216:android:6114f3b54efbc4a7a7ef05',
      messagingSenderId: '187704837216',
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
