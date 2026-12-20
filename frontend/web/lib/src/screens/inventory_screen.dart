import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({
    super.key,
    required this.controller,
  });

  final WebPortalController controller;

  Future<void> _openAdjustDialog(
    BuildContext context,
    Product product,
    StockMovementType initialType,
  ) async {
    StockMovementType type = initialType;
    final qtyCtrl = TextEditingController(text: '10');
    final noteCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Adjust stock · ${product.name}'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<StockMovementType>(
                  initialValue: type,
                  decoration: const InputDecoration(labelText: 'Movement type'),
                  items: [
                    for (final t in StockMovementType.values)
                      DropdownMenuItem(value: t, child: Text(t.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlgState(() => type = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: type == StockMovementType.adjust
                        ? 'New stock count'
                        : 'Quantity',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Reason / note',
                    hintText: 'Supplier delivery or stock count',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                await controller.adjustStock(
                  CreateStockMovementRequest(
                    productId: product.id,
                    type: type,
                    quantity: qty,
                    reason: type == StockMovementType.inMovement
                        ? StockMovementReason.stockIn
                        : StockMovementReason.adjustment,
                    note: noteCtrl.text.trim().isEmpty
                        ? null
                        : noteCtrl.text.trim(),
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final valuation = controller.stockValuation;
    final products = controller.products;
    final outCount =
        products.where((p) => p.status == StockStatus.outOfStock).length;
    final lowCount =
        products.where((p) => p.status == StockStatus.lowStock).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            controller.role == UserRole.stockKeeper ? 'Stock' : 'Inventory',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 2),
          Text(
            'Stock on hand, thresholds and movements',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              if (valuation?.totalCostValuePaise != null) ...[
                Expanded(
                  child: KpiCard(
                    title: 'Stock value',
                    value: MoneyFormatter.formatPaise(
                      valuation!.totalCostValuePaise!,
                    ),
                    subtitle: 'Across ${products.length} products',
                    subtitleColor: extra.success,
                  ),
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: KpiCard(
                  title: 'Out of stock',
                  value: '$outCount',
                  subtitle: 'Needs reorder',
                  subtitleColor: scheme.error,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Low stock',
                  value: '$lowCount',
                  subtitle: 'At or below threshold',
                  subtitleColor: extra.warning,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Total units',
                  value: '${valuation?.totalUnits ?? 0}',
                  subtitle: 'Across all items',
                  subtitleColor: extra.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stock levels', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  for (final p in products) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              p.name,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${p.stockQuantity}',
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              'Min ${p.lowStockThreshold}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          StatusChip(status: p.status),
                          const SizedBox(width: 16),
                          FilledButton.tonalIcon(
                            onPressed: () => _openAdjustDialog(
                              context,
                              p,
                              StockMovementType.inMovement,
                            ),
                            icon: const Icon(Symbols.add, size: 18),
                            label: const Text('Stock in'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => _openAdjustDialog(
                              context,
                              p,
                              StockMovementType.adjust,
                            ),
                            child: const Text('Adjust'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
