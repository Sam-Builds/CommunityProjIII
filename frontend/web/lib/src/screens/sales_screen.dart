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
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          title: Text(
            l10n.webBillDialogTitle(
              sale.billNumber,
              sale.paymentMethod.localizedLabel(l10n),
            ),
          ),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.webBillDialogSubtitle(
                    sale.cashierName,
                    sale.status.localizedLabel(l10n),
                  ),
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
                    Text(l10n.kioskTotal, style: theme.textTheme.titleMedium),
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
              child: Text(l10n.commonClose),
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
    final l10n = context.l10n;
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
                  Text(l10n.navSales, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.webSalesSubtitle,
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
                        l10n.webCsvExported(csv.split('\n').length - 2),
                      ),
                    ),
                  );
                },
                icon: const Icon(Symbols.download, size: 18),
                label: Text(l10n.commonExportCsv),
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
                label: l10n.webAllDates,
                selected: _daysFilter == 0,
                onSelected: () => setState(() => _daysFilter = 0),
              ),
              CategoryChip(
                label: l10n.commonToday,
                selected: _daysFilter == 1,
                onSelected: () => setState(() => _daysFilter = 1),
              ),
              CategoryChip(
                label: l10n.commonDaysCount(7),
                selected: _daysFilter == 7,
                onSelected: () => setState(() => _daysFilter = 7),
              ),
              const SizedBox(width: 12),
              CategoryChip(
                label: l10n.webAllPayments,
                selected: _paymentFilter == null,
                onSelected: () => setState(() => _paymentFilter = null),
              ),
              for (final method in PaymentMethod.values)
                CategoryChip(
                  label: method.localizedLabel(l10n),
                  selected: _paymentFilter == method,
                  onSelected: () => setState(() => _paymentFilter = method),
                ),
              if (cashiers.length > 1) ...[
                const SizedBox(width: 12),
                SizedBox(
                  width: 180,
                  child: DropdownButtonFormField<String?>(
                    initialValue: _cashierFilter,
                    decoration: InputDecoration(labelText: l10n.webColCashier),
                    items: [
                      DropdownMenuItem<String?>(
                        value: null,
                        child: Text(l10n.webAllCashiers),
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
                  title: l10n.webTotalSales,
                  value: MoneyFormatter.formatPaise(totalPaise),
                  subtitle: l10n.webFromBills(
                    l10n.commonBillCount(completed.length),
                  ),
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: l10n.webAverageBill,
                  value: MoneyFormatter.formatPaise(avgPaise),
                  subtitle: l10n.webCompletedBills,
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: l10n.webCashShare,
                  value: '$cashSharePct%',
                  subtitle: l10n.webCashShareDetail(
                    MoneyFormatter.formatPaise(cashOnlyPaise),
                  ),
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: l10n.webVoidedRefunds,
                  value: MoneyFormatter.formatPaise(refundedPaise),
                  subtitle: l10n.webExcludedFromTotals,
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
                  Text(l10n.webBills, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    l10n.webBillsHint,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    EmptyState(
                      title: l10n.webNoBillsMatch,
                      icon: Symbols.receipt_long,
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(l10n.webColBill)),
                          DataColumn(label: Text(l10n.webColCashier)),
                          DataColumn(label: Text(l10n.webColItems)),
                          DataColumn(label: Text(l10n.webColPayment)),
                          DataColumn(label: Text(l10n.webColStatus)),
                          DataColumn(label: Text(l10n.webColTotal)),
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
                                DataCell(
                                  Text(s.paymentMethod.localizedLabel(l10n)),
                                ),
                                DataCell(
                                  Text(s.status.localizedLabel(l10n)),
                                ),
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
