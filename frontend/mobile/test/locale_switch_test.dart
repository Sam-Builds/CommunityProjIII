import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';
import 'package:mobile/src/screens/home_screen.dart';
import 'package:mobile/src/state/mobile_controller.dart';
import 'package:shared/shared.dart';

void main() {
  testWidgets(
    'mobile switches English/Kannada on login without losing entered username',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final storage = InMemoryLocaleStorage();
      final localeCtrl = LocaleController(storage: storage);
      final ctrl = MobileController(
        apiClient: ApiClient(
          baseUrl: 'http://localhost',
          tokenStorage: InMemoryTokenStorage(),
        ),
        initialServerUrl: 'http://localhost',
      );

      await tester.pumpWidget(
        ShopPosMobileApp(controller: ctrl, localeController: localeCtrl),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'stock1');
      await tester.tap(find.byType(LanguageSwitchButton));
      await tester.pumpAndSettle();

      expect(localeCtrl.locale, const Locale('kn'));
      expect(find.text('ಮತ್ತೆ ಸ್ವಾಗತ'), findsOneWidget);
      expect(find.text('stock1'), findsOneWidget);
      expect(await storage.readLocaleCode(), 'kn');
    },
  );

  testWidgets(
    'mobile HomeScreen renders in Kannada at 360px wide without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final localeCtrl = LocaleController(
        storage: InMemoryLocaleStorage('kn'),
        initialLocale: const Locale('kn'),
      );
      final ctrl = MobileController(
        apiClient: ApiClient(
          baseUrl: 'http://localhost',
          tokenStorage: InMemoryTokenStorage(),
        ),
        initialServerUrl: 'http://localhost',
      );

      await tester.pumpWidget(
        AnimatedBuilder(
          animation: localeCtrl,
          builder: (context, _) => MaterialApp(
            locale: localeCtrl.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ShopPosTheme.light(),
            home: HomeScreen(
              controller: ctrl,
              localeController: localeCtrl,
              onScan: () {},
              onSearch: () {},
              onOpenLowStock: () {},
              onOpenProduct: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ಕೌಂಟರ್ ಸ್ಟಾಕ್'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
