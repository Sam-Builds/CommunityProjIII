import 'dart:async';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared/shared.dart';
import 'src/routing/mobile_router.dart';
import 'src/screens/home_screen.dart';
import 'src/screens/login_screen.dart';
import 'src/screens/low_stock_screen.dart';
import 'src/screens/product_detail_screen.dart';
import 'src/screens/scan_screen.dart';
import 'src/screens/search_screen.dart';
import 'src/screens/settings_screen.dart';
import 'src/screens/stock_in_screen.dart';
import 'src/state/mobile_controller.dart';
import 'src/widgets/mobile_bottom_bar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.comproj.samstack.site',
  );

  late final MobileController controller;
  final localeController = LocaleController();
  unawaited(localeController.load());
  final apiClient = ApiClient(
    baseUrl: defaultBaseUrl,
    onUnauthorized: () => controller.logout(),
  );
  controller = MobileController(
    apiClient: apiClient,
    initialServerUrl: defaultBaseUrl,
  );

  await controller.initFromCache();
  try {
    final info = await PackageInfo.fromPlatform();
    controller.setAppVersion(info.version);
  } catch (_) {
    // Keep default version when platform channel is unavailable in tests.
  }

  runApp(
    ShopPosMobileApp(
      controller: controller,
      localeController: localeController,
    ),
  );
}

class ShopPosMobileApp extends StatefulWidget {
  const ShopPosMobileApp({
    super.key,
    required this.controller,
    this.localeController,
    this.initialRoute,
  });

  final MobileController controller;
  final LocaleController? localeController;
  final String? initialRoute;

  @override
  State<ShopPosMobileApp> createState() => _ShopPosMobileAppState();
}

class _ShopPosMobileAppState extends State<ShopPosMobileApp> {
  late String _requestedRoute = widget.initialRoute ?? AppRoutes.home;
  Product? _selectedProduct;
  String _searchQuery = '';
  late final LocaleController _localeController =
      widget.localeController ?? LocaleController();
  late final bool _ownsLocaleController = widget.localeController == null;

  @override
  void initState() {
    super.initState();
    if (_ownsLocaleController) {
      unawaited(_localeController.load());
    }
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    if (_ownsLocaleController) {
      _localeController.dispose();
    }
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _navigate(String route) {
    setState(() => _requestedRoute = route);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final resolvedRoute = MobileRouter.resolveRoute(ctrl.role, _requestedRoute);
    final homeRoute = MobileRouter.homeRoute(ctrl.role);

    final showBottomBar = ctrl.role != null &&
        (resolvedRoute == AppRoutes.home ||
            resolvedRoute == AppRoutes.priceCheck ||
            resolvedRoute == AppRoutes.lowStock ||
            resolvedRoute == AppRoutes.search ||
            resolvedRoute == AppRoutes.settings);

    Widget screen;
    if (resolvedRoute == AppRoutes.login) {
      screen = MobileLoginScreen(
        controller: ctrl,
        localeController: _localeController,
      );
    } else {
      switch (resolvedRoute) {
        case AppRoutes.scan:
          screen = ScanScreen(
            controller: ctrl,
            onClose: () => _navigate(homeRoute),
            onFoundProduct: (product) {
              _selectedProduct = product;
              _navigate(AppRoutes.productDetail);
            },
            onSearchFallback: (query) {
              _searchQuery = query;
              _navigate(AppRoutes.search);
            },
          );
          break;
        case AppRoutes.productDetail:
          final product = _selectedProduct ??
              (ctrl.products.isNotEmpty ? ctrl.products.first : null);
          if (product == null) {
            screen = HomeScreen(
              controller: ctrl,
              onScan: () => _navigate(AppRoutes.scan),
              onSearch: () => _navigate(AppRoutes.search),
              onOpenLowStock: () => _navigate(AppRoutes.lowStock),
              onOpenProduct: (p) {
                _selectedProduct = p;
                _navigate(AppRoutes.productDetail);
              },
            );
          } else {
            screen = ProductDetailScreen(
              controller: ctrl,
              product: product,
              onBack: () => _navigate(homeRoute),
              onStockIn: (p) {
                _selectedProduct = p;
                _navigate(AppRoutes.stockIn);
              },
            );
          }
          break;
        case AppRoutes.stockIn:
          final product = _selectedProduct ??
              (ctrl.products.isNotEmpty ? ctrl.products.first : null);
          if (product == null) {
            screen = HomeScreen(
              controller: ctrl,
              onScan: () => _navigate(AppRoutes.scan),
              onSearch: () => _navigate(AppRoutes.search),
              onOpenLowStock: () => _navigate(AppRoutes.lowStock),
              onOpenProduct: (p) {
                _selectedProduct = p;
                _navigate(AppRoutes.productDetail);
              },
            );
          } else {
            screen = StockInScreen(
              controller: ctrl,
              product: product,
              onBack: () => _navigate(AppRoutes.productDetail),
            );
          }
          break;
        case AppRoutes.lowStock:
          screen = LowStockScreen(
            controller: ctrl,
            onBack: () => _navigate(homeRoute),
            onOpenProduct: (p) {
              _selectedProduct = p;
              _navigate(AppRoutes.productDetail);
            },
          );
          break;
        case AppRoutes.search:
          screen = SearchScreen(
            controller: ctrl,
            initialQuery: _searchQuery,
            onBack: () => _navigate(homeRoute),
            onOpenProduct: (p) {
              _selectedProduct = p;
              _navigate(AppRoutes.productDetail);
            },
          );
          break;
        case AppRoutes.settings:
          screen = MobileSettingsScreen(
            controller: ctrl,
            localeController: _localeController,
          );
          break;
        case AppRoutes.priceCheck:
        case AppRoutes.home:
        default:
          screen = HomeScreen(
            controller: ctrl,
            localeController: _localeController,
            onScan: () => _navigate(AppRoutes.scan),
            onSearch: () => _navigate(AppRoutes.search),
            onOpenLowStock: () => _navigate(AppRoutes.lowStock),
            onOpenProduct: (p) {
              _selectedProduct = p;
              _navigate(AppRoutes.productDetail);
            },
          );
          break;
      }
    }

    return AnimatedBuilder(
      animation: _localeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Shop POS',
          debugShowCheckedModeBanner: false,
          locale: _localeController.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ShopPosTheme.light(),
          darkTheme: ShopPosTheme.dark(),
          home: showBottomBar
              ? Scaffold(
                  body: screen,
                  bottomNavigationBar: MobileBottomBar(
                    currentRoute: resolvedRoute,
                    homeRoute: homeRoute,
                    onNavigate: _navigate,
                  ),
                )
              : screen,
        );
      },
    );
  }
}
