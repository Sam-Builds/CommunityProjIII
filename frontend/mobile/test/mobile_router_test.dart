import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/routing/mobile_router.dart';
import 'package:shared/shared.dart';

void main() {
  group('MobileRouter', () {
    test('each role gets its exact mobile routes and blocked routes redirect to home', () {
      expect(MobileRouter.allowedRoutes(null), [AppRoutes.login]);
      expect(MobileRouter.resolveRoute(null, AppRoutes.home), AppRoutes.login);

      // Admin
      expect(MobileRouter.allowedRoutes(UserRole.admin), [
        AppRoutes.home,
        AppRoutes.scan,
        AppRoutes.search,
        AppRoutes.productDetail,
        AppRoutes.stockIn,
        AppRoutes.lowStock,
        AppRoutes.settings,
        AppRoutes.offline,
      ]);
      expect(
        MobileRouter.resolveRoute(UserRole.admin, AppRoutes.kioskSale),
        AppRoutes.home,
      );

      // Cashier
      expect(MobileRouter.allowedRoutes(UserRole.cashier), [
        AppRoutes.priceCheck,
        AppRoutes.scan,
        AppRoutes.search,
        AppRoutes.productDetail,
        AppRoutes.settings,
        AppRoutes.offline,
      ]);
      expect(
        MobileRouter.resolveRoute(UserRole.cashier, AppRoutes.stockIn),
        AppRoutes.priceCheck,
      );
      expect(
        MobileRouter.resolveRoute(UserRole.cashier, AppRoutes.lowStock),
        AppRoutes.priceCheck,
      );

      // StockKeeper
      expect(MobileRouter.allowedRoutes(UserRole.stockKeeper), [
        AppRoutes.home,
        AppRoutes.scan,
        AppRoutes.search,
        AppRoutes.productDetail,
        AppRoutes.stockIn,
        AppRoutes.lowStock,
        AppRoutes.settings,
        AppRoutes.offline,
      ]);
      expect(
        MobileRouter.resolveRoute(UserRole.stockKeeper, AppRoutes.sales),
        AppRoutes.home,
      );
    });
  });
}
