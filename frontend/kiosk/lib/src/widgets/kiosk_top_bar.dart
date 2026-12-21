import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';

class KioskTopBar extends StatelessWidget {
  const KioskTopBar({
    super.key,
    required this.controller,
    this.localeController,
    this.breadcrumb,
    this.onBack,
    this.onOpenHeldSales,
    this.onOpenShift,
    this.onOpenSettings,
  });

  final KioskController controller;
  final LocaleController? localeController;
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
    final l10n = context.l10n;

    final connected = controller.isConnected;

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        border: Border(bottom: BorderSide(color: scheme.outline)),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            IconButton(
              onPressed: onBack,
              tooltip: l10n.commonBack,
              icon: const Icon(Symbols.arrow_back, size: 24),
            ),
            const SizedBox(width: 4),
          ],
          Text(l10n.appTitle, style: theme.textTheme.titleLarge),
          if (breadcrumb != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '/ $breadcrumb',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: connected
                            ? extra.successContainer
                            : scheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        connected ? l10n.commonConnected : l10n.commonOffline,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: connected ? extra.success : scheme.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      controller.counterLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (onOpenHeldSales != null) ...[
                      const SizedBox(width: 4),
                      TextButton.icon(
                        onPressed: onOpenHeldSales,
                        icon: const Icon(Symbols.pause_circle, size: 20),
                        label: Text(
                          controller.heldSales.isEmpty
                              ? l10n.kioskHeldButton
                              : l10n.kioskHeldButtonCount(
                                  controller.heldSales.length,
                                ),
                        ),
                      ),
                    ],
                    if (onOpenShift != null) ...[
                      const SizedBox(width: 4),
                      TextButton.icon(
                        onPressed: onOpenShift,
                        icon: const Icon(Symbols.point_of_sale, size: 20),
                        label: Text(
                          controller.shift.isOpen
                              ? l10n.kioskShiftOpenBadge
                              : l10n.kioskOpenShift,
                        ),
                      ),
                    ],
                    if (localeController != null) ...[
                      const SizedBox(width: 6),
                      LanguageSwitchButton(
                        controller: localeController!,
                        compact: true,
                      ),
                    ],
                    if (controller.isAdmin && onOpenSettings != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: onOpenSettings,
                        tooltip: l10n.commonSettings,
                        icon: const Icon(Symbols.settings, size: 24),
                      ),
                    ],
                    const SizedBox(width: 4),
                    IconButton(
                      onPressed: controller.lockScreen,
                      tooltip: l10n.tooltipLockScreen,
                      icon: const Icon(Symbols.lock, size: 24),
                    ),
                    IconButton(
                      onPressed: controller.signOut,
                      tooltip: l10n.commonSignOut,
                      icon: const Icon(Symbols.logout, size: 24),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
