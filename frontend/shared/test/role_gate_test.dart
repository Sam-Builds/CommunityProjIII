import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('RoleGate', () {
    test('unauthenticated user can only access login', () {
      expect(RoleGate.allowedRoutes(null), [AppRoutes.login]);
      expect(RoleGate.canAccess(null, AppRoutes.dashboard), isFalse);
      expect(RoleGate.canAccess(null, AppRoutes.login), isTrue);
    });

    test('admin can access all routes on web/kiosk', () {
      final routes = RoleGate.allowedRoutes(UserRole.admin);
      expect(routes, AppRoutes.all);
      expect(RoleGate.canAccess(UserRole.admin, AppRoutes.users), isTrue);
      expect(RoleGate.canAccess(UserRole.admin, AppRoutes.auditLog), isTrue);
    });

    test('cashier gets cashier routes and cannot access users or inventory', () {
      final routes = RoleGate.allowedRoutes(UserRole.cashier);
      expect(routes, [
        AppRoutes.login,
        AppRoutes.dashboard,
        AppRoutes.sales,
        AppRoutes.products,
        AppRoutes.kioskSale,
        AppRoutes.payment,
        AppRoutes.receipt,
        AppRoutes.shift,
        AppRoutes.heldSales,
      ]);
      expect(RoleGate.canAccess(UserRole.cashier, AppRoutes.users), isFalse);
      expect(RoleGate.canAccess(UserRole.cashier, AppRoutes.reports), isFalse);
    });

    test('mobile admin gets mobile admin routes', () {
      const mobileCaps = PlatformCapabilities.fromPlatform(
        platform: TargetPlatform.android,
        isWeb: false,
      );
      expect(
        RoleGate.allowedRoutes(UserRole.admin, capabilities: mobileCaps),
        [
          AppRoutes.home,
          AppRoutes.scan,
          AppRoutes.search,
          AppRoutes.productDetail,
          AppRoutes.stockIn,
          AppRoutes.lowStock,
          AppRoutes.settings,
          AppRoutes.offline,
        ],
      );
    });

    test('mobile cashier cannot sell and gets mobile cashier routes', () {
      const mobileCaps = PlatformCapabilities.fromPlatform(
        platform: TargetPlatform.android,
        isWeb: false,
      );
      final routes = RoleGate.allowedRoutes(
        UserRole.cashier,
        capabilities: mobileCaps,
      );
      expect(routes, [
        AppRoutes.priceCheck,
        AppRoutes.scan,
        AppRoutes.search,
        AppRoutes.productDetail,
        AppRoutes.settings,
        AppRoutes.offline,
      ]);
      expect(
        RoleGate.canAccess(
          UserRole.cashier,
          AppRoutes.kioskSale,
          capabilities: mobileCaps,
        ),
        isFalse,
      );
    });

    test('mobile stockKeeper gets mobile stockKeeper routes', () {
      const mobileCaps = PlatformCapabilities.fromPlatform(
        platform: TargetPlatform.iOS,
        isWeb: false,
      );
      expect(
        RoleGate.allowedRoutes(UserRole.stockKeeper, capabilities: mobileCaps),
        [
          AppRoutes.home,
          AppRoutes.scan,
          AppRoutes.search,
          AppRoutes.productDetail,
          AppRoutes.stockIn,
          AppRoutes.lowStock,
          AppRoutes.settings,
          AppRoutes.offline,
        ],
      );
    });

    test('stockKeeper gets inventory, products, categories, and reports only', () {
      final routes = RoleGate.allowedRoutes(UserRole.stockKeeper);
      expect(routes, [
        AppRoutes.login,
        AppRoutes.inventory,
        AppRoutes.products,
        AppRoutes.categories,
        AppRoutes.reports,
      ]);
      expect(RoleGate.canAccess(UserRole.stockKeeper, AppRoutes.users), isFalse);
      expect(RoleGate.canAccess(UserRole.stockKeeper, AppRoutes.sales), isFalse);
    });
  });
}
