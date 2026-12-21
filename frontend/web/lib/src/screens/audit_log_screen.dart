import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({
    super.key,
    required this.controller,
  });

  final WebPortalController controller;

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  AuditCategory? _filter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final logs = widget.controller.auditLogs.where((l) {
      if (_filter == null) return true;
      return l.category == _filter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.navAuditLog, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(
            l10n.webAuditSubtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CategoryChip(
                label: l10n.commonAll,
                selected: _filter == null,
                onSelected: () => setState(() => _filter = null),
              ),
              CategoryChip(
                label: l10n.webFilterPrices,
                selected: _filter == AuditCategory.prices,
                onSelected: () => setState(() => _filter = AuditCategory.prices),
              ),
              CategoryChip(
                label: l10n.webFilterStock,
                selected: _filter == AuditCategory.stock,
                onSelected: () => setState(() => _filter = AuditCategory.stock),
              ),
              CategoryChip(
                label: l10n.webFilterVoidedSales,
                selected: _filter == AuditCategory.voidedSales,
                onSelected: () =>
                    setState(() => _filter = AuditCategory.voidedSales),
              ),
              CategoryChip(
                label: l10n.webFilterUsers,
                selected: _filter == AuditCategory.users,
                onSelected: () => setState(() => _filter = AuditCategory.users),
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
                  Text(l10n.webActivity, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (logs.isEmpty)
                    EmptyState(
                      title: l10n.webNoAuditEvents,
                      icon: Symbols.history,
                    )
                  else
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(l10n.webColTime)),
                          DataColumn(label: Text(l10n.webColUser)),
                          DataColumn(label: Text(l10n.webColAction)),
                          DataColumn(label: Text(l10n.webColDetail)),
                        ],
                        rows: [
                          for (final log in logs)
                            DataRow(
                              cells: [
                                DataCell(
                                  Text(
                                    '${log.createdAt.toLocal().hour.toString().padLeft(2, '0')}:${log.createdAt.toLocal().minute.toString().padLeft(2, '0')}',
                                  ),
                                ),
                                DataCell(Text(log.userName)),
                                DataCell(Text(log.action)),
                                DataCell(Text(log.detail)),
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
