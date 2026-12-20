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
    final logs = widget.controller.auditLogs.where((l) {
      if (_filter == null) return true;
      return l.category == _filter;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Audit log', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 2),
          Text(
            'Every price, stock and voided-sale change, with who made it',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              CategoryChip(
                label: 'All',
                selected: _filter == null,
                onSelected: () => setState(() => _filter = null),
              ),
              CategoryChip(
                label: 'Prices',
                selected: _filter == AuditCategory.prices,
                onSelected: () => setState(() => _filter = AuditCategory.prices),
              ),
              CategoryChip(
                label: 'Stock',
                selected: _filter == AuditCategory.stock,
                onSelected: () => setState(() => _filter = AuditCategory.stock),
              ),
              CategoryChip(
                label: 'Voided sales',
                selected: _filter == AuditCategory.voidedSales,
                onSelected: () =>
                    setState(() => _filter = AuditCategory.voidedSales),
              ),
              CategoryChip(
                label: 'Users',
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
                  Text('Activity', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  if (logs.isEmpty)
                    const EmptyState(
                      title: 'No audit events',
                      icon: Symbols.history,
                    )
                  else
                    DataTable(
                      columns: const [
                        DataColumn(label: Text('Time')),
                        DataColumn(label: Text('User')),
                        DataColumn(label: Text('Action')),
                        DataColumn(label: Text('Detail')),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
