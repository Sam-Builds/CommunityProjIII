import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiosk/main.dart';
import 'package:kiosk/src/screens/sale_screen.dart';
import 'package:kiosk/src/state/kiosk_controller.dart';
import 'package:shared/shared.dart';

void main() {
  testWidgets(
    'kiosk switches English/Kannada on login without losing entered username',
    (tester) async {
      tester.view.physicalSize = const Size(1366, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final storage = InMemoryLocaleStorage();
      final localeCtrl = LocaleController(storage: storage);
      final ctrl = KioskController(
        apiClient: ApiClient(
          baseUrl: 'http://localhost',
          tokenStorage: InMemoryTokenStorage(),
        ),
        capabilities: const PlatformCapabilities.fromPlatform(
          platform: TargetPlatform.linux,
          isWeb: false,
          kioskMode: true,
        ),
      );

      await tester.pumpWidget(
        ShopPosKioskApp(controller: ctrl, localeController: localeCtrl),
      );
      await tester.pumpAndSettle();

      expect(find.text('Counter sign-in'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'cashier1');
      await tester.tap(find.byType(LanguageSwitchButton));
      await tester.pumpAndSettle();

      expect(localeCtrl.locale, const Locale('kn'));
      expect(find.text('ಕೌಂಟರ್ ಲಾಗಿನ್'), findsOneWidget);
      expect(find.text('cashier1'), findsOneWidget);
      expect(await storage.readLocaleCode(), 'kn');
    },
  );

  testWidgets(
    'kiosk sale screen switches to Kannada preserving cart and renders at 1920x1080 and 1366x768 without overflow',
    (tester) async {
      final localeCtrl = LocaleController(storage: InMemoryLocaleStorage());
      final ctrl = KioskController(
        apiClient: ApiClient(
          baseUrl: 'http://localhost',
          tokenStorage: InMemoryTokenStorage(),
        ),
        capabilities: const PlatformCapabilities.fromPlatform(
          platform: TargetPlatform.linux,
          isWeb: false,
          kioskMode: true,
        ),
      );
      const tea = Product(
        id: 1,
        name: 'Tata tea 1 kg',
        barcode: '8901058000010',
        sku: 'GRO-002',
        categoryId: 1,
        categoryName: 'Groceries',
        sellPricePaise: 52000,
        taxRatePercent: 5,
        stockQuantity: 10,
        lowStockThreshold: 2,
        status: StockStatus.inStock,
        isActive: true,
      );
      ctrl.openShift(200000);
      ctrl.setCatalog(const [tea]);
      ctrl.addProductToCart(tea);

      for (final size in [const Size(1920, 1080), const Size(1366, 768)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          AnimatedBuilder(
            animation: localeCtrl,
            builder: (context, _) => MaterialApp(
              locale: localeCtrl.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ShopPosTheme.light(),
              home: SaleScreen(
                controller: ctrl,
                localeController: localeCtrl,
                onCheckout: () {},
                onOpenHeldSales: () {},
                onOpenShift: () {},
                onOpenSettings: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        if (!localeCtrl.isKannada) {
          await tester.tap(find.byType(LanguageSwitchButton));
          await tester.pumpAndSettle();
        }

        expect(find.text('ಪಾವತಿಗೆ ಮುಂದುವರಿಯಿರಿ'), findsOneWidget);
        expect(find.text('Tata tea 1 kg'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      addTearDown(tester.view.resetPhysicalSize);
    },
  );
}
