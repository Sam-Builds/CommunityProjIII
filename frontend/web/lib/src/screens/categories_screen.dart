import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({
    super.key,
    required this.controller,
  });

  final WebPortalController controller;

  Future<void> _openCategoryDialog(
    BuildContext context, {
    Category? existing,
  }) async {
    final l10n = context.l10n;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? l10n.webAddCategory : l10n.webRenameCategory),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(labelText: l10n.webCategoryName),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration: InputDecoration(
                  labelText: l10n.webDescriptionOptional,
                ),
              ),
            ],
          ),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              if (existing == null) {
                await controller.createCategory(
                  name,
                  description: descCtrl.text.trim().isEmpty
                      ? null
                      : descCtrl.text.trim(),
                );
              } else {
                await controller.renameCategory(
                  existing.id,
                  name,
                  description: descCtrl.text.trim(),
                );
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;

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
                  Text(l10n.navCategories, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.webCategoriesSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _openCategoryDialog(context),
                icon: const Icon(Symbols.add, size: 18),
                label: Text(l10n.webAddCategory),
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
                  Text(l10n.webAllCategories, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    l10n.webCategoriesDeleteRule,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        DataColumn(label: Text(l10n.webCategory)),
                        DataColumn(label: Text(l10n.webColProducts)),
                        DataColumn(label: Text(l10n.webLowStockItems)),
                        DataColumn(label: Text(l10n.webColActions)),
                      ],
                      rows: [
                        for (final c in controller.categories)
                          DataRow(
                            cells: [
                              DataCell(Text(c.name)),
                              DataCell(Text('${c.productCount}')),
                              DataCell(
                                Text(
                                  '${controller.products.where((p) => p.categoryId == c.id && p.status != StockStatus.inStock).length}',
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: l10n.webRenameCategory,
                                      icon: const Icon(Symbols.edit, size: 20),
                                      onPressed: () => _openCategoryDialog(
                                        context,
                                        existing: c,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: c.productCount > 0
                                          ? l10n.webMoveProductsTooltip
                                          : l10n.webDeleteCategoryTitle,
                                      icon: const Icon(Symbols.delete, size: 20),
                                      onPressed: c.productCount > 0
                                          ? null
                                          : () async {
                                              final ok = await ConfirmDialog.show(
                                                context,
                                                title: l10n.webDeleteCategoryTitle,
                                                message: l10n.webDeleteCategoryMessage(
                                                  c.name,
                                                ),
                                                confirmLabel: l10n.commonDelete,
                                                isDestructive: true,
                                              );
                                              if (ok) {
                                                await controller
                                                    .deleteCategory(c.id);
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
