import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/data/mobile_cache.dart';
import 'package:mobile/src/screens/home_screen.dart';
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

const _sampleProducts = [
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
];

void main() {
  testWidgets('Offline banner shows when offline and clears when connection comes back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    var failNetwork = true;
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'))
      ..httpClientAdapter = _FakeAdapter((options) {
        if (failNetwork) {
          throw DioException.connectionError(
            requestOptions: options,
            reason: 'Offline',
          );
        }
        if (options.path == '/api/settings') {
          return ResponseBody.fromString(
            jsonEncode(const ShopSettings().toJson()),
            200,
            headers: {
              Headers.contentTypeHeader: ['application/json'],
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode(_sampleProducts.map((p) => p.toJson()).toList()),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      });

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
    ctrl.setProducts(_sampleProducts);
    ctrl.setOffline(true, lastSyncAt: DateTime(2026, 12, 20, 10, 18));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: ListenableBuilder(
          listenable: ctrl,
          builder: (_, _) => HomeScreen(
            controller: ctrl,
            onScan: () {},
            onSearch: () {},
            onOpenLowStock: () {},
            onOpenProduct: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No connection'), findsOneWidget);

    // Restore connection and tap Retry
    failNetwork = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('No connection'), findsNothing);
    expect(ctrl.isOffline, isFalse);
  });

  testWidgets('HomeScreen renders at 360px and 390px wide without overflow', (
    tester,
  ) async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'))
      ..httpClientAdapter = _FakeAdapter(
        (_) => ResponseBody.fromString('[]', 200),
      );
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
    ctrl.setProducts(_sampleProducts);

    for (final width in [360.0, 390.0]) {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ShopPosTheme.light(),
          home: HomeScreen(
            controller: ctrl,
            onScan: () {},
            onSearch: () {},
            onOpenLowStock: () {},
            onOpenProduct: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Counter stock'), findsOneWidget);
      expect(find.text('Samsung 25W charger'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
  });
}
