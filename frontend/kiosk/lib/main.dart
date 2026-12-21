import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared/shared.dart';
import 'src/screens/held_sales_screen.dart';
import 'src/screens/kiosk_login_screen.dart';
import 'src/screens/payment_screen.dart';
import 'src/screens/pin_lock_screen.dart';
import 'src/screens/receipt_screen.dart';
import 'src/screens/sale_screen.dart';
import 'src/screens/settings_screen.dart';
import 'src/screens/shift_screen.dart';
import 'src/state/kiosk_controller.dart';

void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  final hasKioskFlag = args.contains('--kiosk');
  final capabilities = PlatformCapabilities.detect(
    kioskMode: hasKioskFlag ? true : null,
  );

  if (capabilities.isKiosk) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.comproj.samstack.site',
  );

  late final KioskController controller;
  final localeController = LocaleController();
  unawaited(localeController.load());
  final apiClient = ApiClient(
    baseUrl: baseUrl,
    onUnauthorized: () => controller.signOut(),
  );
  controller = KioskController(
    apiClient: apiClient,
    capabilities: capabilities,
  );

  runApp(
    ShopPosKioskApp(
      controller: controller,
      localeController: localeController,
    ),
  );
}

class ShopPosKioskApp extends StatefulWidget {
  const ShopPosKioskApp({
    super.key,
    required this.controller,
    this.localeController,
  });

  final KioskController controller;
  final LocaleController? localeController;

  @override
  State<ShopPosKioskApp> createState() => _ShopPosKioskAppState();
}

class _ShopPosKioskAppState extends State<ShopPosKioskApp> {
  String _currentRoute = AppRoutes.kioskSale;
  Sale? _completedSale;
  Timer? _idleTimer;
  late final LocaleController _localeController =
      widget.localeController ?? LocaleController();
  late final bool _ownsLocaleController = widget.localeController == null;

  @override
  void initState() {
    super.initState();
    if (_ownsLocaleController) {
      unawaited(_localeController.load());
    }
    widget.controller.addListener(_onControllerChanged);
    _resetIdleTimer();
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    widget.controller.removeListener(_onControllerChanged);
    if (_ownsLocaleController) {
      _localeController.dispose();
    }
    super.dispose();
  }

  void _onControllerChanged() {
    _resetIdleTimer();
    if (mounted) {
      setState(() {});
    }
  }

  void _resetIdleTimer() {
    _idleTimer?.cancel();
    final ctrl = widget.controller;
    if (ctrl.session == null || ctrl.isPinLocked) return;
    _idleTimer = Timer(
      Duration(minutes: ctrl.idleTimeoutMinutes),
      ctrl.lockScreen,
    );
  }

  void _navigate(String route) {
    final role = widget.controller.session?.role;
    if (!RoleGate.canAccess(role, route, capabilities: widget.controller.capabilities)) {
      return;
    }
    setState(() => _currentRoute = route);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;

    Widget home;
    if (ctrl.session == null) {
      home = KioskLoginScreen(
        controller: ctrl,
        localeController: _localeController,
      );
    } else if (ctrl.isPinLocked) {
      home = PinLockScreen(
        controller: ctrl,
        localeController: _localeController,
      );
    } else {
      switch (_currentRoute) {
        case AppRoutes.shift:
          home = ShiftScreen(
            controller: ctrl,
            localeController: _localeController,
            onBackToSale: () => _navigate(AppRoutes.kioskSale),
          );
          break;
        case AppRoutes.heldSales:
          home = HeldSalesScreen(
            controller: ctrl,
            localeController: _localeController,
            onBackToSale: () => _navigate(AppRoutes.kioskSale),
          );
          break;
        case AppRoutes.payment:
          home = PaymentScreen(
            controller: ctrl,
            localeController: _localeController,
            onBackToSale: () => _navigate(AppRoutes.kioskSale),
            onSaleCompleted: (sale) {
              _completedSale = sale;
              _navigate(AppRoutes.receipt);
            },
          );
          break;
        case AppRoutes.receipt:
          final sale = _completedSale ?? ctrl.lastReceipt;
          if (sale == null) {
            home = SaleScreen(
              controller: ctrl,
              localeController: _localeController,
              onCheckout: () => _navigate(AppRoutes.payment),
              onOpenHeldSales: () => _navigate(AppRoutes.heldSales),
              onOpenShift: () => _navigate(AppRoutes.shift),
              onOpenSettings: () => _navigate(AppRoutes.settings),
            );
          } else {
            home = ReceiptScreen(
              sale: sale,
              localeController: _localeController,
              onNewSale: () {
                _completedSale = null;
                _navigate(AppRoutes.kioskSale);
              },
            );
          }
          break;
        case AppRoutes.settings:
          home = KioskSettingsScreen(
            controller: ctrl,
            localeController: _localeController,
            onBack: () => _navigate(AppRoutes.kioskSale),
          );
          break;
        case AppRoutes.kioskSale:
        default:
          home = SaleScreen(
            controller: ctrl,
            localeController: _localeController,
            onCheckout: () => _navigate(AppRoutes.payment),
            onOpenHeldSales: () => _navigate(AppRoutes.heldSales),
            onOpenShift: () => _navigate(AppRoutes.shift),
            onOpenSettings: () => _navigate(AppRoutes.settings),
          );
          break;
      }
    }

    return Listener(
      onPointerDown: (_) => _resetIdleTimer(),
      child: AnimatedBuilder(
        animation: _localeController,
        builder: (context, _) {
          return MaterialApp(
            title: 'Shop POS',
            debugShowCheckedModeBanner: !ctrl.capabilities.isKiosk,
            locale: _localeController.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ShopPosTheme.light(),
            darkTheme: ShopPosTheme.dark(),
            home: home,
          );
        },
      ),
    );
  }
}
