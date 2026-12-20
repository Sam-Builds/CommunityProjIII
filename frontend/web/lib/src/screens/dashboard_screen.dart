import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  final WebPortalController controller;
  final ValueChanged<String> onNavigate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _rangeDays = 1;

  @override
  Widget build(BuildContext context) {
    final role = widget.controller.role;
    if (role == UserRole.cashier) {
      return _buildCashierView(context);
    }
    return _buildAdminView(context);
  }

  Widget _buildAdminView(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final ctrl = widget.controller;

    final now = DateTime.now().toUtc();
    final cutoff = now.subtract(Duration(days: _rangeDays));
    final completedSales =
        ctrl.sales.where((s) => s.status == SaleStatus.completed).toList();
    final rangeSales = completedSales
        .where((s) => s.createdAt.toUtc().isAfter(cutoff))
        .toList();

    final rangeRevenue =
        rangeSales.fold<int>(0, (sum, s) => sum + s.totalPaise);
    final itemsSold = rangeSales.fold<int>(
      0,
      (sum, s) => sum + s.lines.fold<int>(0, (ls, l) => ls + l.quantity),
    );
    final monthRevenue =
        completedSales.fold<int>(0, (sum, s) => sum + s.totalPaise);
    final lowStockProducts =
        ctrl.products.where((p) => p.status != StockStatus.inStock).toList();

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
                  Text('Dashboard', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Sales and stock at a glance',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {
                  final csv = WebPortalController.salesToCsv(rangeSales);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Prepared CSV (${csv.split('\n').length - 2} rows).',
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
          Row(
            children: [
              CategoryChip(
                label: 'Today',
                selected: _rangeDays == 1,
                onSelected: () => setState(() => _rangeDays = 1),
              ),
              const SizedBox(width: 8),
              CategoryChip(
                label: '7 days',
                selected: _rangeDays == 7,
                onSelected: () => setState(() => _rangeDays = 7),
              ),
              const SizedBox(width: 8),
              CategoryChip(
                label: '30 days',
                selected: _rangeDays == 30,
                onSelected: () => setState(() => _rangeDays = 30),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: KpiCard(
                  title: _rangeDays == 1
                      ? "Today's sales"
                      : 'Sales ($_rangeDays days)',
                  value: MoneyFormatter.formatPaise(rangeRevenue),
                  subtitle: '${rangeSales.length} bills',
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Items sold',
                  value: '$itemsSold',
                  subtitle: 'Across ${rangeSales.length} bills',
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Sales total',
                  value: MoneyFormatter.formatPaise(monthRevenue),
                  subtitle: 'Completed bills',
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Low-stock items',
                  value: '${lowStockProducts.length}',
                  subtitle: 'Reorder soon',
                  subtitleColor: extra.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sales this week',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Daily revenue, last 7 days',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 220,
                          child: _WeeklySalesLineChart(
                            dailySales: ctrl.dailySales,
                            scheme: scheme,
                            textTheme: theme.textTheme,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Top products', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Revenue this week',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _TopProductsBars(
                          products: ctrl.productPerformance,
                          scheme: scheme,
                          textTheme: theme.textTheme,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Low stock', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Items at or below their threshold',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (lowStockProducts.isEmpty)
                          const EmptyState(
                            title: 'All items sufficiently stocked',
                          )
                        else
                          for (final p in lowStockProducts.take(6)) ...[
                            ProductRow(
                              product: p,
                              onTap: () => widget.onNavigate(AppRoutes.inventory),
                            ),
                            const Divider(),
                          ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Recent sales', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Latest bills',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (completedSales.isEmpty)
                          const EmptyState(
                            title: 'No sales recorded yet',
                            icon: Symbols.receipt_long,
                          )
                        else
                          for (final s in completedSales.take(6))
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Bill ${s.billNumber}',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        s.paymentMethod.label,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    MoneyFormatter.formatPaise(s.totalPaise),
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCashierView(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final ctrl = widget.controller;
    final mySales =
        ctrl.sales.where((s) => s.status == SaleStatus.completed).toList();
    final totalPaise = mySales.fold<int>(0, (sum, s) => sum + s.totalPaise);
    final avgPaise = mySales.isEmpty ? 0 : totalPaise ~/ mySales.length;
    final cashOnlyPaise = WebPortalController.cashOnlyTotalPaise(mySales);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('My shift', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(
            ctrl.session?.user.displayName ?? 'Cashier',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: KpiCard(
                  title: 'My sales today',
                  value: MoneyFormatter.formatPaise(totalPaise),
                  subtitle: '${mySales.length} bills',
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Average bill',
                  value: MoneyFormatter.formatPaise(avgPaise),
                  subtitle: 'Your average',
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: 'Cash sales',
                  value: MoneyFormatter.formatPaise(cashOnlyPaise),
                  subtitle: 'Cash payments only',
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
                  Text('My bills', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (mySales.isEmpty)
                    const EmptyState(
                      title: 'No bills completed yet',
                      icon: Symbols.receipt_long,
                    )
                  else
                    for (final s in mySales) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Bill ${s.billNumber}',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                '${s.lines.fold<int>(0, (sum, l) => sum + l.quantity)} items',
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                s.paymentMethod.label,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              MoneyFormatter.formatPaise(s.totalPaise),
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                    ],
                  const SizedBox(height: 12),
                  Text(
                    'Products are read-only for cashiers. Ask the stock keeper or owner to change prices or stock.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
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

class _WeeklySalesLineChart extends StatelessWidget {
  const _WeeklySalesLineChart({
    required this.dailySales,
    required this.scheme,
    required this.textTheme,
  });

  final List<DailySalesReport> dailySales;
  final ColorScheme scheme;
  final TextTheme textTheme;

  static const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final valuesPaise = List<int>.filled(7, 0);
    for (final d in dailySales) {
      final weekdayIndex = (d.date.weekday - 1).clamp(0, 6);
      valuesPaise[weekdayIndex] += d.revenuePaise;
    }

    final spots = List<FlSpot>.generate(
      7,
      (i) => FlSpot(i.toDouble(), valuesPaise[i].toDouble()),
    );

    final maxPaise = valuesPaise.fold<int>(0, (a, b) => a > b ? a : b);
    final maxY = maxPaise <= 0 ? 1000.0 : maxPaise * 1.2;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 6,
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
              interval: 1,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx > 6) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _dayLabels[idx],
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) => touchedSpots
                .map(
                  (spot) => LineTooltipItem(
                    '${_dayLabels[spot.x.toInt()]}: ${MoneyFormatter.formatPaise(spot.y.round())}',
                    TextStyle(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: false,
            color: scheme.primary,
            barWidth: 2.5,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: scheme.primaryContainer.withValues(alpha: 0.45),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopProductsBars extends StatelessWidget {
  const _TopProductsBars({
    required this.products,
    required this.scheme,
    required this.textTheme,
  });

  final List<ProductPerformanceReport> products;
  final ColorScheme scheme;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final top = products.take(5).toList();
    if (top.isEmpty) {
      return const EmptyState(
        title: 'No product sales yet',
        icon: Symbols.bar_chart,
      );
    }

    final maxRev = top.fold<int>(
      1,
      (max, p) => p.revenuePaise > max ? p.revenuePaise : max,
    );

    return Column(
      children: [
        for (final p in top) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  p.productName,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                MoneyFormatter.formatPaise(p.revenuePaise),
                style: textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: p.revenuePaise / maxRev,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHigh,
              color: scheme.primary,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
