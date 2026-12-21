import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('LocaleController', () {
    test('defaults to English and toggles with persistence', () async {
      final storage = InMemoryLocaleStorage();
      final controller = LocaleController(storage: storage);

      expect(controller.locale, const Locale('en'));
      expect(controller.isKannada, isFalse);

      await controller.toggle();
      expect(controller.locale, const Locale('kn'));
      expect(controller.isKannada, isTrue);
      expect(await storage.readLocaleCode(), 'kn');

      final restored = LocaleController(storage: storage);
      await restored.load();
      expect(restored.locale, const Locale('kn'));
      expect(restored.isKannada, isTrue);
    });

    test('persists with PrefsLocaleStorage across launches', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = LocaleController(storage: PrefsLocaleStorage());
      await controller.setLocale(const Locale('kn'));

      final nextLaunch = LocaleController(storage: PrefsLocaleStorage());
      await nextLaunch.load();
      expect(nextLaunch.locale, const Locale('kn'));
    });
  });

  group('LanguageSwitchButton & AppLocalizations', () {
    testWidgets('switches immediately between English and Kannada', (tester) async {
      final controller = LocaleController(storage: InMemoryLocaleStorage());

      await tester.pumpWidget(
        AnimatedBuilder(
          animation: controller,
          builder: (context, _) {
            return MaterialApp(
              locale: controller.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (context) => Column(
                    children: [
                      LanguageSwitchButton(controller: controller),
                      Text(context.l10n.commonSignIn),
                      Text(PaymentMethod.cash.localizedLabel(context.l10n)),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Cash'), findsOneWidget);

      await tester.tap(find.byType(LanguageSwitchButton));
      await tester.pumpAndSettle();

      expect(controller.locale, const Locale('kn'));
      expect(find.text('ಲಾಗಿನ್ ಆಗಿ'), findsOneWidget);
      expect(find.text('ನಗದು'), findsOneWidget);
    });

    test('ApiErrorLocalizer maps error codes for English and Kannada', () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final kn = await AppLocalizations.delegate.load(const Locale('kn'));

      const err = ApiException(
        statusCode: 400,
        code: 'SALE_UNDERPAYMENT',
        message: 'raw',
      );
      expect(
        ApiErrorLocalizer.localize(en, err),
        'Amount tendered is less than the total due.',
      );
      expect(
        ApiErrorLocalizer.localize(kn, err),
        'ನೀಡಿದ ಮೊತ್ತ ಪಾವತಿಸಬೇಕಾದ ಮೊತ್ತಕ್ಕಿಂತ ಕಡಿಮೆಯಿದೆ.',
      );
    });
  });
}
