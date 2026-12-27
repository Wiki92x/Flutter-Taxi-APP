import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/config.dart';
import 'models.dart';

const _wait = Duration(seconds: 20);

class Accounts {
  Accounts(this.role, {FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final Role role;
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  /// Firebase needs an email behind each login. The role is part of it so
  /// one phone number can have a rider and a driver account.
  String _login(String phone) =>
      '${role.name}.${phone.substring(1)}@$loginDomain';

  Future<Profile?> current() async {
    final user = _auth.currentUser;
    return user == null ? null : _load(user.uid);
  }

  Future<Profile> signIn(String phone, String password) async {
    final cred = await _auth
        .signInWithEmailAndPassword(email: _login(phone), password: password)
        .timeout(_wait);
    final p = await _load(cred.user!.uid);
    if (p == null) {
      await _auth.signOut();
      throw FirebaseAuthException(code: 'user-not-found');
    }
    return p;
  }

  Future<Profile> signUp({
    required String name,
    required String phone,
    required String password,
    String? car,
    String? plate,
    String? vehicle,
  }) async {
    final cred = await _auth
        .createUserWithEmailAndPassword(
            email: _login(phone), password: password)
        .timeout(_wait);
    final p = Profile(
        uid: cred.user!.uid,
        role: role,
        name: name,
        phone: phone,
        car: car,
        plate: plate,
        vehicle: vehicle);
    try {
      await _db
          .collection('users')
          .doc(p.uid)
          .set({...p.toMap(), 'createdAt': FieldValue.serverTimestamp()})
          .timeout(_wait);
      return p;
    } catch (_) {
      // Don't leave a login without a profile, or this number is stuck.
      try {
        await cred.user!.delete();
      } catch (_) {
        await _auth.signOut();
      }
      rethrow;
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<Profile?> _load(String uid) async {
    final d = await _db.collection('users').doc(uid).get().timeout(_wait);
    return d.exists ? Profile.fromMap(uid, d.data()!) : null;
  }
}
