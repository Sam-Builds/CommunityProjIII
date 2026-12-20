import 'package:flutter/foundation.dart';
import 'package:shared/shared.dart';

/// Enforces mobile role-based route access using [RoleGate] from the shared package.
abstract final class MobileRouter {
  static const PlatformCapabilities mobileCapabilities =
      PlatformCapabilities.fromPlatform(
    platform: TargetPlatform.android,
    isWeb: false,
  );

  static List<String> allowedRoutes(UserRole? role) {
    if (role == null) return const [AppRoutes.login];
    return RoleGate.allowedRoutes(role, capabilities: mobileCapabilities);
  }

  static String homeRoute(UserRole? role) {
    return RoleGate.defaultRoute(role, capabilities: mobileCapabilities);
  }

  /// Resolves [requestedRoute] for [role], redirecting blocked routes to the role's home.
  static String resolveRoute(UserRole? role, String requestedRoute) {
    if (role == null) return AppRoutes.login;
    final allowed = allowedRoutes(role);
    if (allowed.contains(requestedRoute)) {
      return requestedRoute;
    }
    return homeRoute(role);
  }
}
