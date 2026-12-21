import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.controller,
    required this.product,
    required this.onBack,
    required this.onStockIn,
  });

  final MobileController controller;
  final Product product;
  final VoidCallback onBack;
  final ValueChanged<Product> onStockIn;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  List<StockMovement> _movements = const [];

  @override
  void initState() {
    super.initState();
    _loadMovements();
  }

  Future<void> _loadMovements() async {
    final list = await widget.controller.getProductMovements(widget.product.id);
    if (mounted) {
      setState(() => _movements = list);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final canStockIn = widget.controller.canAdjustStock;

    // Pick freshest product instance from controller if synced after stock-in.
    final product = widget.controller.products.firstWhere(
      (p) => p.id == widget.product.id,
      orElse: () => widget.product,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          tooltip: l10n.commonBack,
          icon: const Icon(Symbols.arrow_back, size: 24),
        ),
        title: Text(l10n.mobileProductTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Icon(
                Symbols.inventory_2,
                size: 40,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(product.name, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'SKU ${product.sku} · ${product.categoryName}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (product.sellPricePaise != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  MoneyFormatter.formatPaise(product.sellPricePaise!),
                  style: theme.textTheme.titleLarge,
                ),
                if (product.costPricePaise != null) ...[
                  const SizedBox(width: 12),
                  Text(
                    l10n.mobileCostLabel(
                      MoneyFormatter.formatPaise(product.costPricePaise!),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.mobileOnHand,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.stockQuantity}',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.mobileThresholdLabel(product.lowStockThreshold),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  StatusChip(status: product.status),
                ],
              ),
            ),
          ),
          if (canStockIn) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => widget.onStockIn(product),
                child: Text(l10n.mobileStockInTitle),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.mobileRecentMovements,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            if (_movements.isEmpty)
              EmptyState(
                title: l10n.mobileNoRecentMovements,
                icon: Symbols.history,
              )
            else
              for (final m in _movements.take(5)) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${m.type.localizedLabel(l10n)} ${m.quantity}',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              m.note ?? m.reason.localizedLabel(l10n),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          l10n.mobileBalanceLabel(m.balanceAfter),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ],
      ),
    );
  }
}
