import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shop_pos_web/main.dart';
import 'package:shop_pos_web/src/state/web_portal_controller.dart';

void main() {
  testWidgets(
    'web portal switches English/Kannada on login and preserves form input',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final storage = InMemoryLocaleStorage();
      final localeCtrl = LocaleController(storage: storage);
      final ctrl = WebPortalController(
        apiClient: ApiClient(
          baseUrl: 'http://localhost',
          tokenStorage: InMemoryTokenStorage(),
        ),
      );

      await tester.pumpWidget(
        ShopPosWebApp(controller: ctrl, localeController: localeCtrl),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'admin');
      await tester.tap(find.byType(LanguageSwitchButton));
      await tester.pumpAndSettle();

      expect(localeCtrl.locale, const Locale('kn'));
      expect(find.text('ಲಾಗಿನ್ ಆಗಿ'), findsNWidgets(2));
      expect(find.text('admin'), findsOneWidget);
      expect(await storage.readLocaleCode(), 'kn');
    },
  );
}
