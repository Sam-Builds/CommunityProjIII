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

  // When served from the same origin as the API, empty baseUrl resolves relative /api routes.
  const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');

  late final WebPortalController controller;
  final apiClient = ApiClient(
    baseUrl: baseUrl,
    tokenStorage: InMemoryTokenStorage(),
    onUnauthorized: () => controller.logout(),
  );
  controller = WebPortalController(apiClient: apiClient);

  runApp(ShopPosWebApp(controller: controller));
}

class ShopPosWebApp extends StatefulWidget {
  const ShopPosWebApp({
    super.key,
    required this.controller,
    this.initialRoute,
  });

  final WebPortalController controller;
  final String? initialRoute;

  @override
  State<ShopPosWebApp> createState() => _ShopPosWebAppState();
}

class _ShopPosWebAppState extends State<ShopPosWebApp> {
  late String _requestedRoute = widget.initialRoute ?? AppRoutes.dashboard;
  String _productSearch = '';

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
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

    Widget body;
    if (resolvedRoute == AppRoutes.login) {
      body = WebLoginScreen(controller: ctrl);
    } else {
      final (String breadcrumb, Widget page) = switch (resolvedRoute) {
        AppRoutes.products => (
            'Shop POS / Products',
            ProductsScreen(
              controller: ctrl,
              initialSearch: _productSearch,
            ),
          ),
        AppRoutes.categories => (
            'Shop POS / Categories',
            CategoriesScreen(controller: ctrl),
          ),
        AppRoutes.inventory => (
            'Shop POS / Inventory',
            InventoryScreen(controller: ctrl),
          ),
        AppRoutes.sales => (
            'Shop POS / Sales',
            SalesScreen(controller: ctrl),
          ),
        AppRoutes.reports => (
            'Shop POS / Reports',
            ReportsScreen(controller: ctrl),
          ),
        AppRoutes.users => (
            'Shop POS / Users',
            UsersScreen(controller: ctrl),
          ),
        AppRoutes.auditLog => (
            'Shop POS / Audit log',
            AuditLogScreen(controller: ctrl),
          ),
        AppRoutes.settings => (
            'Shop POS / Settings',
            SettingsScreen(controller: ctrl),
          ),
        _ => (
            'Shop POS / Dashboard',
            DashboardScreen(
              controller: ctrl,
              onNavigate: _navigate,
            ),
          ),
      };

      body = PortalShell(
        controller: ctrl,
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
    }

    return MaterialApp(
      title: 'Shop POS',
      debugShowCheckedModeBanner: false,
      theme: ShopPosTheme.light(),
      darkTheme: ShopPosTheme.dark(),
      themeMode: ctrl.themeMode,
      home: body,
    );
  }
}
