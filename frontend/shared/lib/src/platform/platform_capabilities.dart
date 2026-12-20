import 'package:flutter/foundation.dart';
import '../models/enums.dart';

/// Runtime platform capabilities used to adapt UI and features without separate code paths.
class PlatformCapabilities {
  const PlatformCapabilities.fromPlatform({
    required this.platform,
    required this.isWeb,
    this.kioskMode = false,
    this.role,
  });

  factory PlatformCapabilities.detect({
    bool? kioskMode,
    UserRole? role,
  }) {
    const envKiosk = bool.fromEnvironment('KIOSK_MODE', defaultValue: false);
    return PlatformCapabilities.fromPlatform(
      platform: defaultTargetPlatform,
      isWeb: kIsWeb,
      kioskMode: kioskMode ?? envKiosk,
      role: role,
    );
  }

  final TargetPlatform platform;
  final bool isWeb;
  final bool kioskMode;
  final UserRole? role;

  bool get isDesktop =>
      !isWeb &&
      (platform == TargetPlatform.windows ||
          platform == TargetPlatform.linux ||
          platform == TargetPlatform.macOS);

  bool get isKiosk =>
      !isWeb &&
      kioskMode &&
      (platform == TargetPlatform.windows || platform == TargetPlatform.linux);

  bool get isMobile =>
      !isWeb &&
      (platform == TargetPlatform.android || platform == TargetPlatform.iOS);

  bool get hasUsbScanner => isKiosk || isDesktop;

  bool get hasCameraScanner => isMobile || isWeb;

  /// Only kiosk and web can complete sales; mobile never sells.
  bool get canSell => isKiosk || isWeb;

  /// Product editing is available on web for admins only.
  bool get canEditProducts => isWeb && (role == null || role == UserRole.admin);

  bool canEditProductsFor(UserRole userRole) =>
      isWeb && userRole == UserRole.admin;
}
