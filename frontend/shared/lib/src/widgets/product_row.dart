import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/product.dart';
import '../utils/money_formatter.dart';
import 'status_chip.dart';

class ProductRow extends StatelessWidget {
  const ProductRow({
    super.key,
    required this.product,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'SKU ${product.sku} · ${product.categoryName}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (product.sellPricePaise != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  MoneyFormatter.formatPaise(product.sellPricePaise!),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                '${product.stockQuantity}',
                style: theme.textTheme.bodyLarge,
              ),
            ),
            StatusChip(status: product.status),
            if (onEdit != null || onDelete != null) ...[
              const SizedBox(width: 8),
              if (onEdit != null)
                IconButton(
                  onPressed: onEdit,
                  tooltip:
                      AppLocalizations.of(context)?.tooltipEditProduct ??
                      'Edit product',
                  icon: const Icon(Symbols.edit, size: 24),
                ),
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  tooltip:
                      AppLocalizations.of(context)?.tooltipDeactivateProduct ??
                      'Deactivate product',
                  icon: const Icon(Symbols.delete, size: 24),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
