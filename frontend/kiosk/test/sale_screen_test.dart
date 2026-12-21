import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiosk/src/screens/sale_screen.dart';
import 'package:kiosk/src/state/kiosk_controller.dart';
import 'package:shared/shared.dart';

KioskController _makeLoadedController() {
  final ctrl = KioskController(
    apiClient: ApiClient(
      baseUrl: 'http://localhost:5000',
      tokenStorage: InMemoryTokenStorage(),
    ),
    capabilities: const PlatformCapabilities.fromPlatform(
      platform: TargetPlatform.windows,
      isWeb: false,
      kioskMode: true,
      role: UserRole.cashier,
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
      token: 'test-token',
    ),
  );
  ctrl.openShift(200_000);
  ctrl.setCatalog(const [
    Product(
      id: 1,
      name: 'Samsung 25W charger',
      sku: '884021',
      barcode: '8806090123456',
      categoryId: 4,
      categoryName: 'Electronics',
      costPricePaise: 180_000,
      sellPricePaise: 245_000,
      taxRatePercent: 18,
      stockQuantity: 14,
      lowStockThreshold: 5,
      status: StockStatus.inStock,
      isActive: true,
    ),
    Product(
      id: 2,
      name: 'Tata tea 1 kg',
      sku: '330871',
      barcode: '8901052002019',
      categoryId: 2,
      categoryName: 'Beverages',
      costPricePaise: 26_000,
      sellPricePaise: 32_000,
      taxRatePercent: 5,
      stockQuantity: 6,
      lowStockThreshold: 10,
      status: StockStatus.lowStock,
      isActive: true,
    ),
  ]);
  return ctrl;
}

Widget _wrapScreen(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ShopPosTheme.light(),
    home: child,
  );
}

void main() {
  testWidgets('scanner barcode + Enter adds one line and refocuses field', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ctrl = _makeLoadedController();

    await tester.pumpWidget(
      _wrapScreen(
        SaleScreen(
          controller: ctrl,
          onCheckout: () {},
          onOpenHeldSales: () {},
          onOpenShift: () {},
          onOpenSettings: () {},
        ),
      ),
    );

    final fieldFinder = find.byType(TextField);
    expect(fieldFinder, findsOneWidget);

    await tester.enterText(fieldFinder, '8806090123456');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(ctrl.cart.length, 1);
    expect(ctrl.cart.first.product.sku, '884021');
    expect(ctrl.cart.first.quantity, 1);

    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.focusNode.hasFocus, isTrue);
  });

  testWidgets('SaleScreen renders at 1920x1080 without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ctrl = _makeLoadedController();
    ctrl.addProductToCart(ctrl.catalog.first);

    await tester.pumpWidget(
      _wrapScreen(
        SaleScreen(
          controller: ctrl,
          onCheckout: () {},
          onOpenHeldSales: () {},
          onOpenShift: () {},
          onOpenSettings: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Samsung 25W charger'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SaleScreen renders at 1366x768 without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ctrl = _makeLoadedController();
    ctrl.addProductToCart(ctrl.catalog.first);
    ctrl.addProductToCart(ctrl.catalog.last);

    await tester.pumpWidget(
      _wrapScreen(
        SaleScreen(
          controller: ctrl,
          onCheckout: () {},
          onOpenHeldSales: () {},
          onOpenShift: () {},
          onOpenSettings: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Samsung 25W charger'), findsOneWidget);
    expect(find.text('Tata tea 1 kg'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
