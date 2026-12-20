import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';

class KioskTopBar extends StatelessWidget {
  const KioskTopBar({
    super.key,
    required this.controller,
    this.breadcrumb,
    this.onBack,
    this.onOpenHeldSales,
    this.onOpenShift,
    this.onOpenSettings,
  });

  final KioskController controller;
  final String? breadcrumb;
  final VoidCallback? onBack;
  final VoidCallback? onOpenHeldSales;
  final VoidCallback? onOpenShift;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;

    final connected = controller.isConnected;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(bottom: BorderSide(color: scheme.outline)),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            IconButton(
              onPressed: onBack,
              tooltip: 'Back',
              icon: const Icon(Symbols.arrow_back, size: 24),
            ),
            const SizedBox(width: 4),
          ],
          Text('Shop POS', style: theme.textTheme.titleLarge),
          if (breadcrumb != null) ...[
            const SizedBox(width: 8),
            Text(
              '/ $breadcrumb',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: connected ? extra.successContainer : scheme.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              connected ? 'Connected' : 'Offline',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: connected ? extra.success : scheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            controller.counterLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (onOpenHeldSales != null) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: onOpenHeldSales,
              icon: const Icon(Symbols.pause_circle, size: 20),
              label: Text(
                controller.heldSales.isEmpty
                    ? 'Held'
                    : 'Held (${controller.heldSales.length})',
              ),
            ),
          ],
          if (onOpenShift != null) ...[
            const SizedBox(width: 4),
            TextButton.icon(
              onPressed: onOpenShift,
              icon: const Icon(Symbols.point_of_sale, size: 20),
              label: Text(controller.shift.isOpen ? 'Shift open' : 'Open shift'),
            ),
          ],
          if (controller.isAdmin && onOpenSettings != null) ...[
            const SizedBox(width: 4),
            IconButton(
              onPressed: onOpenSettings,
              tooltip: 'Settings',
              icon: const Icon(Symbols.settings, size: 24),
            ),
          ],
          const SizedBox(width: 4),
          IconButton(
            onPressed: controller.lockScreen,
            tooltip: 'Lock screen',
            icon: const Icon(Symbols.lock, size: 24),
          ),
          IconButton(
            onPressed: controller.signOut,
            tooltip: 'Sign out',
            icon: const Icon(Symbols.logout, size: 24),
          ),
        ],
      ),
    );
  }
}
