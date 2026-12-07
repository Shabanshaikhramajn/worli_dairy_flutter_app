import 'package:dairy_delivery/core/utils/ist.dart';
import 'package:dairy_delivery/core/utils/money.dart';
import 'package:dairy_delivery/features/consumer/data/mappers/consumer_mappers.dart';
import 'package:dairy_delivery/features/consumer/domain/entities/subscription.dart';
import 'package:dairy_delivery/features/rider/data/mappers/rider_mappers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IST dates', () {
    test('istToday uses IST, not UTC: 19:00 UTC is already tomorrow in India', () {
      expect(istToday(DateTime.utc(2026, 12, 7, 19, 0)), '2026-12-08');
      expect(istToday(DateTime.utc(2026, 12, 7, 18, 29)), '2026-12-07');
    });

    test('addDays crosses month and year ends', () {
      expect(addDays('2026-12-31', 1), '2027-01-01');
      expect(addDays('2026-03-01', -1), '2026-02-28');
    });

    test('istClock shows IST time of day', () {
      final ms = DateTime.utc(2026, 12, 8, 1, 25).millisecondsSinceEpoch; // 06:55 IST
      expect(istClock(ms), '6:55 AM');
    });
  });

  group('money', () {
    test('formats paise as rupees, dropping .00 for whole amounts', () {
      expect(rupees(5000), '₹50');
      expect(rupees(5050), '₹50.50');
      expect(signedRupees(-6000), '−₹60');
      expect(signedRupees(10000), '+₹100');
    });
  });

  group('mappers', () {
    test('subscription JSON becomes an entity with weekdays and frequency', () {
      final sub = subscriptionFromJson({
        'id': 1, 'product_name': 'Milk', 'unit': '500 ml', 'qty': 2, 'current_qty': 2, 'frequency': 'weekdays', 'weekdays': [1, 3, 5],
        'unit_price_paise': 3000, 'skips': [], 'pauses': [],
      });
      expect(sub.frequency, Frequency.weekdays);
      expect(sub.weekdays, [1, 3, 5]);
      expect(sub.unitPricePaise, 3000);
    });

    test('rider stop ignores blank instructions', () {
      final stop = stopFromJson({'delivery_id': 4, 'seq': 1, 'status': 'pending', 'customer': {'name': 'A', 'address': 'B'}, 'instructions': '  ', 'items': [], 'empties_due': 0});
      expect(stop.instructions, isNull);
    });
  });
}
