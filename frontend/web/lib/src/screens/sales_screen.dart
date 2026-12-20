import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({
    super.key,
    required this.controller,
  });

  final WebPortalController controller;

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  int _daysFilter = 0; // 0 = All, 1 = Today, 7 = 7 days
  PaymentMethod? _paymentFilter;
  String? _cashierFilter;

  void _showBillDetails(Sale sale) {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          title: Text('Bill ${sale.billNumber} · ${sale.paymentMethod.label}'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cashier: ${sale.cashierName} · Status: ${sale.status.label}',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                for (final line in sale.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${line.productName} × ${line.quantity}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          MoneyFormatter.formatPaise(line.lineTotalPaise),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: theme.textTheme.titleMedium),
                    Text(
                      MoneyFormatter.formatPaise(sale.totalPaise),
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final allSales = widget.controller.sales;

    final cashiers = allSales.map((s) => s.cashierName).toSet().toList()..sort();
    final now = DateTime.now().toUtc();

    final filtered = allSales.where((s) {
      if (_daysFilter > 0 &&
          s.createdAt
              .toUtc()
              .isBefore(now.subtract(Duration(days: _daysFilter)))) {
        return false;
      }
      if (_paymentFilter != null && s.paymentMethod != _paymentFilter) {
        return false;
      }
      if (_cashierFilter != null && s.cashierName != _cashierFilter) {
        return false;
      }
      return true;
    }).toList();

    final completed =
        filtered.where((s) => s.status == SaleStatus.completed).toList();
    final totalPaise = completed.fold<int>(0, (sum, s) => sum + s.totalPaise);
    final avgPaise = completed.isEmpty ? 0 : totalPaise ~/ completed.length;
    final cashOnlyPaise = WebPortalController.cashOnlyTotalPaise(completed);
    final cashSharePct =
        totalPaise == 0 ? 0 : ((cashOnlyPaise * 100) / totalPaise).round();
    final refundedPaise = filtered
        .where((s) => s.status != SaleStatus.completed)
        .fold<int>(0, (sum, s) => sum + s.totalPaise);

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
                  Text('Sales', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Every bill from the kiosk and portal',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {
                  final csv = WebPortalController.salesToCsv(filtered);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Exported CSV (${csv.split('\n').length - 2} bills).',
                      ),
                    ),
                  );
                },
                icon: const Icon(Symbols.download, size: 18),
                label: const Text('Export CSV'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CategoryChip(
                label: 'All dates',
                selected: _daysFilter == 0,
                onSelected: () => setState(() => _daysFilter = 0),
              ),
              CategoryChip(
                label: 'Today',
                selected: _daysFilter == 1,
                onSelected: () => setState(() => _daysFilter = 1),
              ),
              CategoryChip(
                label: '7 days',
                selected: _daysFilter == 7,
                onSelected: () => setState(() => _daysFilter = 7),
              ),
              const SizedBox(width: 12),
              CategoryChip(
                label: 'All payments',
                selected: _paymentFilter == null,
                onSelected: () => setState(() => _paymentFilter = null),
              ),
              for (final method in PaymentMethod.values)
                CategoryChip(
                  label: method.label,
                  selected: _paymentFilter == method,
                  onSelected: () => setState(() => _paymentFilter = method),
                ),
              if (cashiers.length > 1) ...[
                const SizedBox(width: 12),
                SizedBox(
                  width: 180,
                  child: DropdownButtonFormField<String?>(
                    initialValue: _cashierFilter,
                    decoration: const InputDecoration(labelText: 'Cashier'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('All cashiers'),
                      ),
                      for (final c in cashiers)
                        DropdownMenuItem<String?>(value: c, child: Text(c)),
                    ],
                    onChanged: (v) => setState(() => _cashierFilter = v),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: KpiCard(
                  title: 'Total sales',
                  value: MoneyFormatter.formatPaise(totalPaise),
                  subtitle: 'From ${completed.length} bills',
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Average bill',
                  value: MoneyFormatter.formatPaise(avgPaise),
                  subtitle: 'Completed bills',
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Cash share',
                  value: '$cashSharePct%',
                  subtitle:
                      'Cash: ${MoneyFormatter.formatPaise(cashOnlyPaise)}',
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Voided / refunds',
                  value: MoneyFormatter.formatPaise(refundedPaise),
                  subtitle: 'Excluded from totals',
                  subtitleColor: scheme.onSurfaceVariant,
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
                  Text('Bills', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Click a bill to see its items and payment',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    const EmptyState(
                      title: 'No bills match your filters',
                      icon: Symbols.receipt_long,
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Bill')),
                          DataColumn(label: Text('Cashier')),
                          DataColumn(label: Text('Items')),
                          DataColumn(label: Text('Payment')),
                          DataColumn(label: Text('Status')),
                          DataColumn(label: Text('Total')),
                        ],
                        rows: [
                          for (final s in filtered)
                            DataRow(
                              onSelectChanged: (_) => _showBillDetails(s),
                              cells: [
                                DataCell(Text(s.billNumber)),
                                DataCell(Text(s.cashierName)),
                                DataCell(
                                  Text(
                                    '${s.lines.fold<int>(0, (sum, l) => sum + l.quantity)}',
                                  ),
                                ),
                                DataCell(Text(s.paymentMethod.label)),
                                DataCell(Text(s.status.label)),
                                DataCell(
                                  Text(MoneyFormatter.formatPaise(s.totalPaise)),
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
