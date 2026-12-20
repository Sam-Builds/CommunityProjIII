import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({
    super.key,
    required this.controller,
  });

  final WebPortalController controller;

  Future<void> _openCreateUserDialog(BuildContext context) async {
    final usernameCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    UserRole role = UserRole.cashier;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Add user'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: usernameCtrl,
                  decoration: const InputDecoration(labelText: 'Username'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Display name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: [
                    for (final r in UserRole.values)
                      DropdownMenuItem(value: r, child: Text(r.apiValue)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlgState(() => role = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: pinCtrl,
                  obscureText: true,
                  maxLength: 4,
                  decoration: const InputDecoration(
                    labelText: 'Kiosk PIN (optional)',
                    counterText: '',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await controller.createUser(
                  CreateUserRequest(
                    username: usernameCtrl.text.trim(),
                    displayName: nameCtrl.text.trim(),
                    role: role,
                    password: passwordCtrl.text,
                    pin: pinCtrl.text.trim().isEmpty
                        ? null
                        : pinCtrl.text.trim(),
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Create user'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openChangeRoleDialog(BuildContext context, User user) async {
    UserRole role = user.role;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Change role · ${user.displayName}'),
          content: DropdownButtonFormField<UserRole>(
            initialValue: role,
            decoration: const InputDecoration(labelText: 'Role'),
            items: [
              for (final r in UserRole.values)
                DropdownMenuItem(value: r, child: Text(r.apiValue)),
            ],
            onChanged: (v) {
              if (v != null) setDlgState(() => role = v);
            },
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await controller.changeUserRole(user.id, role);
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;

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
                  Text('Users', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Who can sign in and what they can do',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _openCreateUserDialog(context),
                icon: const Icon(Symbols.add, size: 18),
                label: const Text('Add user'),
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
                        Text('All users', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 12),
                        DataTable(
                          columns: const [
                            DataColumn(label: Text('User')),
                            DataColumn(label: Text('Role')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Actions')),
                          ],
                          rows: [
                            for (final u in controller.users)
                              DataRow(
                                cells: [
                                  DataCell(Text(u.displayName)),
                                  DataCell(Text(u.role.apiValue)),
                                  DataCell(
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: u.isActive
                                            ? extra.successContainer
                                            : scheme.errorContainer,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        u.isActive ? 'Active' : 'Inactive',
                                        style:
                                            theme.textTheme.bodyMedium?.copyWith(
                                          color: u.isActive
                                              ? extra.success
                                              : scheme.error,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          tooltip: 'Change role',
                                          icon: const Icon(
                                            Symbols.edit,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _openChangeRoleDialog(context, u),
                                        ),
                                        IconButton(
                                          tooltip: 'Deactivate',
                                          icon: const Icon(
                                            Symbols.delete,
                                            size: 20,
                                          ),
                                          onPressed: !u.isActive
                                              ? null
                                              : () async {
                                                  final ok =
                                                      await ConfirmDialog.show(
                                                    context,
                                                    title: 'Deactivate user?',
                                                    message:
                                                        'Deactivate ${u.displayName}?',
                                                    confirmLabel: 'Deactivate',
                                                    isDestructive: true,
                                                  );
                                                  if (ok) {
                                                    await controller
                                                        .deactivateUser(u.id);
                                                  }
                                                },
                                        ),
                                      ],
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
              ),
              const SizedBox(width: 20),
              SizedBox(
                width: 340,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Roles', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'What each role can do',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _RoleDesc(
                          title: 'Admin',
                          description:
                              'Everything, including users, prices and reports',
                        ),
                        const Divider(),
                        _RoleDesc(
                          title: 'Cashier',
                          description:
                              'Sell, scan, take payment and print receipts',
                        ),
                        const Divider(),
                        _RoleDesc(
                          title: 'Stock keeper',
                          description:
                              'Stock in, stock adjustments and low-stock alerts',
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
}

class _RoleDesc extends StatelessWidget {
  const _RoleDesc({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            description,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
