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
    final l10n = context.l10n;
    final usernameCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final pinCtrl = TextEditingController();
    UserRole role = UserRole.cashier;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text(l10n.webAddUser),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: usernameCtrl,
                  decoration: InputDecoration(labelText: l10n.authUsername),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: l10n.webDisplayName),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  initialValue: role,
                  decoration: InputDecoration(labelText: l10n.webColRole),
                  items: [
                    for (final r in UserRole.values)
                      DropdownMenuItem(
                        value: r,
                        child: Text(r.localizedLabel(l10n)),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setDlgState(() => role = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passwordCtrl,
                  obscureText: true,
                  decoration: InputDecoration(labelText: l10n.authPassword),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: pinCtrl,
                  obscureText: true,
                  maxLength: 4,
                  decoration: InputDecoration(
                    labelText: l10n.webKioskPinOptional,
                    counterText: '',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.commonCancel),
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
              child: Text(l10n.webCreateUser),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openChangeRoleDialog(BuildContext context, User user) async {
    final l10n = context.l10n;
    UserRole role = user.role;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text(l10n.webChangeRoleTitle(user.displayName)),
          content: DropdownButtonFormField<UserRole>(
            initialValue: role,
            decoration: InputDecoration(labelText: l10n.webColRole),
            items: [
              for (final r in UserRole.values)
                DropdownMenuItem(
                  value: r,
                  child: Text(r.localizedLabel(l10n)),
                ),
            ],
            onChanged: (v) {
              if (v != null) setDlgState(() => role = v);
            },
          ),
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () async {
                await controller.changeUserRole(user.id, role);
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: Text(l10n.commonSave),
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
    final l10n = context.l10n;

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
                  Text(l10n.navUsers, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.webUsersSubtitle,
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
                label: Text(l10n.webAddUser),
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
                        Text(l10n.webAllUsers, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: [
                              DataColumn(label: Text(l10n.webColUser)),
                              DataColumn(label: Text(l10n.webColRole)),
                              DataColumn(label: Text(l10n.webColStatus)),
                              DataColumn(label: Text(l10n.webColActions)),
                            ],
                            rows: [
                              for (final u in controller.users)
                                DataRow(
                                  cells: [
                                    DataCell(Text(u.displayName)),
                                    DataCell(Text(u.role.localizedLabel(l10n))),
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
                                          u.isActive
                                              ? l10n.commonActive
                                              : l10n.commonInactive,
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
                                            tooltip: l10n.webChangeRoleTitle(
                                              u.displayName,
                                            ),
                                            icon: const Icon(
                                              Symbols.edit,
                                              size: 20,
                                            ),
                                            onPressed: () =>
                                                _openChangeRoleDialog(context, u),
                                          ),
                                          IconButton(
                                            tooltip: l10n.webDeactivate,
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
                                                      title: l10n
                                                          .webDeactivateUserTitle,
                                                      message: l10n
                                                          .webDeactivateProductMessage(
                                                        u.displayName,
                                                      ),
                                                      confirmLabel:
                                                          l10n.webDeactivate,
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
                        Text(l10n.webRoles, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          l10n.webRolesSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _RoleDesc(
                          title: l10n.roleAdmin,
                          description: l10n.webRoleDescAdmin,
                        ),
                        const Divider(),
                        _RoleDesc(
                          title: l10n.roleCashier,
                          description: l10n.webRoleDescCashier,
                        ),
                        const Divider(),
                        _RoleDesc(
                          title: l10n.roleStockKeeper,
                          description: l10n.webRoleDescStockKeeper,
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
