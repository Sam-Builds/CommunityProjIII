import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('PlatformCapabilities', () {
    test('windows kiosk mode flags are accurate', () {
      const caps = PlatformCapabilities.fromPlatform(
        platform: TargetPlatform.windows,
        isWeb: false,
        kioskMode: true,
        role: UserRole.cashier,
      );

      expect(caps.isKiosk, isTrue);
      expect(caps.isWeb, isFalse);
      expect(caps.isMobile, isFalse);
      expect(caps.hasUsbScanner, isTrue);
      expect(caps.hasCameraScanner, isFalse);
      expect(caps.canSell, isTrue);
      expect(caps.canEditProducts, isFalse);
    });

    test('web flags are accurate for admin vs cashier', () {
      const adminWeb = PlatformCapabilities.fromPlatform(
        platform: TargetPlatform.linux,
        isWeb: true,
        role: UserRole.admin,
      );
      const cashierWeb = PlatformCapabilities.fromPlatform(
        platform: TargetPlatform.linux,
        isWeb: true,
        role: UserRole.cashier,
      );

      expect(adminWeb.isWeb, isTrue);
      expect(adminWeb.isKiosk, isFalse);
      expect(adminWeb.hasUsbScanner, isFalse);
      expect(adminWeb.hasCameraScanner, isTrue);
      expect(adminWeb.canSell, isTrue);
      expect(adminWeb.canEditProducts, isTrue);
      expect(cashierWeb.canEditProducts, isFalse);
    });

    test('mobile flags never allow selling or product editing', () {
      const android = PlatformCapabilities.fromPlatform(
        platform: TargetPlatform.android,
        isWeb: false,
        role: UserRole.admin,
      );
      const ios = PlatformCapabilities.fromPlatform(
        platform: TargetPlatform.iOS,
        isWeb: false,
        role: UserRole.stockKeeper,
      );

      for (final caps in [android, ios]) {
        expect(caps.isMobile, isTrue);
        expect(caps.isKiosk, isFalse);
        expect(caps.hasUsbScanner, isFalse);
        expect(caps.hasCameraScanner, isTrue);
        expect(caps.canSell, isFalse);
        expect(caps.canEditProducts, isFalse);
      }
    });
  });
}
