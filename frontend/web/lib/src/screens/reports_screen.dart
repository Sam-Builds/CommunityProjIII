import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.controller,
  });

  final WebPortalController controller;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

enum _ReportTab { sales, profit, productPerformance, stockValuation }

class _ReportsScreenState extends State<ReportsScreen> {
  _ReportTab _selectedTab = _ReportTab.sales;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final l10n = context.l10n;
    final ctrl = widget.controller;
    final isStockKeeper = ctrl.role == UserRole.stockKeeper;

    final tabs = isStockKeeper
        ? const [_ReportTab.stockValuation]
        : const [
            _ReportTab.sales,
            _ReportTab.profit,
            _ReportTab.productPerformance,
            _ReportTab.stockValuation,
          ];

    String tabLabel(_ReportTab tab) => switch (tab) {
          _ReportTab.sales => l10n.webTabSales,
          _ReportTab.profit => l10n.webTabProfit,
          _ReportTab.productPerformance => l10n.webTabProductPerformance,
          _ReportTab.stockValuation => l10n.webTabStockValuation,
        };

    final activeTab = tabs.contains(_selectedTab) ? _selectedTab : tabs.first;
    final breakdown = WebPortalController.paymentBreakdown(ctrl.sales);
    final cashOnlyPaise = WebPortalController.cashOnlyTotalPaise(ctrl.sales);
    final totalRevenue = ctrl.dailySales.fold<int>(
      0,
      (sum, d) => sum + d.revenuePaise,
    );
    final totalUnitsSold = ctrl.productPerformance.fold<int>(
      0,
      (sum, p) => sum + p.unitsSold,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.navReports, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(
            isStockKeeper
                ? l10n.webReportsSubtitleStock
                : l10n.webReportsSubtitleAdmin,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tab in tabs)
                CategoryChip(
                  label: tabLabel(tab),
                  selected: activeTab == tab,
                  onSelected: () => setState(() => _selectedTab = tab),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (activeTab == _ReportTab.sales) ...[
            Row(
              children: [
                Expanded(
                  child: KpiCard(
                    title: l10n.webRevenue30Days,
                    value: MoneyFormatter.formatPaise(totalRevenue),
                    subtitle: l10n.webActiveDaysCount(ctrl.dailySales.length),
                    subtitleColor: extra.success,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: KpiCard(
                    title: l10n.webCashSalesOnly,
                    value: MoneyFormatter.formatPaise(cashOnlyPaise),
                    subtitle: l10n.webExcludesOtherMethods,
                    subtitleColor: extra.success,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: KpiCard(
                    title: l10n.webUnitsSold,
                    value: '$totalUnitsSold',
                    subtitle: l10n.webAcrossAllItems,
                    subtitleColor: extra.success,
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
                    Text(l10n.webDailySales, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      l10n.webLast30Days,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 240,
                      child: _DailySalesBarChart(
                        dailySales: ctrl.dailySales,
                        scheme: scheme,
                        textTheme: theme.textTheme,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.webSalesByPaymentMethod,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(l10n.webColPaymentMethod)),
                          DataColumn(label: Text(l10n.webColBills)),
                          DataColumn(label: Text(l10n.webColTotal)),
                        ],
                        rows: [
                          for (final row in breakdown)
                            DataRow(
                              cells: [
                                DataCell(Text(row.method.localizedLabel(l10n))),
                                DataCell(Text('${row.billCount}')),
                                DataCell(
                                  Text(MoneyFormatter.formatPaise(row.totalPaise)),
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
          ] else if (activeTab == _ReportTab.profit ||
              activeTab == _ReportTab.productPerformance) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.webTabProductPerformance,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (ctrl.productPerformance.isEmpty)
                      EmptyState(title: l10n.webNoProductSalesYet)
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            DataColumn(label: Text(l10n.webColProduct)),
                            DataColumn(label: Text(l10n.webSku)),
                            DataColumn(label: Text(l10n.webColUnitsSold)),
                            DataColumn(label: Text(l10n.webColRevenue)),
                          ],
                          rows: [
                            for (final p in ctrl.productPerformance)
                              DataRow(
                                cells: [
                                  DataCell(Text(p.productName)),
                                  DataCell(Text(p.sku)),
                                  DataCell(Text('${p.unitsSold}')),
                                  DataCell(
                                    Text(
                                      MoneyFormatter.formatPaise(p.revenuePaise),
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
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.webTabStockValuation,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (ctrl.stockValuation == null)
                      EmptyState(title: l10n.webNoStockValuation)
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            DataColumn(label: Text(l10n.webColProduct)),
                            DataColumn(label: Text(l10n.webCategory)),
                            DataColumn(label: Text(l10n.webColStock)),
                            DataColumn(label: Text(l10n.webColStatus)),
                            if (!isStockKeeper) ...[
                              DataColumn(label: Text(l10n.webColCostValue)),
                              DataColumn(label: Text(l10n.webColRetailValue)),
                            ],
                          ],
                          rows: [
                            for (final item in ctrl.stockValuation!.items)
                              DataRow(
                                cells: [
                                  DataCell(Text(item.productName)),
                                  DataCell(Text(item.categoryName)),
                                  DataCell(Text('${item.stockQuantity}')),
                                  DataCell(StatusChip(status: item.status)),
                                  if (!isStockKeeper) ...[
                                    DataCell(
                                      Text(
                                        item.costValuePaise != null
                                            ? MoneyFormatter.formatPaise(
                                                item.costValuePaise!,
                                              )
                                            : '—',
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        item.retailValuePaise != null
                                            ? MoneyFormatter.formatPaise(
                                                item.retailValuePaise!,
                                              )
                                            : '—',
                                      ),
                                    ),
                                  ],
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
        ],
      ),
    );
  }
}

class _DailySalesBarChart extends StatelessWidget {
  const _DailySalesBarChart({
    required this.dailySales,
    required this.scheme,
    required this.textTheme,
  });

  final List<DailySalesReport> dailySales;
  final ColorScheme scheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final days = dailySales.take(30).toList().reversed.toList();
    final barCount = days.isEmpty ? 30 : days.length;
    final maxPaise = days.fold<int>(
      0,
      (max, d) => d.revenuePaise > max ? d.revenuePaise : max,
    );
    final maxY = maxPaise <= 0 ? 1000.0 : maxPaise * 1.2;

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: scheme.outline,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= barCount) return const SizedBox.shrink();
                if (barCount > 15 && idx % 3 != 0 && idx != barCount - 1) {
                  return const SizedBox.shrink();
                }
                final label = days.isEmpty
                    ? 'D${idx + 1}'
                    : '${days[idx].date.day}/${days[idx].date.month}';
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              return BarTooltipItem(
                MoneyFormatter.formatPaise(rod.toY.round()),
                TextStyle(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ),
        barGroups: List.generate(barCount, (i) {
          final y = days.isEmpty ? 0.0 : days[i].revenuePaise.toDouble();
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: y,
                color: scheme.primary,
                width: barCount > 20 ? 14 : 24,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
