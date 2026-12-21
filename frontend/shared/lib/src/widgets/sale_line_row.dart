import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/sale.dart';
import '../utils/money_formatter.dart';

class SaleLineRow extends StatelessWidget {
  const SaleLineRow({
    super.key,
    required this.line,
    this.onIncrement,
    this.onDecrement,
    this.onRemove,
  });

  final SaleItem line;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.productName, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  '${line.quantity} × ${MoneyFormatter.formatPaise(line.unitPricePaise)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (onDecrement != null || onIncrement != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onDecrement != null)
                  IconButton(
                    onPressed: onDecrement,
                    tooltip:
                        AppLocalizations.of(context)?.tooltipDecreaseQty ??
                        'Decrease quantity',
                    icon: const Icon(Symbols.remove, size: 24),
                  ),
                Text('${line.quantity}', style: theme.textTheme.titleMedium),
                if (onIncrement != null)
                  IconButton(
                    onPressed: onIncrement,
                    tooltip:
                        AppLocalizations.of(context)?.tooltipIncreaseQty ??
                        'Increase quantity',
                    icon: const Icon(Symbols.add, size: 24),
                  ),
              ],
            ),
          const SizedBox(width: 12),
          Text(
            MoneyFormatter.formatPaise(line.lineTotalPaise),
            style: theme.textTheme.titleMedium,
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 4),
            IconButton(
              onPressed: onRemove,
              tooltip:
                  AppLocalizations.of(context)?.tooltipRemoveItem ??
                  'Remove item',
              icon: const Icon(Symbols.delete, size: 24),
            ),
          ],
        ],
      ),
    );
  }
}
