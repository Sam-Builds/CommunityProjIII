import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';
import 'package:shop_pos_web/src/screens/dashboard_screen.dart';
import 'package:shop_pos_web/src/screens/reports_screen.dart';
import 'package:shop_pos_web/src/screens/settings_screen.dart';
import 'package:shop_pos_web/src/state/web_portal_controller.dart';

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

void main() {
  testWidgets('Dashboard KPI formats 48230000 paise as ₹4,82,300 and renders charts', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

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
        cashierId: 1,
        cashierName: 'Store owner',
        paymentMethod: PaymentMethod.cash,
        status: SaleStatus.completed,
        subtotalPaise: 48_230_000,
        discountPaise: 0,
        taxTotalPaise: 0,
        totalPaise: 48_230_000,
        amountTenderedPaise: 48_230_000,
        changeDuePaise: 0,
        createdAt: DateTime.now().toUtc(),
        lines: const [],
      ),
    ]);
    ctrl.setDailySales([
      DailySalesReport(
        date: DateTime.utc(2026, 12, 14),
        billCount: 2,
        revenuePaise: 120_000,
        taxPaise: 6_000,
      ),
    ]);
    ctrl.setProductPerformance(const [
      ProductPerformanceReport(
        productId: 1,
        productName: 'Basmati rice 5 kg',
        sku: '100234',
        unitsSold: 10,
        revenuePaise: 600_000,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: Scaffold(
          body: DashboardScreen(controller: ctrl, onNavigate: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹4,82,300'), findsAtLeastNWidgets(1));
    expect(find.text('Sales this week'), findsOneWidget);
    expect(find.text('Top products'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ReportsScreen renders Daily sales bar chart at 1440px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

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
    ctrl.setDailySales([
      DailySalesReport(
        date: DateTime.utc(2026, 12, 20),
        billCount: 3,
        revenuePaise: 245_000,
        taxPaise: 12_250,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: Scaffold(body: ReportsScreen(controller: ctrl)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily sales'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SettingsScreen saves to API and displays error when save fails', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    var shouldFail = false;
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))
      ..httpClientAdapter = _FakeAdapter((options) {
        if (shouldFail) {
          return ResponseBody.fromString('Forbidden', 403);
        }
        return ResponseBody.fromString(
          jsonEncode(options.data),
          200,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        );
      });

    final ctrl = WebPortalController(
      apiClient: ApiClient(
        baseUrl: 'http://localhost',
        tokenStorage: InMemoryTokenStorage(),
        dio: dio,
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

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ShopPosTheme.light(),
        home: Scaffold(body: SettingsScreen(controller: ctrl)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Settings saved.'), findsOneWidget);

    shouldFail = true;
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not save settings:'), findsOneWidget);
  });
}
