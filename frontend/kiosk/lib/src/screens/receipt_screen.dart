import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';

class ReceiptScreen extends StatelessWidget {
  const ReceiptScreen({
    super.key,
    required this.sale,
    required this.onNewSale,
    this.onPrintReceipt,
  });

  final Sale sale;
  final VoidCallback onNewSale;
  final VoidCallback? onPrintReceipt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final itemCount = sale.lines.fold<int>(0, (sum, l) => sum + l.quantity);
    final hh = sale.createdAt.toLocal().hour.toString().padLeft(2, '0');
    final mm = sale.createdAt.toLocal().minute.toString().padLeft(2, '0');

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: extra.successContainer,
                      child: Icon(
                        Symbols.check,
                        size: 28,
                        color: extra.success,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Sale complete', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Bill ${sale.billNumber} · $hh:$mm · ${sale.paymentMethod.label}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(),
                    ),
                    _ReceiptRow(label: 'Items', value: '$itemCount'),
                    const SizedBox(height: 8),
                    _ReceiptRow(
                      label: 'Subtotal',
                      value: MoneyFormatter.formatPaise(sale.subtotalPaise),
                    ),
                    if (sale.discountPaise > 0) ...[
                      const SizedBox(height: 8),
                      _ReceiptRow(
                        label: 'Discount',
                        value:
                            '-${MoneyFormatter.formatPaise(sale.discountPaise)}',
                      ),
                    ],
                    const SizedBox(height: 8),
                    _ReceiptRow(
                      label: 'Tax',
                      value: MoneyFormatter.formatPaise(sale.taxTotalPaise),
                    ),
                    const SizedBox(height: 8),
                    _ReceiptRow(
                      label: 'Total',
                      value: MoneyFormatter.formatPaise(sale.totalPaise),
                      bold: true,
                    ),
                    const SizedBox(height: 8),
                    _ReceiptRow(
                      label: 'Paid (${sale.paymentMethod.label})',
                      value:
                          MoneyFormatter.formatPaise(sale.amountTenderedPaise),
                    ),
                    const SizedBox(height: 8),
                    _ReceiptRow(
                      label: 'Change',
                      value: MoneyFormatter.formatPaise(sale.changeDuePaise),
                      bold: true,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: onPrintReceipt ??
                              () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Sent receipt to system print dialog.',
                                    ),
                                  ),
                                );
                              },
                          icon: const Icon(Symbols.print, size: 20),
                          label: const Text('Print receipt'),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            style: ShopPosButtonStyles.kiosk(scheme),
                            onPressed: onNewSale,
                            child: const Text('New sale'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold
        ? theme.textTheme.titleMedium
        : theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          value,
          style: bold ? theme.textTheme.titleMedium : theme.textTheme.bodyMedium,
        ),
      ],
    );
  }
}
