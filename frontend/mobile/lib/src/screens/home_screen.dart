import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';
import '../widgets/offline_banner.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onScan,
    required this.onSearch,
    required this.onOpenLowStock,
    required this.onOpenProduct,
  });

  final MobileController controller;
  final VoidCallback onScan;
  final VoidCallback onSearch;
  final VoidCallback onOpenLowStock;
  final ValueChanged<Product> onOpenProduct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final isCashier = controller.role == UserRole.cashier;

    final lowCount = controller.products
        .where((p) => p.status == StockStatus.lowStock)
        .length;
    final outCount = controller.products
        .where((p) => p.status == StockStatus.outOfStock)
        .length;
    final displayItems = controller.recentScans.isNotEmpty
        ? controller.recentScans
        : controller.products.take(4).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop POS'),
        actions: [
          if (!isCashier)
            IconButton(
              onPressed: onOpenLowStock,
              tooltip: 'Low stock alerts',
              icon: const Icon(Symbols.notifications, size: 24),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.syncData,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            OfflineBanner(controller: controller),
            Text(
              isCashier ? 'Price check' : 'Counter stock',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onScan,
                child: const Text('Scan barcode'),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onSearch,
              child: IgnorePointer(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search products',
                    fillColor: scheme.surfaceContainer,
                  ),
                ),
              ),
            ),
            if (!isCashier) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onOpenLowStock,
                      child: KpiCard(
                        title: 'Low stock',
                        value: '$lowCount',
                        subtitleColor: extra.warning,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onOpenLowStock,
                      child: KpiCard(
                        title: 'Out of stock',
                        value: '$outCount',
                        subtitleColor: scheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Text(
              isCashier ? 'Scanned today' : 'Recently scanned',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            if (displayItems.isEmpty)
              const EmptyState(
                title: 'No products cached yet',
                subtitle: 'Scan a barcode or pull to refresh.',
              )
            else
              for (final p in displayItems) ...[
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
                                Text(
                                  p.name,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  p.sellPricePaise != null && isCashier
                                      ? '${MoneyFormatter.formatPaise(p.sellPricePaise!)} · ${p.stockQuantity} in stock'
                                      : p.stockQuantity == 0
                                          ? 'Out of stock'
                                          : '${p.stockQuantity} in stock',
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
      ),
    );
  }
}
