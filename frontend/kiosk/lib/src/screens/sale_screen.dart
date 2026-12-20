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
    required this.onCheckout,
    required this.onOpenHeldSales,
    required this.onOpenShift,
    required this.onOpenSettings,
  });

  final KioskController controller;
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
      final override = await ConfirmDialog.show(
        context,
        title: 'Insufficient stock',
        message:
            '${product.name} only has ${product.stockQuantity} in stock. Add anyway?',
        confirmLabel: 'Override',
        cancelLabel: 'Cancel',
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
        SnackBar(content: Text('No product found for "$code".')),
      );
      _scanController.clear();
      setState(() => _searchQuery = '');
      _refocusScanner();
    }
  }

  Future<void> _confirmClearSale() async {
    if (widget.controller.cart.isEmpty) return;
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Clear sale?',
      message: 'Remove all items from the current cart?',
      confirmLabel: 'Clear sale',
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
    final ctrl = widget.controller;
    final matches = ctrl.searchProducts(_searchQuery);
    final canCheckout =
        ctrl.shift.isOpen && ctrl.isConnected && ctrl.cart.isNotEmpty;

    return Scaffold(
      body: Column(
        children: [
          KioskTopBar(
            controller: ctrl,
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
                          ? 'Offline: server unreachable. New sales are blocked until connection is restored.'
                          : 'No shift is open. Open a shift before completing sales.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (!ctrl.shift.isOpen)
                    TextButton(
                      onPressed: widget.onOpenShift,
                      child: const Text('Open shift'),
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
                    hintText: 'Scan barcode or type SKU',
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
                                                  'Cart · ${ctrl.totalItemCount} items',
                                                  style: theme
                                                      .textTheme.titleMedium,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Expanded(
                                              child: ctrl.cart.isEmpty
                                                  ? const EmptyState(
                                                      title: 'Cart is empty',
                                                      subtitle:
                                                          'Scan a barcode or search by name/SKU above.',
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
                                                                title:
                                                                    'Insufficient stock',
                                                                message:
                                                                    '${line.product.name} only has ${line.product.stockQuantity} in stock. Add anyway?',
                                                                confirmLabel:
                                                                    'Override',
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
                                                  child:
                                                      const Text('Clear sale'),
                                                ),
                                                FilledButton.tonal(
                                                  onPressed: ctrl.cart.isEmpty
                                                      ? null
                                                      : () {
                                                          ctrl.holdCurrentSale();
                                                          _refocusScanner();
                                                        },
                                                  child:
                                                      const Text('Hold sale'),
                                                ),
                                                FilledButton.tonal(
                                                  onPressed: ctrl.cart.isEmpty
                                                      ? null
                                                      : _openDiscount,
                                                  child: const Text('Discount'),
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
                                        'Summary',
                                        style: theme.textTheme.titleLarge,
                                      ),
                                      const SizedBox(height: 16),
                                      _SummaryRow(
                                        label: 'Items',
                                        value: '${ctrl.totalItemCount}',
                                      ),
                                      const SizedBox(height: 8),
                                      _SummaryRow(
                                        label: 'Subtotal',
                                        value: MoneyFormatter.formatPaise(
                                          ctrl.subtotalPaise,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _SummaryRow(
                                        label: 'Discount',
                                        value: MoneyFormatter.formatPaise(
                                          ctrl.discountPaise,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _SummaryRow(
                                        label: 'Tax',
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
                                        'Total due',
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
                                          child: const Text('Checkout'),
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
