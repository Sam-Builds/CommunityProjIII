import '../models/enums.dart';
import '../platform/platform_capabilities.dart';

/// Canonical route names matching the Figma flow pages.
abstract final class AppRoutes {
  static const login = 'login';
  static const dashboard = 'dashboard';
  static const products = 'products';
  static const inventory = 'inventory';
  static const sales = 'sales';
  static const reports = 'reports';
  static const users = 'users';
  static const categories = 'categories';
  static const settings = 'settings';
  static const auditLog = 'audit-log';
  static const kioskSale = 'kiosk-sale';
  static const payment = 'payment';
  static const receipt = 'receipt';
  static const shift = 'shift';
  static const heldSales = 'held-sales';

  // Mobile routes
  static const home = 'home';
  static const scan = 'scan';
  static const search = 'search';
  static const productDetail = 'product-detail';
  static const stockIn = 'stock-in';
  static const lowStock = 'low-stock';
  static const priceCheck = 'price-check';
  static const offline = 'offline';

  static const all = <String>[
    login,
    dashboard,
    products,
    inventory,
    sales,
    reports,
    users,
    categories,
    settings,
    auditLog,
    kioskSale,
    payment,
    receipt,
    shift,
    heldSales,
  ];
}

/// Decides which routes each [UserRole] can open across platforms.
abstract final class RoleGate {
  static List<String> allowedRoutes(
    UserRole? role, {
    PlatformCapabilities? capabilities,
  }) {
    if (role == null) {
      return const [AppRoutes.login];
    }

    final isMobile = capabilities?.isMobile ?? false;

    switch (role) {
      case UserRole.admin:
        if (isMobile) {
          return const [
            AppRoutes.home,
            AppRoutes.scan,
            AppRoutes.search,
            AppRoutes.productDetail,
            AppRoutes.stockIn,
            AppRoutes.lowStock,
            AppRoutes.settings,
            AppRoutes.offline,
          ];
        }
        return AppRoutes.all;

      case UserRole.cashier:
        if (isMobile) {
          return const [
            AppRoutes.priceCheck,
            AppRoutes.scan,
            AppRoutes.search,
            AppRoutes.productDetail,
            AppRoutes.settings,
            AppRoutes.offline,
          ];
        }
        return const [
          AppRoutes.login,
          AppRoutes.dashboard,
          AppRoutes.sales,
          AppRoutes.products,
          AppRoutes.kioskSale,
          AppRoutes.payment,
          AppRoutes.receipt,
          AppRoutes.shift,
          AppRoutes.heldSales,
        ];

      case UserRole.stockKeeper:
        if (isMobile) {
          return const [
            AppRoutes.home,
            AppRoutes.scan,
            AppRoutes.search,
            AppRoutes.productDetail,
            AppRoutes.stockIn,
            AppRoutes.lowStock,
            AppRoutes.settings,
            AppRoutes.offline,
          ];
        }
        return const [
          AppRoutes.login,
          AppRoutes.inventory,
          AppRoutes.products,
          AppRoutes.categories,
          AppRoutes.reports,
        ];
    }
  }

  static bool canAccess(
    UserRole? role,
    String route, {
    PlatformCapabilities? capabilities,
  }) {
    return allowedRoutes(role, capabilities: capabilities).contains(route);
  }

  static String defaultRoute(
    UserRole? role, {
    PlatformCapabilities? capabilities,
  }) {
    if (role == null) return AppRoutes.login;

    final isKiosk = capabilities?.isKiosk ?? false;
    final isMobile = capabilities?.isMobile ?? false;

    switch (role) {
      case UserRole.admin:
        if (isMobile) return AppRoutes.home;
        return isKiosk ? AppRoutes.kioskSale : AppRoutes.dashboard;
      case UserRole.cashier:
        if (isKiosk) return AppRoutes.kioskSale;
        if (isMobile) return AppRoutes.priceCheck;
        return AppRoutes.dashboard;
      case UserRole.stockKeeper:
        if (isMobile) return AppRoutes.home;
        return AppRoutes.inventory;
    }
  }
}
