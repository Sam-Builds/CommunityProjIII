import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';
import '../widgets/kiosk_top_bar.dart';
import 'discount_dialog.dart';

class SaleScreen extends StatefulWidget {
  const SaleScreen({
    super.key,
    required this.controller,
    this.localeController,
    required this.onCheckout,
    required this.onOpenHeldSales,
    required this.onOpenShift,
    required this.onOpenSettings,
  });

  final KioskController controller;
  final LocaleController? localeController;
  final VoidCallback onCheckout;
  final VoidCallback onOpenHeldSales;
  final VoidCallback onOpenShift;
  final VoidCallback onOpenSettings;

  @override
  State<SaleScreen> createState() => _SaleScreenState();
}

class _SaleScreenState extends State<SaleScreen> {
  final _scanController = TextEditingController();
  final _scanFocusNode = FocusNode();
  String _searchQuery = '';

  @override
  void dispose() {
    _scanController.dispose();
    _scanFocusNode.dispose();
    super.dispose();
  }

  void _refocusScanner() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scanFocusNode.requestFocus();
      }
    });
  }

  Future<void> _tryAddProduct(Product product) async {
    final outcome = widget.controller.addProductToCart(product);
    if (outcome == AddToCartOutcome.needsStockOverride && mounted) {
      final l10n = context.l10n;
      final override = await ConfirmDialog.show(
        context,
        title: l10n.kioskInsufficientStockTitle,
        message: l10n.kioskInsufficientStockMessage(
          product.name,
          product.stockQuantity,
        ),
        confirmLabel: l10n.kioskOverride,
        cancelLabel: l10n.commonCancel,
        isDestructive: true,
      );
      if (override) {
        widget.controller.addProductToCart(
          product,
          allowOutOfStockOverride: true,
        );
      }
    }
    _scanController.clear();
    setState(() => _searchQuery = '');
    _refocusScanner();
  }

  Future<void> _handleScanSubmitted(String code) async {
    final exact = widget.controller.findExactBarcodeOrSku(code);
    if (exact != null) {
      await _tryAddProduct(exact);
      return;
    }

    final matches = widget.controller.searchProducts(code);
    if (matches.length == 1) {
      await _tryAddProduct(matches.first);
      return;
    }

    if (matches.isEmpty && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.kioskNoProductFound(code))),
      );
      _scanController.clear();
      setState(() => _searchQuery = '');
      _refocusScanner();
    }
  }

  Future<void> _confirmClearSale() async {
    if (widget.controller.cart.isEmpty) return;
    final l10n = context.l10n;
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.kioskClearSaleTitle,
      message: l10n.kioskClearSaleMessage,
      confirmLabel: l10n.kioskClearSale,
      isDestructive: true,
    );
    if (confirmed) {
      widget.controller.clearCart();
    }
    _refocusScanner();
  }

  Future<void> _openDiscount() async {
    final result = await DiscountDialog.show(
      context,
      subtotalPaise: widget.controller.subtotalPaise,
      initialDiscount: widget.controller.discount,
      onVerifyManagerPin: widget.controller.verifyManagerPin,
    );
    if (result != null) {
      widget.controller.applyDiscount(result);
    }
    _refocusScanner();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final ctrl = widget.controller;
    final matches = ctrl.searchProducts(_searchQuery);
    final canCheckout =
        ctrl.shift.isOpen && ctrl.isConnected && ctrl.cart.isNotEmpty;

    return Scaffold(
      body: Column(
        children: [
          KioskTopBar(
            controller: ctrl,
            localeController: widget.localeController,
            onOpenHeldSales: widget.onOpenHeldSales,
            onOpenShift: widget.onOpenShift,
            onOpenSettings: widget.onOpenSettings,
          ),
          if (!ctrl.shift.isOpen || !ctrl.isConnected)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              color: scheme.errorContainer,
              child: Row(
                children: [
                  Icon(Symbols.warning, color: scheme.error, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      !ctrl.isConnected
                          ? l10n.kioskOfflineBanner
                          : l10n.kioskNoShiftBanner,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (!ctrl.shift.isOpen)
                    TextButton(
                      onPressed: widget.onOpenShift,
                      child: Text(l10n.kioskOpenShift),
                    ),
                ],
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  ScanField(
                    controller: _scanController,
                    focusNode: _scanFocusNode,
                    hintText: l10n.kioskScanFieldHint,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    onSubmitted: _handleScanSubmitted,
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final summaryWidth =
                            constraints.maxWidth >= 1500 ? 400.0 : 320.0;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  if (matches.isNotEmpty) ...[
                                    Card(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxHeight: 200,
                                        ),
                                        child: ListView.separated(
                                          shrinkWrap: true,
                                          itemCount: matches.length,
                                          separatorBuilder: (_, _) =>
                                              const Divider(),
                                          itemBuilder: (context, i) {
                                            final p = matches[i];
                                            return ProductRow(
                                              product: p,
                                              onTap: () => _tryAddProduct(p),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  Expanded(
                                    child: Card(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                const Icon(
                                                  Symbols.shopping_cart,
                                                  size: 24,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  l10n.kioskCartTitle(
                                                    l10n.commonItemCount(
                                                      ctrl.totalItemCount,
                                                    ),
                                                  ),
                                                  style: theme
                                                      .textTheme.titleMedium,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Expanded(
                                              child: ctrl.cart.isEmpty
                                                  ? EmptyState(
                                                      title: l10n
                                                          .kioskCartEmptyTitle,
                                                      subtitle: l10n
                                                          .kioskCartEmptySubtitle,
                                                      icon: Symbols
                                                          .barcode_scanner,
                                                    )
                                                  : ListView.separated(
                                                      itemCount:
                                                          ctrl.cart.length,
                                                      separatorBuilder: (_, _) =>
                                                              const Divider(),
                                                      itemBuilder:
                                                          (context, index) {
                                                        final line =
                                                            ctrl.cart[index];
                                                        return SaleLineRow(
                                                          line: line
                                                              .toSaleItem(),
                                                          onIncrement: () async {
                                                            final out = ctrl
                                                                .incrementLine(
                                                              line.product.id,
                                                            );
                                                            if (out ==
                                                                    AddToCartOutcome
                                                                        .needsStockOverride &&
                                                                context
                                                                    .mounted) {
                                                              final ok =
                                                                  await ConfirmDialog
                                                                      .show(
                                                                context,
                                                                title: l10n
                                                                    .kioskInsufficientStockTitle,
                                                                message: l10n
                                                                    .kioskInsufficientStockMessage(
                                                                  line.product
                                                                      .name,
                                                                  line.product
                                                                      .stockQuantity,
                                                                ),
                                                                confirmLabel:
                                                                    l10n.kioskOverride,
                                                                isDestructive:
                                                                    true,
                                                              );
                                                              if (ok) {
                                                                ctrl.incrementLine(
                                                                  line.product
                                                                      .id,
                                                                  allowOutOfStockOverride:
                                                                      true,
                                                                );
                                                              }
                                                            }
                                                            _refocusScanner();
                                                          },
                                                          onDecrement: () {
                                                            ctrl.decrementLine(
                                                              line.product.id,
                                                            );
                                                            _refocusScanner();
                                                          },
                                                          onRemove: () {
                                                            ctrl.removeLine(
                                                              line.product.id,
                                                            );
                                                            _refocusScanner();
                                                          },
                                                        );
                                                      },
                                                    ),
                                            ),
                                            const SizedBox(height: 12),
                                            Wrap(
                                              spacing: 10,
                                              runSpacing: 8,
                                              children: [
                                                OutlinedButton(
                                                  onPressed: ctrl.cart.isEmpty
                                                      ? null
                                                      : _confirmClearSale,
                                                  child: Text(
                                                    l10n.kioskClearSale,
                                                  ),
                                                ),
                                                FilledButton.tonal(
                                                  onPressed: ctrl.cart.isEmpty
                                                      ? null
                                                      : () {
                                                          ctrl.holdCurrentSale();
                                                          _refocusScanner();
                                                        },
                                                  child: Text(
                                                    l10n.kioskHoldSale,
                                                  ),
                                                ),
                                                FilledButton.tonal(
                                                  onPressed: ctrl.cart.isEmpty
                                                      ? null
                                                      : _openDiscount,
                                                  child: Text(
                                                    l10n.kioskDiscount,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: summaryWidth,
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.kioskSummary,
                                        style: theme.textTheme.titleLarge,
                                      ),
                                      const SizedBox(height: 16),
                                      _SummaryRow(
                                        label: l10n.kioskItemsLabel,
                                        value: '${ctrl.totalItemCount}',
                                      ),
                                      const SizedBox(height: 8),
                                      _SummaryRow(
                                        label: l10n.kioskSubtotal,
                                        value: MoneyFormatter.formatPaise(
                                          ctrl.subtotalPaise,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _SummaryRow(
                                        label: l10n.kioskDiscount,
                                        value: MoneyFormatter.formatPaise(
                                          ctrl.discountPaise,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _SummaryRow(
                                        label: l10n.kioskTax,
                                        value: MoneyFormatter.formatPaise(
                                          ctrl.taxTotalPaise,
                                        ),
                                      ),
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        child: Divider(),
                                      ),
                                      Text(
                                        l10n.kioskTotalDue,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        MoneyFormatter.formatPaise(
                                          ctrl.totalDuePaise,
                                        ),
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                          color: scheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const Spacer(),
                                      SizedBox(
                                        width: double.infinity,
                                        child: FilledButton(
                                          style:
                                              ShopPosButtonStyles.kiosk(scheme),
                                          onPressed: canCheckout
                                              ? widget.onCheckout
                                              : null,
                                          child: Text(l10n.kioskCheckout),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}
