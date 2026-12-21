import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiosk/src/screens/discount_dialog.dart';
import 'package:kiosk/src/screens/payment_screen.dart';
import 'package:kiosk/src/state/kiosk_controller.dart';
import 'package:shared/shared.dart';

class _RecordingHttpAdapter implements HttpClientAdapter {
  _RecordingHttpAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

KioskController _makeController({
  required Dio dio,
  bool connected = true,
  Future<bool> Function(String pin)? managerPinVerifier,
}) {
  final ctrl = KioskController(
    apiClient: ApiClient(
      baseUrl: 'http://localhost:5000',
      tokenStorage: InMemoryTokenStorage(),
      dio: dio,
    ),
    capabilities: const PlatformCapabilities.fromPlatform(
      platform: TargetPlatform.linux,
      isWeb: false,
      kioskMode: true,
      role: UserRole.cashier,
    ),
    initialConnected: connected,
    managerPinVerifier: managerPinVerifier,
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
  ctrl.addProductToCart(
    const Product(
      id: 1,
      name: 'Colgate 200 g',
      sku: '409912',
      barcode: '8901314007019',
      categoryId: 5,
      categoryName: 'Personal care',
      costPricePaise: 8_500,
      sellPricePaise: 10_000,
      taxRatePercent: 18,
      stockQuantity: 30,
      lowStockThreshold: 10,
      status: StockStatus.inStock,
      isActive: true,
    ),
  );
  return ctrl;
}

void main() {
  testWidgets('DiscountDialog blocks discount above 10% when wrong manager PIN is entered', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    DiscountConfig? applied;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () async {
                  applied = await DiscountDialog.show(
                    context,
                    subtotalPaise: 10_000,
                    onVerifyManagerPin: (pin) async => pin == '1234',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('15%'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), 'VIP');
    await tester.enterText(find.byType(TextField).at(2), '9999');

    await tester.tap(find.widgetWithText(FilledButton, 'Apply discount'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect manager PIN.'), findsOneWidget);
    expect(applied, isNull);
  });

  testWidgets('Cash underpayment blocks completing sale on PaymentScreen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final adapter = _RecordingHttpAdapter(
      (_) => ResponseBody.fromString('{}', 200),
    );
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'))
      ..httpClientAdapter = adapter;
    final ctrl = _makeController(dio: dio);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: PaymentScreen(
          controller: ctrl,
          onBackToSale: () {},
          onSaleCompleted: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Total due is 11,800 paise (₹118). Enter ₹50 (underpayment).
    await tester.enterText(find.byType(TextField), '50');
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Complete sale'),
    );
    expect(button.onPressed, isNull);

    await expectLater(
      ctrl.completeSale(
        paymentOption: KioskPaymentOption.cash,
        amountTenderedPaise: 5_000,
      ),
      throwsA(isA<ApiException>()),
    );
    expect(adapter.requests, isEmpty);
  });

  testWidgets('Offline state disables Complete sale and sends no sale request', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final adapter = _RecordingHttpAdapter(
      (_) => ResponseBody.fromString('{}', 200),
    );
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'))
      ..httpClientAdapter = adapter;
    final ctrl = _makeController(dio: dio, connected: false);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: PaymentScreen(
          controller: ctrl,
          onBackToSale: () {},
          onSaleCompleted: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Complete sale'),
    );
    expect(button.onPressed, isNull);
    expect(adapter.requests, isEmpty);
  });

  testWidgets('Tapping Other and completing sale sends Other to API and excludes from expected cash', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1366, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final adapter = _RecordingHttpAdapter((options) {
      return ResponseBody.fromString(
        jsonEncode({
          'id': 1,
          'billNumber': '#1001',
          'cashierId': 2,
          'cashierName': 'Cashier 1',
          'paymentMethod': 'Other',
          'status': 'Completed',
          'subtotalPaise': 10000,
          'discountPaise': 0,
          'taxTotalPaise': 1800,
          'totalPaise': 11800,
          'amountTenderedPaise': 11800,
          'changeDuePaise': 0,
          'createdAt': '2026-12-20T14:00:00Z',
          'lines': [],
        }),
        201,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:5000'))
      ..httpClientAdapter = adapter;
    final ctrl = _makeController(dio: dio);

    Sale? completed;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: PaymentScreen(
          controller: ctrl,
          onBackToSale: () {},
          onSaleCompleted: (s) => completed = s,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Complete sale'));
    await tester.pumpAndSettle();

    expect(adapter.requests.length, 1);
    final sentBody = adapter.requests.single.data as Map<String, dynamic>;
    expect(sentBody['paymentMethod'], 'Other');
    expect(completed?.paymentMethod, PaymentMethod.other);
    expect(ctrl.shift.expectedCashPaise, 200_000);
  });
}
