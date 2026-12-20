import 'package:flutter/material.dart';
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}
