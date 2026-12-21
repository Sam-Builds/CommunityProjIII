import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.controller,
  });

  final MobileController controller;

  @override
  Widget build(BuildContext context) {
    if (!controller.isOffline) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final l10n = context.l10n;
    final sync = controller.lastSyncAt?.toLocal();
    final timeText = sync != null
        ? '${sync.hour.toString().padLeft(2, '0')}:${sync.minute.toString().padLeft(2, '0')}'
        : l10n.mobileOfflineEarlier;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: extra.warningContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Symbols.warning, color: extra.warning, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.mobileNoConnection,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: extra.warning,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.mobileOfflineSyncDetail(timeText),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: extra.warning,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.tonal(
          onPressed: controller.isLoading ? null : controller.syncData,
          style: FilledButton.styleFrom(
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
          ),
          child: Text(
            controller.isLoading ? l10n.commonRetrying : l10n.commonRetry,
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
