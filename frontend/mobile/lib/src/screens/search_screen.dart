import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';
import '../widgets/offline_banner.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.controller,
    required this.onBack,
    required this.onOpenProduct,
    this.initialQuery = '',
  });

  final MobileController controller;
  final VoidCallback onBack;
  final ValueChanged<Product> onOpenProduct;
  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _queryCtrl =
      TextEditingController(text: widget.initialQuery);
  StockStatus? _statusFilter;

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final q = _queryCtrl.text.trim().toLowerCase();

    final filtered = widget.controller.products.where((p) {
      if (_statusFilter != null && p.status != _statusFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          (p.barcode?.toLowerCase().contains(q) ?? false);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          tooltip: l10n.commonBack,
          icon: const Icon(Symbols.arrow_back, size: 24),
        ),
        title: Text(l10n.commonSearch),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          OfflineBanner(controller: widget.controller),
          TextField(
            controller: _queryCtrl,
            decoration: InputDecoration(
              hintText: l10n.webSearchProductsHint,
              prefixIcon: const Icon(Symbols.search, size: 22),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                CategoryChip(
                  label: l10n.commonAll,
                  selected: _statusFilter == null,
                  onSelected: () => setState(() => _statusFilter = null),
                ),
                const SizedBox(width: 8),
                CategoryChip(
                  label: l10n.statusInStock,
                  selected: _statusFilter == StockStatus.inStock,
                  onSelected: () =>
                      setState(() => _statusFilter = StockStatus.inStock),
                ),
                const SizedBox(width: 8),
                CategoryChip(
                  label: l10n.mobileFilterLow,
                  selected: _statusFilter == StockStatus.lowStock,
                  onSelected: () =>
                      setState(() => _statusFilter = StockStatus.lowStock),
                ),
                const SizedBox(width: 8),
                CategoryChip(
                  label: l10n.mobileFilterOut,
                  selected: _statusFilter == StockStatus.outOfStock,
                  onSelected: () =>
                      setState(() => _statusFilter = StockStatus.outOfStock),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            EmptyState(title: l10n.webNoMatchingProducts)
          else
            for (final p in filtered) ...[
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => widget.onOpenProduct(p),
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
                                p.sellPricePaise != null
                                    ? '${MoneyFormatter.formatPaise(p.sellPricePaise!)} · ${l10n.commonInStockCount(p.stockQuantity)}'
                                    : l10n.commonInStockCount(p.stockQuantity),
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
