import 'package:flutter/material.dart';
import '../state/mobile_controller.dart';

class MobileSettingsScreen extends StatelessWidget {
  const MobileSettingsScreen({
    super.key,
    required this.controller,
  });

  final MobileController controller;

  Future<void> _editServerUrl(BuildContext context) async {
    final urlCtrl = TextEditingController(text: controller.serverUrl);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Server address'),
        content: TextField(
          controller: urlCtrl,
          decoration: const InputDecoration(hintText: 'http://10.0.2.2:5000'),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await controller.setServerUrl(urlCtrl.text);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final user = controller.session?.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _SectionLabel('Server', theme, scheme),
          Card(
            child: ListTile(
              title: Text(controller.serverUrl, style: theme.textTheme.titleMedium),
              subtitle: Text(controller.isOffline ? 'Offline' : 'Connected'),
              onTap: () => _editServerUrl(context),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('Scanner', theme, scheme),
          Card(
            child: ListTile(
              title: Text('Phone camera', style: theme.textTheme.titleMedium),
              subtitle: const Text('Default'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: Text(
                'Bluetooth scanner',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: const Text('Not paired'),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('Inventory', theme, scheme),
          Card(
            child: ListTile(
              title: Text(
                'Default low-stock threshold',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                '${controller.settings.defaultLowStockThreshold} units',
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel('Account', theme, scheme),
          Card(
            child: ListTile(
              title: Text(
                'Signed in as ${user?.displayName ?? 'User'}',
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text('Role: ${user?.role.apiValue ?? 'Unknown'}'),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: controller.logout,
              child: const Text('Sign out'),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Version ${controller.appVersion}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, this.theme, this.scheme);

  final String text;
  final ThemeData theme;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
