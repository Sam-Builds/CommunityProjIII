import 'package:flutter/material.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/category.dart';

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      selectedColor: scheme.primary,
      backgroundColor: scheme.primaryContainer,
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: selected ? scheme.onPrimary : scheme.onPrimaryContainer,
          ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide.none,
      ),
    );
  }
}

class CategoryFilterRow extends StatelessWidget {
  const CategoryFilterRow({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<Category> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          CategoryChip(
            label: AppLocalizations.of(context)?.commonAll ?? 'All',
            selected: selectedCategoryId == null,
            onSelected: () => onSelected(null),
          ),
          for (final category in categories) ...[
            const SizedBox(width: 8),
            CategoryChip(
              label: category.name,
              selected: selectedCategoryId == category.id,
              onSelected: () => onSelected(category.id),
            ),
          ],
        ],
      ),
    );
  }
}
