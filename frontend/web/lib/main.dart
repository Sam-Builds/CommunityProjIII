import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import 'src/routing/web_router.dart';
import 'src/screens/audit_log_screen.dart';
import 'src/screens/categories_screen.dart';
import 'src/screens/dashboard_screen.dart';
import 'src/screens/inventory_screen.dart';
import 'src/screens/login_screen.dart';
import 'src/screens/products_screen.dart';
import 'src/screens/reports_screen.dart';
import 'src/screens/sales_screen.dart';
import 'src/screens/settings_screen.dart';
import 'src/screens/users_screen.dart';
import 'src/state/web_portal_controller.dart';
import 'src/widgets/portal_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.comproj.samstack.site',
  );

  late final WebPortalController controller;
  final localeController = LocaleController();
  unawaited(localeController.load());
  final apiClient = ApiClient(
    baseUrl: baseUrl,
    tokenStorage: InMemoryTokenStorage(),
    onUnauthorized: () => controller.logout(),
  );
  controller = WebPortalController(apiClient: apiClient);

  runApp(
    ShopPosWebApp(
      controller: controller,
      localeController: localeController,
    ),
  );
}

class ShopPosWebApp extends StatefulWidget {
  const ShopPosWebApp({
    super.key,
    required this.controller,
    this.localeController,
    this.initialRoute,
  });

  final WebPortalController controller;
  final LocaleController? localeController;
  final String? initialRoute;

  @override
  State<ShopPosWebApp> createState() => _ShopPosWebAppState();
}

class _ShopPosWebAppState extends State<ShopPosWebApp> {
  late String _requestedRoute = widget.initialRoute ?? AppRoutes.dashboard;
  String _productSearch = '';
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
    setState(() {
      _requestedRoute = route;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final resolvedRoute = WebRouter.resolveRoute(ctrl.role, _requestedRoute);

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
          themeMode: ctrl.themeMode,
          home: Builder(
            builder: (context) {
              final l10n = context.l10n;
              if (resolvedRoute == AppRoutes.login) {
                return WebLoginScreen(
                  controller: ctrl,
                  localeController: _localeController,
                );
              }

              final (String breadcrumb, Widget page) = switch (resolvedRoute) {
                AppRoutes.products => (
                    '${l10n.appTitle} / ${l10n.navProducts}',
                    ProductsScreen(
                      controller: ctrl,
                      initialSearch: _productSearch,
                    ),
                  ),
                AppRoutes.categories => (
                    '${l10n.appTitle} / ${l10n.navCategories}',
                    CategoriesScreen(controller: ctrl),
                  ),
                AppRoutes.inventory => (
                    '${l10n.appTitle} / ${l10n.navInventory}',
                    InventoryScreen(controller: ctrl),
                  ),
                AppRoutes.sales => (
                    '${l10n.appTitle} / ${l10n.navSales}',
                    SalesScreen(controller: ctrl),
                  ),
                AppRoutes.reports => (
                    '${l10n.appTitle} / ${l10n.navReports}',
                    ReportsScreen(controller: ctrl),
                  ),
                AppRoutes.users => (
                    '${l10n.appTitle} / ${l10n.navUsers}',
                    UsersScreen(controller: ctrl),
                  ),
                AppRoutes.auditLog => (
                    '${l10n.appTitle} / ${l10n.navAuditLog}',
                    AuditLogScreen(controller: ctrl),
                  ),
                AppRoutes.settings => (
                    '${l10n.appTitle} / ${l10n.navSettings}',
                    SettingsScreen(controller: ctrl),
                  ),
                _ => (
                    '${l10n.appTitle} / ${l10n.navDashboard}',
                    DashboardScreen(
                      controller: ctrl,
                      onNavigate: _navigate,
                    ),
                  ),
              };

              return PortalShell(
                controller: ctrl,
                localeController: _localeController,
                currentRoute: resolvedRoute,
                breadcrumb: breadcrumb,
                onNavigate: _navigate,
                onGlobalSearch: (query) {
                  setState(() {
                    _productSearch = query;
                    _requestedRoute = AppRoutes.products;
                  });
                },
                child: page,
              );
            },
          ),
        );
      },
    );
  }
}
