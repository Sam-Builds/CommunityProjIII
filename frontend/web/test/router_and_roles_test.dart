import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shop_pos_web/main.dart';
import 'package:shop_pos_web/src/routing/web_router.dart';
import 'package:shop_pos_web/src/state/web_portal_controller.dart';

void main() {
  group('WebRouter', () {
    test('each role gets its exact allowed routes and blocked routes redirect to home', () {
      expect(WebRouter.allowedRoutes(null), [AppRoutes.login]);
      expect(WebRouter.resolveRoute(null, AppRoutes.dashboard), AppRoutes.login);

      // Admin
      expect(WebRouter.allowedRoutes(UserRole.admin), [
        AppRoutes.dashboard,
        AppRoutes.products,
        AppRoutes.categories,
        AppRoutes.inventory,
        AppRoutes.sales,
        AppRoutes.reports,
        AppRoutes.users,
        AppRoutes.auditLog,
        AppRoutes.settings,
      ]);
      expect(
        WebRouter.resolveRoute(UserRole.admin, AppRoutes.auditLog),
        AppRoutes.auditLog,
      );

      // Cashier
      expect(WebRouter.allowedRoutes(UserRole.cashier), [
        AppRoutes.dashboard,
        AppRoutes.products,
        AppRoutes.sales,
      ]);
      expect(
        WebRouter.resolveRoute(UserRole.cashier, AppRoutes.users),
        AppRoutes.dashboard,
      );
      expect(
        WebRouter.resolveRoute(UserRole.cashier, AppRoutes.auditLog),
        AppRoutes.dashboard,
      );

      // StockKeeper
      expect(WebRouter.allowedRoutes(UserRole.stockKeeper), [
        AppRoutes.inventory,
        AppRoutes.products,
        AppRoutes.categories,
        AppRoutes.reports,
      ]);
      expect(
        WebRouter.resolveRoute(UserRole.stockKeeper, AppRoutes.sales),
        AppRoutes.inventory,
      );
      expect(
        WebRouter.resolveRoute(UserRole.stockKeeper, AppRoutes.users),
        AppRoutes.inventory,
      );
    });
  });

  testWidgets('Cashier cannot see Users or Audit log routes and redirects to Cashier view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ctrl = WebPortalController(
      apiClient: ApiClient(
        baseUrl: 'http://localhost',
        tokenStorage: InMemoryTokenStorage(),
      ),
    );
    ctrl.setSession(
      const Session(
        user: User(
          id: 2,
          username: 'cashier1',
          displayName: 'Cashier 1',
          role: UserRole.cashier,
        ),
        token: 'jwt',
      ),
    );

    await tester.pumpWidget(
      ShopPosWebApp(
        controller: ctrl,
        initialRoute: AppRoutes.users,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Users'), findsNothing);
    expect(find.text('Audit log'), findsNothing);
    expect(find.text('My shift'), findsOneWidget);
  });
}
