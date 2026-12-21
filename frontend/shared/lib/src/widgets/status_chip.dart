import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../l10n/l10n_extensions.dart';
import '../models/enums.dart';
import '../theme/shop_pos_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
  });

  final StockStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final extra = context.shopColors;

    final (Color bg, Color fg) = switch (status) {
      StockStatus.inStock => (extra.successContainer, extra.success),
      StockStatus.lowStock => (extra.warningContainer, extra.warning),
      StockStatus.outOfStock => (scheme.errorContainer, scheme.error),
    };

    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        l10n != null ? status.localizedLabel(l10n) : status.label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}
