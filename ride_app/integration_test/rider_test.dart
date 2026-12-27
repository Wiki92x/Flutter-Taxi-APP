import 'package:ahmad_taxi/core/config.dart';
import 'package:ahmad_taxi/core/iraq.dart';
import 'package:ahmad_taxi/data/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:latlong2/latlong.dart';

import 'helpers.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rider books, driver accepts, trip completes', (t) async {
    await openApp(t, Role.rider);
    await tapKey(t, 'switch');
    await shot(t, 'rider-1-signup');
    await fill(t, 'name', 'Zainab Kareem');
    await fill(t, 'phone', '0770 $runDigits');
    await fill(t, 'password', 'secret12');
    await tapKey(t, 'submit');

    final driver = await otherPerson(Role.driver, '+964781$runDigits');
    const start = LatLng(33.3000, 44.3800);
    await driver.goOnline(start);

    await see(t, find.byKey(const Key('setPickup')));
    await t.pump(const Duration(seconds: 4));
    await shot(t, 'rider-2-pickup');
    await tapKey(t, 'setPickup');
    await see(t, find.byKey(const Key('setDropoff')));
    await t.drag(find.byType(FlutterMap), const Offset(-160, 260));
    await t.pump(const Duration(seconds: 2));
    await tapKey(t, 'setDropoff');
    await tapKey(t, 'car_comfort');
    await shot(t, 'rider-3-price');
    await tapKey(t, 'request');
    await see(t, find.text('Looking for a driver'));
    await shot(t, 'rider-4-searching');

    final ride = (await driver
            .waiting()
            .firstWhere((l) => l.isNotEmpty)
            .timeout(const Duration(seconds: 20)))
        .single;
    expect(ride.riderName, 'Zainab Kareem');
    expect(ride.vehicle, 'comfort');
    expect(ride.fare,
        fareIqd(Vehicle.byId('comfort'), ride.km, ride.minutes));
    await driver.accept(ride.id, start);
    expect(await driver.riderPhone(ride.id), '+964770$runDigits');

    await see(t, find.text('Hassan Jabbar is on the way'));
    expect(find.text('21 A 48213'), findsOneWidget);
    driver.report(const LatLng(33.3060, 44.3740), rideId: ride.id);
    await shot(t, 'rider-5-driver-coming');

    await driver.moveTo(ride.id, RideStatus.arrived);
    await see(t, find.text('Hassan Jabbar has arrived'));
    await driver.moveTo(ride.id, RideStatus.started);
    await see(t, find.text('On the way to your destination'));
    await shot(t, 'rider-6-on-trip');
    await driver.moveTo(ride.id, RideStatus.completed);
    await see(t, find.text('You have arrived'));
    await tapKey(t, 'star5');
    await shot(t, 'rider-7-pay');
    await tapKey(t, 'done');
    await see(t, find.byKey(const Key('setPickup')));

    // And back to a fresh booking that the rider cancels.
    await tapKey(t, 'setPickup');
    await see(t, find.byKey(const Key('setDropoff')));
    await t.drag(find.byType(FlutterMap), const Offset(150, 200));
    await t.pump(const Duration(seconds: 2));
    await tapKey(t, 'setDropoff');
    await tapKey(t, 'request');
    await tapKey(t, 'cancel');
    await see(t, find.byKey(const Key('setPickup')));
    await driver.goOffline();
  }, timeout: const Timeout(Duration(minutes: 8)));
}
