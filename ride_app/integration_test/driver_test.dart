import 'package:ahmad_taxi/core/config.dart';
import 'package:ahmad_taxi/core/geo.dart';
import 'package:ahmad_taxi/core/iraq.dart';
import 'package:ahmad_taxi/data/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:latlong2/latlong.dart';

import 'helpers.dart';

String _arabic(String digits) =>
    String.fromCharCodes(digits.codeUnits.map((c) => c - 0x30 + 0x660));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('driver goes online, accepts and completes, in Arabic',
      (t) async {
    await openApp(t, Role.driver, lang: 'ar');
    await tapKey(t, 'switch');
    await fill(t, 'name', 'حسن جبار');
    await fill(t, 'phone', '٠٧٨٠ ${_arabic(runDigits)}');
    await fill(t, 'password', 'secret12');
    await fill(t, 'car', 'كيا ريو بيضاء');
    await fill(t, 'plate', '21 أ 48213');
    await shot(t, 'driver-1-signup');
    await tapKey(t, 'submit');
    await tapKey(t, 'goOnline');
    await see(t, find.byKey(const Key('goOffline')));
    await shot(t, 'driver-2-online');

    final rider = await otherPerson(Role.rider, '+964771$runDigits');
    const from = Place(LatLng(33.3080, 44.3790), 'ساحة التحرير, بغداد');
    const to = Place(LatLng(33.2980, 44.4250), 'زيونة, بغداد');
    final route = await planRoute(from.point, to.point);
    final id = await rider.request(
        pickup: from, dropoff: to, vehicle: Vehicle.all.first, route: route);

    Future<void> status(RideStatus s) => rider
        .mine()
        .firstWhere((l) => l.any((r) => r.id == id && r.status == s))
        .timeout(const Duration(seconds: 20));

    await see(t, find.byKey(const Key('accept')));
    await shot(t, 'driver-3-request');
    await tapKey(t, 'accept');
    await status(RideStatus.accepted);
    await see(t, find.byKey(const Key('arrived')));
    await shot(t, 'driver-4-pickup');

    // The rider really receives the driver's position and details.
    final r = (await rider.mine().first).firstWhere((x) => x.id == id);
    expect(r.driverAt, isNotNull);
    expect(r.driverPhone, '+964780$runDigits');
    expect(r.plate, '21 أ 48213');

    await tapKey(t, 'arrived');
    await status(RideStatus.arrived);
    await tapKey(t, 'started');
    await status(RideStatus.started);
    await shot(t, 'driver-5-trip');
    await tapKey(t, 'completed');
    await status(RideStatus.completed);
    await see(t, find.byKey(const Key('done')));
    await shot(t, 'driver-6-collect');
    await tapKey(t, 'done');

    // Next request: the rider cancels after the driver accepted.
    final id2 = await rider.request(
        pickup: from, dropoff: to, vehicle: Vehicle.all.first, route: route);
    await tapKey(t, 'accept');
    await see(t, find.byKey(const Key('arrived')));
    await rider.moveTo(id2, RideStatus.cancelled);
    await see(t, find.text('ألغى الراكب الرحلة'));
    await tapKey(t, 'done');
    await tapKey(t, 'goOffline');
    await see(t, find.byKey(const Key('goOnline')));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
