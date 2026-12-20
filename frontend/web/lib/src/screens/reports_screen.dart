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

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedTab = 'Sales';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final ctrl = widget.controller;
    final isStockKeeper = ctrl.role == UserRole.stockKeeper;

    final tabs = isStockKeeper
        ? const ['Stock valuation']
        : const ['Sales', 'Profit', 'Product performance', 'Stock valuation'];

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
          Text('Reports', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(
            isStockKeeper
                ? 'Stock valuation and unit counts'
                : 'Sales, profit and stock reports',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              for (final tab in tabs)
                CategoryChip(
                  label: tab,
                  selected: activeTab == tab,
                  onSelected: () => setState(() => _selectedTab = tab),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (activeTab == 'Sales') ...[
            Row(
              children: [
                Expanded(
                  child: KpiCard(
                    title: 'Revenue, 30 days',
                    value: MoneyFormatter.formatPaise(totalRevenue),
                    subtitle: '${ctrl.dailySales.length} active days',
                    subtitleColor: extra.success,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: KpiCard(
                    title: 'Cash sales only',
                    value: MoneyFormatter.formatPaise(cashOnlyPaise),
                    subtitle: 'Excludes Card, UPI & Other',
                    subtitleColor: extra.success,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: KpiCard(
                    title: 'Units sold',
                    value: '$totalUnitsSold',
                    subtitle: 'Across all products',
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
                    Text('Daily sales', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      'Last 14 days',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 220,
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
                      'Sales by payment method',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    DataTable(
                      columns: const [
                        DataColumn(label: Text('Payment method')),
                        DataColumn(label: Text('Bills')),
                        DataColumn(label: Text('Total')),
                      ],
                      rows: [
                        for (final row in breakdown)
                          DataRow(
                            cells: [
                              DataCell(Text(row.method.label)),
                              DataCell(Text('${row.billCount}')),
                              DataCell(
                                Text(MoneyFormatter.formatPaise(row.totalPaise)),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ] else if (activeTab == 'Profit' ||
              activeTab == 'Product performance') ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Product performance',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    if (ctrl.productPerformance.isEmpty)
                      const EmptyState(title: 'No product sales yet')
                    else
                      DataTable(
                        columns: const [
                          DataColumn(label: Text('Product')),
                          DataColumn(label: Text('SKU')),
                          DataColumn(label: Text('Units sold')),
                          DataColumn(label: Text('Revenue')),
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
                    Text('Stock valuation', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    if (ctrl.stockValuation == null)
                      const EmptyState(title: 'No stock valuation available')
                    else
                      DataTable(
                        columns: [
                          const DataColumn(label: Text('Product')),
                          const DataColumn(label: Text('Category')),
                          const DataColumn(label: Text('Stock')),
                          const DataColumn(label: Text('Status')),
                          if (!isStockKeeper) ...[
                            const DataColumn(label: Text('Cost value')),
                            const DataColumn(label: Text('Retail value')),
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
    final days = dailySales.take(14).toList().reversed.toList();
    final barCount = days.isEmpty ? 14 : days.length;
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
                final label = days.isEmpty
                    ? 'D${idx + 1}'
                    : '${days[idx].date.day}/${days[idx].date.month}';
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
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
                width: 24,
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
