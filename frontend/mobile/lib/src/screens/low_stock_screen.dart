import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';
import '../widgets/offline_banner.dart';

class LowStockScreen extends StatelessWidget {
  const LowStockScreen({
    super.key,
    required this.controller,
    required this.onBack,
    required this.onOpenProduct,
  });

  final MobileController controller;
  final VoidCallback onBack;
  final ValueChanged<Product> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final items = controller.lowStockProducts.isNotEmpty
        ? controller.lowStockProducts
        : controller.products
            .where((p) => p.status != StockStatus.inStock)
            .toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: onBack,
          tooltip: l10n.commonBack,
          icon: const Icon(Symbols.arrow_back, size: 24),
        ),
        title: Text(l10n.statusLowStock),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          OfflineBanner(controller: controller),
          Text(
            l10n.mobileLowStockCountSummary(items.length),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            EmptyState(title: l10n.webAllStocked)
          else
            for (final p in items) ...[
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onOpenProduct(p),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.name, style: theme.textTheme.titleMedium),
                              const SizedBox(height: 2),
                              Text(
                                l10n.mobileLowStockThresholdCount(
                                  p.stockQuantity,
                                  p.lowStockThreshold,
                                ),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusChip(status: p.status),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
