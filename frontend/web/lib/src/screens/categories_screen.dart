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
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add category' : 'Rename category'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Category name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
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
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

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
                  Text('Categories', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Group products so they are easy to find',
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
                label: const Text('Add category'),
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
                  Text('All categories', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'A category with products cannot be deleted until those products move',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DataTable(
                    columns: const [
                      DataColumn(label: Text('Category')),
                      DataColumn(label: Text('Products')),
                      DataColumn(label: Text('Low-stock items')),
                      DataColumn(label: Text('Actions')),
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
                                    tooltip: 'Rename',
                                    icon: const Icon(Symbols.edit, size: 20),
                                    onPressed: () => _openCategoryDialog(
                                      context,
                                      existing: c,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: c.productCount > 0
                                        ? 'Move products before deleting'
                                        : 'Delete category',
                                    icon: const Icon(Symbols.delete, size: 20),
                                    onPressed: c.productCount > 0
                                        ? null
                                        : () async {
                                            final ok = await ConfirmDialog.show(
                                              context,
                                              title: 'Delete category?',
                                              message: 'Delete ${c.name}?',
                                              confirmLabel: 'Delete',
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
