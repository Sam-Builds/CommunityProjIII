import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shop_pos_web/src/screens/reports_screen.dart';
import 'package:shop_pos_web/src/screens/sales_screen.dart';
import 'package:shop_pos_web/src/state/web_portal_controller.dart';

WebPortalController _makeAdminController() {
  final ctrl = WebPortalController(
    apiClient: ApiClient(
      baseUrl: 'http://localhost',
      tokenStorage: InMemoryTokenStorage(),
    ),
  );
  ctrl.setSession(
    const Session(
      user: User(
        id: 1,
        username: 'admin',
        displayName: 'Store owner',
        role: UserRole.admin,
      ),
      token: 'jwt',
    ),
  );
  ctrl.setSales([
    Sale(
      id: 1,
      billNumber: '#1049',
      cashierId: 2,
      cashierName: 'Cashier 1',
      paymentMethod: PaymentMethod.cash,
      status: SaleStatus.completed,
      subtotalPaise: 100_000,
      discountPaise: 0,
      taxTotalPaise: 5_000,
      totalPaise: 105_000,
      amountTenderedPaise: 105_000,
      changeDuePaise: 0,
      createdAt: DateTime.utc(2026, 12, 20, 10, 44),
      lines: const [],
    ),
    Sale(
      id: 2,
      billNumber: '#1050',
      cashierId: 2,
      cashierName: 'Cashier 1',
      paymentMethod: PaymentMethod.other,
      status: SaleStatus.completed,
      subtotalPaise: 400_000,
      discountPaise: 0,
      taxTotalPaise: 82_300,
      totalPaise: 48_230_000,
      amountTenderedPaise: 48_230_000,
      changeDuePaise: 0,
      createdAt: DateTime.utc(2026, 12, 20, 11, 0),
      lines: const [],
    ),
  ]);
  return ctrl;
}

void main() {
  testWidgets('SalesScreen displays Other payment method and Indian rupee formatting', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ctrl = _makeAdminController();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: Scaffold(body: SalesScreen(controller: ctrl)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('#1050'), findsOneWidget);
    expect(find.text('Other'), findsAtLeastNWidgets(2)); // filter chip + cell
    expect(find.text('₹4,82,300'), findsOneWidget);
  });

  testWidgets('ReportsScreen shows Other row and excludes Other from Cash sales only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ctrl = _makeAdminController();

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: Scaffold(body: ReportsScreen(controller: ctrl)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Other'), findsOneWidget);
    expect(find.text('₹4,82,300'), findsOneWidget);
    // Cash sales only card must show ₹1,050 (105,000 paise), NOT including Other (₹4,82,300)
    expect(find.text('₹1,050'), findsNWidgets(2)); // KPI card + Cash table row
  });
}
