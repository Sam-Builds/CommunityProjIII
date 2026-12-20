import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({
    super.key,
    required this.controller,
    this.initialSearch = '',
  });

  final WebPortalController controller;
  final String initialSearch;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final TextEditingController _searchController =
      TextEditingController(text: widget.initialSearch);
  int? _selectedCategoryId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openProductDrawer({Product? existing}) async {
    final isAdmin = widget.controller.role == UserRole.admin;
    final isStockKeeper = widget.controller.role == UserRole.stockKeeper;
    if (!isAdmin && (!isStockKeeper || existing == null)) return;

    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final barcodeCtrl = TextEditingController(text: existing?.barcode ?? '');
    final costCtrl = TextEditingController(
      text: existing?.costPricePaise != null
          ? '${existing!.costPricePaise! ~/ 100}'
          : '0',
    );
    final sellCtrl = TextEditingController(
      text: existing?.sellPricePaise != null
          ? '${existing!.sellPricePaise! ~/ 100}'
          : '0',
    );
    final taxCtrl = TextEditingController(
      text: existing != null
          ? '${existing.taxRatePercent.toInt()}'
          : '${widget.controller.settings.taxRatePercent.toInt()}',
    );
    final stockCtrl = TextEditingController(
      text: '${existing?.stockQuantity ?? 0}',
    );
    final thresholdCtrl = TextEditingController(
      text:
          '${existing?.lowStockThreshold ?? widget.controller.settings.defaultLowStockThreshold}',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    int categoryId = existing?.categoryId ??
        (widget.controller.categories.isNotEmpty
            ? widget.controller.categories.first.id
            : 1);

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Product drawer',
      pageBuilder: (dialogContext, _, _) {
        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            color: Theme.of(dialogContext).colorScheme.surfaceContainer,
            child: SizedBox(
              width: 440,
              height: double.infinity,
              child: StatefulBuilder(
                builder: (ctx, setDrawerState) {
                  final theme = Theme.of(ctx);
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          existing == null
                              ? 'Add product'
                              : isStockKeeper
                                  ? 'Edit threshold'
                                  : 'Edit product',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: ListView(
                            children: [
                              TextField(
                                controller: nameCtrl,
                                enabled: isAdmin,
                                decoration: const InputDecoration(
                                  labelText: 'Product name',
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: barcodeCtrl,
                                      enabled: isAdmin,
                                      decoration: const InputDecoration(
                                        labelText: 'Barcode',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: skuCtrl,
                                      enabled: isAdmin,
                                      decoration: const InputDecoration(
                                        labelText: 'SKU',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<int>(
                                initialValue: categoryId,
                                decoration: const InputDecoration(
                                  labelText: 'Category',
                                ),
                                items: [
                                  for (final c
                                      in widget.controller.categories)
                                    DropdownMenuItem(
                                      value: c.id,
                                      child: Text(c.name),
                                    ),
                                ],
                                onChanged: isAdmin
                                    ? (v) {
                                        if (v != null) {
                                          setDrawerState(() => categoryId = v);
                                        }
                                      }
                                    : null,
                              ),
                              if (isAdmin) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: costCtrl,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          labelText: 'Cost price (₹)',
                                          prefixText: '₹',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: sellCtrl,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          labelText: 'Sell price (₹)',
                                          prefixText: '₹',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: taxCtrl,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          labelText: 'Tax rate (%)',
                                          suffixText: '%',
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: TextField(
                                        controller: stockCtrl,
                                        enabled: existing == null,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(
                                          labelText: 'Opening stock',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 12),
                              TextField(
                                controller: thresholdCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Low-stock threshold',
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: descCtrl,
                                enabled: isAdmin,
                                maxLines: 2,
                                decoration: const InputDecoration(
                                  labelText: 'Description (optional)',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: () async {
                                  final costPaise =
                                      (int.tryParse(costCtrl.text.trim()) ??
                                              0) *
                                          100;
                                  final sellPaise =
                                      (int.tryParse(sellCtrl.text.trim()) ??
                                              0) *
                                          100;
                                  final tax =
                                      double.tryParse(taxCtrl.text.trim()) ??
                                          0;
                                  final opening =
                                      int.tryParse(stockCtrl.text.trim()) ?? 0;
                                  final threshold =
                                      int.tryParse(thresholdCtrl.text.trim()) ??
                                          10;

                                  if (existing == null) {
                                    await widget.controller.createProduct(
                                      CreateProductRequest(
                                        name: nameCtrl.text.trim(),
                                        sku: skuCtrl.text.trim(),
                                        barcode:
                                            barcodeCtrl.text.trim().isEmpty
                                                ? null
                                                : barcodeCtrl.text.trim(),
                                        categoryId: categoryId,
                                        costPricePaise: costPaise,
                                        sellPricePaise: sellPaise,
                                        taxRatePercent: tax,
                                        openingStock: opening,
                                        lowStockThreshold: threshold,
                                        description: descCtrl.text.trim(),
                                      ),
                                    );
                                  } else if (isAdmin) {
                                    await widget.controller.updateProduct(
                                      existing.id,
                                      UpdateProductRequest(
                                        name: nameCtrl.text.trim(),
                                        sku: skuCtrl.text.trim(),
                                        barcode:
                                            barcodeCtrl.text.trim().isEmpty
                                                ? null
                                                : barcodeCtrl.text.trim(),
                                        categoryId: categoryId,
                                        costPricePaise: costPaise,
                                        sellPricePaise: sellPaise,
                                        taxRatePercent: tax,
                                        lowStockThreshold: threshold,
                                        description: descCtrl.text.trim(),
                                        isActive: existing.isActive,
                                      ),
                                    );
                                  }
                                  if (ctx.mounted) Navigator.of(ctx).pop();
                                },
                                child: const Text('Save product'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ctrl = widget.controller;
    final isAdmin = ctrl.role == UserRole.admin;
    final isStockKeeper = ctrl.role == UserRole.stockKeeper;
    final hidePrices = isStockKeeper;

    final q = _searchController.text.trim().toLowerCase();
    final filtered = ctrl.products.where((p) {
      if (_selectedCategoryId != null && p.categoryId != _selectedCategoryId) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          (p.barcode?.toLowerCase().contains(q) ?? false);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Products', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    '${ctrl.products.length} active products',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              if (isAdmin)
                FilledButton.icon(
                  onPressed: () => _openProductDrawer(),
                  icon: const Icon(Symbols.add, size: 18),
                  label: const Text('Add product'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              SizedBox(
                width: 340,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search by name, SKU or barcode',
                    prefixIcon: Icon(Symbols.search, size: 20),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CategoryFilterRow(
                  categories: ctrl.categories,
                  selectedCategoryId: _selectedCategoryId,
                  onSelected: (id) => setState(() => _selectedCategoryId = id),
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
                  Text('All products', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    const EmptyState(title: 'No matching products')
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          const DataColumn(label: Text('Product')),
                          const DataColumn(label: Text('SKU')),
                          const DataColumn(label: Text('Category')),
                          if (!hidePrices) ...[
                            const DataColumn(label: Text('Cost')),
                            const DataColumn(label: Text('Price')),
                          ],
                          const DataColumn(label: Text('Stock')),
                          const DataColumn(label: Text('Status')),
                          if (isAdmin) const DataColumn(label: Text('Actions')),
                        ],
                        rows: [
                          for (final p in filtered)
                            DataRow(
                              cells: [
                                DataCell(Text(p.name)),
                                DataCell(Text(p.sku)),
                                DataCell(Text(p.categoryName)),
                                if (!hidePrices) ...[
                                  DataCell(
                                    Text(
                                      p.costPricePaise != null
                                          ? MoneyFormatter.formatPaise(
                                              p.costPricePaise!,
                                              includeZeroPaise: true,
                                            )
                                          : '—',
                                    ),
                                  ),
                                  DataCell(
                                    Text(
                                      p.sellPricePaise != null
                                          ? MoneyFormatter.formatPaise(
                                              p.sellPricePaise!,
                                              includeZeroPaise: true,
                                            )
                                          : '—',
                                    ),
                                  ),
                                ],
                                DataCell(Text('${p.stockQuantity}')),
                                DataCell(StatusChip(status: p.status)),
                                if (isAdmin)
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Edit',
                                          icon: const Icon(
                                            Symbols.edit,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _openProductDrawer(existing: p),
                                        ),
                                        IconButton(
                                          tooltip: 'Deactivate',
                                          icon: const Icon(
                                            Symbols.delete,
                                            size: 20,
                                          ),
                                          onPressed: () async {
                                            final ok = await ConfirmDialog.show(
                                              context,
                                              title: 'Deactivate product?',
                                              message:
                                                  'Deactivate ${p.name}?',
                                              confirmLabel: 'Deactivate',
                                              isDestructive: true,
                                            );
                                            if (ok) {
                                              await ctrl.deactivateProduct(p.id);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
