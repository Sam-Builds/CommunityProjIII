import 'package:shared/shared.dart';

/// Role-based route guard and redirect resolver for the Web Portal.
abstract final class WebRouter {
  static List<String> allowedRoutes(UserRole? role) {
    if (role == null) {
      return const [AppRoutes.login];
    }

    switch (role) {
      case UserRole.admin:
        return const [
          AppRoutes.dashboard,
          AppRoutes.products,
          AppRoutes.categories,
          AppRoutes.inventory,
          AppRoutes.sales,
          AppRoutes.reports,
          AppRoutes.users,
          AppRoutes.auditLog,
          AppRoutes.settings,
        ];
      case UserRole.cashier:
        return const [
          AppRoutes.dashboard,
          AppRoutes.products,
          AppRoutes.sales,
        ];
      case UserRole.stockKeeper:
        return const [
          AppRoutes.inventory,
          AppRoutes.products,
          AppRoutes.categories,
          AppRoutes.reports,
        ];
    }
  }

  static String homeRoute(UserRole? role) {
    if (role == null) return AppRoutes.login;
    switch (role) {
      case UserRole.admin:
      case UserRole.cashier:
        return AppRoutes.dashboard;
      case UserRole.stockKeeper:
        return AppRoutes.inventory;
    }
  }

  /// Resolves [requestedRoute] for [role], redirecting blocked routes to the role's home screen.
  static String resolveRoute(UserRole? role, String requestedRoute) {
    if (role == null) return AppRoutes.login;
    final allowed = allowedRoutes(role);
    if (allowed.contains(requestedRoute)) {
      return requestedRoute;
    }
    return homeRoute(role);
  }
}
