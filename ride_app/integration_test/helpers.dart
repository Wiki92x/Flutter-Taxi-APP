import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ahmad_taxi/app.dart';
import 'package:ahmad_taxi/core/config.dart';
import 'package:ahmad_taxi/core/lang.dart';
import 'package:ahmad_taxi/data/accounts.dart';
import 'package:ahmad_taxi/data/rides.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

final _screen = GlobalKey();

/// Seven digits that differ on every run, so accounts are always new.
final runDigits =
    (DateTime.now().millisecondsSinceEpoch ~/ 100 % 10000000).toString().padLeft(7, '0');

/// Real app on screen; the other person uses the same code without a screen.
Future<void> openApp(WidgetTester t, Role role, {String lang = 'en'}) async {
  await startFirebase(role);
  await FirebaseAuth.instance.signOut();
  appLocale.value = Locale(lang);
  await t.pumpWidget(RepaintBoundary(key: _screen, child: TaxiApp(Accounts(role))));
}

Future<Rides> otherPerson(Role role, String phone) async {
  final app = await Firebase.initializeApp(
      name: 'other', options: firebaseOptions(role));
  final auth = FirebaseAuth.instanceFor(app: app);
  final db = FirebaseFirestore.instanceFor(app: app);
  if (emulatorHost.isNotEmpty) {
    await auth.useAuthEmulator(emulatorHost, 9099);
    db.useFirestoreEmulator(emulatorHost, 8080);
  }
  final me = await Accounts(role, auth: auth, db: db).signUp(
      name: role == Role.driver ? 'Hassan Jabbar' : 'Zainab Kareem',
      phone: phone,
      password: 'secret12',
      car: 'White Kia Rio',
      plate: '21 A 48213',
      vehicle: 'economy');
  return Rides(me, db: db);
}

Future<void> see(WidgetTester t, Finder f, {int seconds = 40}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 150));
    if (f.evaluate().isNotEmpty) return;
  }
  final texts = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data)
      .toList();
  fail('Not on screen: $f. Visible: $texts');
}

Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  await see(t, f);
  await t.ensureVisible(f);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(f);
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> fill(WidgetTester t, String key, String text) async {
  final f = find.byKey(Key(key));
  await t.ensureVisible(f);
  await t.enterText(f, text);
  await t.pump(const Duration(milliseconds: 200));
}

/// Sends a picture of the app to the small server in run.sh.
Future<void> shot(WidgetTester t, String name) async {
  for (var i = 0; i < 15; i++) {
    await t.pump(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  try {
    final box =
        _screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final http = HttpClient();
    final req = await http.post('10.0.2.2', 9999, '/$name.png');
    req.add(png!.buffer.asUint8List());
    await (await req.close()).drain<void>();
    http.close();
  } catch (e) {
    debugPrint('No picture of $name: $e');
  }
}
