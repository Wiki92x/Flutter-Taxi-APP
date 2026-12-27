import 'package:ahmad_taxi/core/iraq.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('Iraqi numbers in every usual form', () {
    for (final s in [
      '0770 123 4567',
      '7701234567',
      '+964 770 123 4567',
      '+964 0770 123 4567',
      '00964-770-123-4567',
      '٠٧٧٠١٢٣٤٥٦٧',
    ]) {
      expect(normalizePhone(s), '+9647701234567', reason: s);
    }
    expect(normalizePhone('+420 737 000 111'), '+420737000111');
    for (final s in ['', '123', '0770 123', '0670 123 4567', 'abc']) {
      expect(normalizePhone(s), isNull, reason: s);
    }
  });

  test('fares are dinars rounded up to 500', () {
    // 2000 + 10*500 + 20*50 + 500 = 8500
    expect(fareIqd(Vehicle.byId('economy'), 10, 20), 8500);
    // 5000 + 10*1000 + 20*50 + 500 = 16500
    expect(fareIqd(Vehicle.byId('premium'), 10, 20), 16500);
    expect(fareIqd(Vehicle.byId('economy'), 10.1, 20), 9000);
    expect(withCommas(8500), '8,500');
    expect(withCommas(1250000), '1,250,000');
    expect(withCommas(500), '500');
  });

  test('Baghdad to Basra is about 450 km', () {
    expect(kmBetween(baghdad, const LatLng(30.5085, 47.7804)),
        closeTo(450, 15));
  });
}
