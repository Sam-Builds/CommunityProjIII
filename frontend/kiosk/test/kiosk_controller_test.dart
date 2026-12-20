import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiosk/src/state/kiosk_controller.dart';
import 'package:shared/shared.dart';

KioskController _makeController({bool connected = true}) {
  return KioskController(
    apiClient: ApiClient(
      baseUrl: 'http://localhost:5000',
      tokenStorage: InMemoryTokenStorage(),
    ),
    capabilities: const PlatformCapabilities.fromPlatform(
      platform: TargetPlatform.linux,
      isWeb: false,
      kioskMode: true,
      role: UserRole.cashier,
    ),
    initialConnected: connected,
  );
}

Product _sampleProduct({
  int id = 1,
  String name = 'Amul butter 500 g',
  String sku = '771120',
  String barcode = '8901262004011',
  int sellPricePaise = 28_500,
  double taxRatePercent = 12,
  int stockQuantity = 10,
}) {
  return Product(
    id: id,
    name: name,
    sku: sku,
    barcode: barcode,
    categoryId: 1,
    categoryName: 'Dairy',
    costPricePaise: 23_000,
    sellPricePaise: sellPricePaise,
    taxRatePercent: taxRatePercent,
    stockQuantity: stockQuantity,
    lowStockThreshold: 10,
    status: StockStatus.inStock,
    isActive: true,
  );
}

void main() {
  group('KioskController totals and rounding', () {
    test('calculates line tax with rounding, discount, and total in paise', () {
      final ctrl = _makeController();
      // 1850 paise * 5% = 92.5 paise -> rounds to 93 paise
      final oddItem = _sampleProduct(
        id: 1,
        name: 'Rounding Item',
        sellPricePaise: 1_850,
        taxRatePercent: 5,
      );
      ctrl.addProductToCart(oddItem);

      expect(ctrl.subtotalPaise, 1_850);
      expect(ctrl.taxTotalPaise, 93);
      expect(ctrl.totalDuePaise, 1_943);

      ctrl.applyDiscount(
        const DiscountConfig(
          mode: DiscountMode.percent,
          value: 10,
          reason: 'Loyalty',
        ),
      );
      // 10% of 1850 = 185 paise
      expect(ctrl.discountPaise, 185);
      expect(ctrl.totalDuePaise, 1_850 + 93 - 185);
    });
  });

  group('Discount manager PIN rule', () {
    test('requires manager PIN above 10% for percent and amount modes', () {
      expect(
        DiscountConfig.requiresManagerPin(
          mode: DiscountMode.percent,
          value: 10,
          subtotalPaise: 10_000,
        ),
        isFalse,
      );
      expect(
        DiscountConfig.requiresManagerPin(
          mode: DiscountMode.percent,
          value: 11,
          subtotalPaise: 10_000,
        ),
        isTrue,
      );
      expect(
        DiscountConfig.requiresManagerPin(
          mode: DiscountMode.amount,
          value: 1_000,
          subtotalPaise: 10_000,
        ),
        isFalse,
      );
      expect(
        DiscountConfig.requiresManagerPin(
          mode: DiscountMode.amount,
          value: 1_001,
          subtotalPaise: 10_000,
        ),
        isTrue,
      );
    });
  });

  group('Cash change due', () {
    test('calculates change due including exact amount', () {
      expect(KioskController.calculateChangeDuePaise(820_100, 820_100), 0);
      expect(KioskController.calculateChangeDuePaise(820_100, 900_000), 79_900);
      expect(KioskController.calculateChangeDuePaise(820_100, 500_000), 0);
    });
  });

  group('Shift and offline guards', () {
    test('blocks completing a sale when no shift is open', () async {
      final ctrl = _makeController(connected: true);
      ctrl.addProductToCart(_sampleProduct());

      await expectLater(
        ctrl.completeSale(
          paymentOption: KioskPaymentOption.cash,
          amountTenderedPaise: 50_000,
        ),
        throwsA(isA<ApiException>()),
      );
    });

    test('blocks completing a sale when offline', () async {
      final ctrl = _makeController(connected: false);
      ctrl.openShift(200_000);
      ctrl.addProductToCart(_sampleProduct());

      await expectLater(
        ctrl.completeSale(
          paymentOption: KioskPaymentOption.cash,
          amountTenderedPaise: 50_000,
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            contains('Offline'),
          ),
        ),
      );
    });
  });
}
