import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shop_pos_web/src/screens/products_screen.dart';
import 'package:shop_pos_web/src/state/web_portal_controller.dart';

WebPortalController _makeControllerWithProducts() {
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
  ctrl.setCategories(const [
    Category(id: 1, name: 'Grocery', productCount: 1),
    Category(id: 4, name: 'Electronics', productCount: 1),
  ]);
  ctrl.setProducts(const [
    Product(
      id: 1,
      name: 'Samsung 25W charger',
      sku: '884021',
      barcode: '8806090123456',
      categoryId: 4,
      categoryName: 'Electronics',
      costPricePaise: 180_000,
      sellPricePaise: 4_823_000,
      taxRatePercent: 18,
      stockQuantity: 14,
      lowStockThreshold: 5,
      status: StockStatus.inStock,
      isActive: true,
    ),
    Product(
      id: 2,
      name: 'Basmati rice 5 kg',
      sku: '100234',
      barcode: '8901058001012',
      categoryId: 1,
      categoryName: 'Grocery',
      costPricePaise: 52_000,
      sellPricePaise: 60_000,
      taxRatePercent: 5,
      stockQuantity: 0,
      lowStockThreshold: 10,
      status: StockStatus.outOfStock,
      isActive: true,
    ),
  ]);
  return ctrl;
}

void main() {
  testWidgets('ProductsScreen renders at 1440px in light and dark mode without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final ctrl = _makeControllerWithProducts();

    for (final theme in [ShopPosTheme.light(), ShopPosTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: theme,
          home: Scaffold(body: ProductsScreen(controller: ctrl)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Samsung 25W charger'), findsOneWidget);
      expect(find.text('₹48,230.00'), findsOneWidget);
      expect(find.text('Out of stock'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
