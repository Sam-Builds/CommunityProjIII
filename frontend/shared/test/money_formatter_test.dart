import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('MoneyFormatter', () {
    test('formats paise with Indian digit grouping', () {
      expect(MoneyFormatter.formatPaise(0), '₹0');
      expect(MoneyFormatter.formatPaise(1400), '₹14');
      expect(MoneyFormatter.formatPaise(245000), '₹2,450');
      expect(MoneyFormatter.formatPaise(48230000), '₹4,82,300');
      expect(MoneyFormatter.formatPaise(1250000000), '₹1,25,00,000');
    });

    test('formats non-zero paise and negative values', () {
      expect(MoneyFormatter.formatPaise(28550), '₹285.50');
      expect(MoneyFormatter.formatPaise(5), '₹0.05');
      expect(MoneyFormatter.formatPaise(-125000), '-₹1,250');
      expect(
        MoneyFormatter.formatPaise(245000, includeZeroPaise: true),
        '₹2,450.00',
      );
    });
  });
}
