import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';
import '../widgets/kiosk_top_bar.dart';

class HeldSalesScreen extends StatefulWidget {
  const HeldSalesScreen({
    super.key,
    required this.controller,
    this.localeController,
    required this.onBackToSale,
  });

  final KioskController controller;
  final LocaleController? localeController;
  final VoidCallback onBackToSale;

  @override
  State<HeldSalesScreen> createState() => _HeldSalesScreenState();
}

class _HeldSalesScreenState extends State<HeldSalesScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final heldList = widget.controller.heldSales;

    final HeldSale? selected = heldList.isEmpty
        ? null
        : heldList.firstWhere(
            (h) => h.id == _selectedId,
            orElse: () => heldList.first,
          );

    return Scaffold(
      body: Column(
        children: [
          KioskTopBar(
            controller: widget.controller,
            localeController: widget.localeController,
            breadcrumb: l10n.kioskHeldSalesTitle,
            onBack: widget.onBackToSale,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.kioskHeldSalesTitle, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          l10n.kioskHeldSalesSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: heldList.isEmpty
                              ? EmptyState(
                                  title: l10n.kioskNoHeldSales,
                                  subtitle: l10n.kioskNoHeldSalesSubtitle,
                                  icon: Symbols.pause_circle,
                                )
                              : ListView.separated(
                                  itemCount: heldList.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final held = heldList[index];
                                    final hh = held.heldAt.hour
                                        .toString()
                                        .padLeft(2, '0');
                                    final mm = held.heldAt.minute
                                        .toString()
                                        .padLeft(2, '0');
                                    return Card(
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () => setState(
                                          () => _selectedId = held.id,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      l10n.kioskHeldAt(
                                                        '$hh:$mm',
                                                        l10n.commonItemCount(
                                                          held.itemCount,
                                                        ),
                                                      ),
                                                      style: theme
                                                          .textTheme.titleMedium,
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      held.note,
                                                      style: theme
                                                          .textTheme.bodyMedium
                                                          ?.copyWith(
                                                        color: scheme
                                                            .onSurfaceVariant,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                MoneyFormatter.formatPaise(
                                                  held.totalPaise,
                                                ),
                                                style:
                                                    theme.textTheme.titleLarge,
                                              ),
                                              const SizedBox(width: 12),
                                              FilledButton.tonal(
                                                onPressed: () {
                                                  widget.controller
                                                      .resumeHeldSale(held);
                                                  widget.onBackToSale();
                                                },
                                                child: Text(l10n.kioskResume),
                                              ),
                                              const SizedBox(width: 8),
                                              OutlinedButton(
                                                onPressed: () => widget
                                                    .controller
                                                    .discardHeldSale(held.id),
                                                child: Text(l10n.kioskDiscard),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  SizedBox(
                    width: 360,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: selected == null
                            ? EmptyState(
                                title: l10n.kioskSelectHeldBill,
                                icon: Symbols.receipt_long,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.kioskPreview(
                                      l10n.commonItemCount(selected.itemCount),
                                    ),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: ListView.separated(
                                      itemCount: selected.lines.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 8),
                                      itemBuilder: (context, i) {
                                        final line = selected.lines[i];
                                        return Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${line.product.name} × ${line.quantity}',
                                                style:
                                                    theme.textTheme.bodyMedium,
                                              ),
                                            ),
                                            Text(
                                              MoneyFormatter.formatPaise(
                                                line.lineTotalPaise,
                                              ),
                                              style:
                                                  theme.textTheme.bodyMedium,
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      style: ShopPosButtonStyles.kiosk(scheme),
                                      onPressed: () {
                                        widget.controller
                                            .resumeHeldSale(selected);
                                        widget.onBackToSale();
                                      },
                                      child: Text(l10n.kioskResumeThisBill),
                                    ),
                                  ),
                                ],
                              ),
                      ),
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
