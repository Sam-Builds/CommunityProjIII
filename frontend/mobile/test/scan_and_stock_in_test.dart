import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mobile/src/data/mobile_cache.dart';
import 'package:mobile/src/screens/scan_screen.dart';
import 'package:mobile/src/screens/stock_in_screen.dart';
import 'package:mobile/src/state/mobile_controller.dart';
import 'package:shared/shared.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);
  final ResponseBody Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

const _charger = Product(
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
);

MobileController _makeController({
  required Dio dio,
  bool offline = false,
}) {
  final ctrl = MobileController(
    apiClient: ApiClient(
      baseUrl: 'http://localhost:5000',
      tokenStorage: InMemoryTokenStorage(),
      dio: dio,
    ),
    cache: InMemoryMobileCache(),
  );
  ctrl.setSession(
    const Session(
      user: User(
        id: 3,
        username: 'stockkeeper',
        displayName: 'Stock keeper',
        role: UserRole.stockKeeper,
      ),
      token: 'jwt',
    ),
  );
  ctrl.setProducts(const [_charger]);
  ctrl.setOffline(offline, lastSyncAt: DateTime(2026, 12, 20, 10, 18));
  return ctrl;
}

void main() {
  test('duplicate barcode scan within 2 seconds does not fire twice', () {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'))
      ..httpClientAdapter = _FakeAdapter(
        (_) => ResponseBody.fromString('{}', 200),
      );
    final ctrl = _makeController(dio: dio);
    final t0 = DateTime(2026, 12, 20, 10, 0, 0);

    expect(ctrl.shouldProcessBarcode('8806090123456', now: t0), isTrue);
    expect(
      ctrl.shouldProcessBarcode(
        '8806090123456',
        now: t0.add(const Duration(milliseconds: 1500)),
      ),
      isFalse,
    );
    expect(
      ctrl.shouldProcessBarcode(
        '8806090123456',
        now: t0.add(const Duration(seconds: 3)),
      ),
      isTrue,
    );
  });

  testWidgets('ScanScreen opens ProductDetail when barcode found and shows Not found when missing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'))
      ..httpClientAdapter = _FakeAdapter((options) {
        if (options.path.endsWith('8806090123456')) {
          return ResponseBody.fromString(
            jsonEncode(_charger.toJson()),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        }
        return ResponseBody.fromString('Not found', 404);
      });
    final ctrl = _makeController(dio: dio);

    Product? found;
    late ValueChanged<String> triggerScan;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: ScanScreen(
          controller: ctrl,
          onClose: () {},
          onFoundProduct: (p) => found = p,
          onSearchFallback: (_) {},
          scannerBuilder: (onBarcode) {
            triggerScan = onBarcode;
            return const Center(child: Text('Mock camera'));
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Missing barcode shows "Not found"
    triggerScan('9999999999');
    await tester.pumpAndSettle();
    expect(find.text('Not found'), findsOneWidget);
    expect(found, isNull);

    // Valid barcode triggers onFoundProduct
    triggerScan('8806090123456');
    await tester.pumpAndSettle();
    expect(found?.sku, '884021');
  });

  testWidgets('StockInScreen enforces minimum quantity 1 and blocks Save stock in when offline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'))
      ..httpClientAdapter = _FakeAdapter(
        (_) => ResponseBody.fromString('{}', 200),
      );
    final ctrl = _makeController(dio: dio, offline: true);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: StockInScreen(
          controller: ctrl,
          product: _charger,
          onBack: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Save stock in is disabled while offline
    final saveButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save stock in'),
    );
    expect(saveButton.onPressed, isNull);
    expect(
      find.text(
        'No connection. Stock changes need to be saved when you are back online.',
      ),
      findsOneWidget,
    );

    // Decrement from 10 down to 1; cannot go below 1
    final decrementFinder = find.byIcon(Symbols.remove);
    for (var i = 0; i < 12; i++) {
      await tester.tap(decrementFinder);
      await tester.pump();
    }
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsNothing);

    await expectLater(
      ctrl.saveStockIn(productId: _charger.id, quantity: 0),
      throwsA(isA<ApiException>()),
    );
  });
}
