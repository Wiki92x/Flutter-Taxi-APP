import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

/// Everything that makes the app Iraqi lives here: start point, search area,
/// phone numbers and dinar fares.
const baghdad = LatLng(33.3152, 44.3661);

/// West, south, east, north.
const iraqBounds = (38.79, 29.06, 48.58, 37.39);

/// Drivers only get requests this close to them.
const searchRadiusKm = 15.0;

/// "0770 123 4567", "7701234567", "+964 770..." and "00964..." all become
/// "+9647701234567". Other countries work when typed with + or 00.
/// Returns null if the number can't be right.
String? normalizePhone(String input) {
  var s = _latinDigits(input).replaceAll(RegExp(r'[^\d+]'), '');
  if (s.startsWith('00')) s = '+${s.substring(2)}';
  if (!s.startsWith('+')) {
    if (s.startsWith('964')) {
      s = '+$s';
    } else {
      s = '+964${s.startsWith('0') ? s.substring(1) : s}';
    }
  }
  if (s.startsWith('+9640')) s = '+964${s.substring(5)}';
  if (s.startsWith('+964')) {
    return RegExp(r'^\+9647\d{9}$').hasMatch(s) ? s : null;
  }
  return RegExp(r'^\+[1-9]\d{8,14}$').hasMatch(s) ? s : null;
}

/// Arabic keyboards type ٠١٢ instead of 012.
String _latinDigits(String s) => String.fromCharCodes(s.runes.map((c) {
      if (c >= 0x660 && c <= 0x669) return c - 0x660 + 0x30;
      if (c >= 0x6F0 && c <= 0x6F9) return c - 0x6F0 + 0x30;
      return c;
    }));

class Vehicle {
  const Vehicle(this.id, this.base, this.perKm, this.seats);
  final String id;
  final int base;
  final int perKm;
  final int seats;

  static const all = [
    Vehicle('economy', 2000, 500, 4),
    Vehicle('comfort', 3000, 700, 4),
    Vehicle('family', 4000, 800, 6),
    Vehicle('premium', 5000, 1000, 4),
  ];

  static Vehicle byId(String? id) =>
      all.firstWhere((v) => v.id == id, orElse: () => all.first);
}

const _perMinute = 50;
const _bookingFee = 500;

/// Fare in Iraqi dinar, rounded up to 500.
int fareIqd(Vehicle v, double km, double minutes) {
  final raw = v.base + km * v.perKm + minutes * _perMinute + _bookingFee;
  return math.max(1, (raw / 500).ceil()) * 500;
}

String withCommas(int n) => n
    .toString()
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

double kmBetween(LatLng a, LatLng b) =>
    const Distance().as(LengthUnit.Meter, a, b) / 1000;
