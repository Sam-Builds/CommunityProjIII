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
    final l10n = context.l10n;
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
                  Text(l10n.navDashboard, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.webDashboardSubtitle,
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
                        l10n.webCsvPrepared(csv.split('\n').length - 2),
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
          Row(
            children: [
              CategoryChip(
                label: l10n.commonToday,
                selected: _rangeDays == 1,
                onSelected: () => setState(() => _rangeDays = 1),
              ),
              const SizedBox(width: 8),
              CategoryChip(
                label: l10n.commonDaysCount(7),
                selected: _rangeDays == 7,
                onSelected: () => setState(() => _rangeDays = 7),
              ),
              const SizedBox(width: 8),
              CategoryChip(
                label: l10n.commonDaysCount(30),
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
                      ? l10n.webTodaysSales
                      : l10n.webSalesRangeDays(_rangeDays),
                  value: MoneyFormatter.formatPaise(rangeRevenue),
                  subtitle: l10n.commonBillCount(rangeSales.length),
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: l10n.webItemsSold,
                  value: '$itemsSold',
                  subtitle: l10n.webAcrossBills(
                    l10n.commonBillCount(rangeSales.length),
                  ),
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: l10n.webSalesTotal,
                  value: MoneyFormatter.formatPaise(monthRevenue),
                  subtitle: l10n.webCompletedBills,
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: l10n.webLowStockItems,
                  value: '${lowStockProducts.length}',
                  subtitle: l10n.webReorderSoon,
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
                          l10n.webSalesThisWeek,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.webDailyRevenue7Days,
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
                        Text(
                          l10n.webTopProducts,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.webRevenueThisWeek,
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
                        Text(
                          l10n.webLowStockTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.webLowStockSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (lowStockProducts.isEmpty)
                          EmptyState(title: l10n.webAllStocked)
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
                        Text(
                          l10n.webRecentSales,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.webLatestBills,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (completedSales.isEmpty)
                          EmptyState(
                            title: l10n.webNoSalesYet,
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
                                        '${l10n.webColBill} ${s.billNumber}',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      Text(
                                        s.paymentMethod.localizedLabel(l10n),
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
    final l10n = context.l10n;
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
          Text(l10n.webMyShift, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(
            ctrl.session?.user.displayName ?? l10n.roleCashier,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: KpiCard(
                  title: l10n.webMySalesToday,
                  value: MoneyFormatter.formatPaise(totalPaise),
                  subtitle: l10n.commonBillCount(mySales.length),
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: l10n.webAverageBill,
                  value: MoneyFormatter.formatPaise(avgPaise),
                  subtitle: l10n.webYourAverage,
                  subtitleColor: extra.success,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: KpiCard(
                  title: l10n.webCashSales,
                  value: MoneyFormatter.formatPaise(cashOnlyPaise),
                  subtitle: l10n.webCashPaymentsOnly,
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
                  Text(l10n.webMyBills, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (mySales.isEmpty)
                    EmptyState(
                      title: l10n.webNoBillsYet,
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
                                '${l10n.webColBill} ${s.billNumber}',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                l10n.commonItemCount(
                                  s.lines.fold<int>(
                                    0,
                                    (sum, l) => sum + l.quantity,
                                  ),
                                ),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                s.paymentMethod.localizedLabel(l10n),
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
                    l10n.webCashierReadOnlyNote,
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

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final dayLabels = List<String>.generate(
      7,
      (i) => DateTimeLocalizer.formatWeekdayShort(i + 1, locale),
    );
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
                    dayLabels[idx],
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
                    '${dayLabels[spot.x.toInt()]}: ${MoneyFormatter.formatPaise(spot.y.round())}',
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
      return EmptyState(
        title: context.l10n.webNoProductSalesYet,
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
