import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';

class MobileSettingsScreen extends StatelessWidget {
  const MobileSettingsScreen({
    super.key,
    required this.controller,
    this.localeController,
  });

  final MobileController controller;
  final LocaleController? localeController;

  Future<void> _editServerUrl(BuildContext context) async {
    final l10n = context.l10n;
    final urlCtrl = TextEditingController(text: controller.serverUrl);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.mobileServerAddress),
        content: TextField(
          controller: urlCtrl,
          decoration: const InputDecoration(hintText: 'http://10.0.2.2:5000'),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () async {
              await controller.setServerUrl(urlCtrl.text);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final user = controller.session?.user;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.commonSettings)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (localeController != null) ...[
            _SectionLabel(l10n.languageSwitchLabel, theme, scheme),
            Card(
              child: ListTile(
                title: Text(
                  localeController!.isKannada
                      ? l10n.languageKannada
                      : l10n.languageEnglish,
                  style: theme.textTheme.titleMedium,
                ),
                trailing: LanguageSwitchButton(
                  controller: localeController!,
                  compact: true,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          _SectionLabel(l10n.mobileServer, theme, scheme),
          Card(
            child: ListTile(
              title: Text(controller.serverUrl, style: theme.textTheme.titleMedium),
              subtitle: Text(
                controller.isOffline ? l10n.commonOffline : l10n.commonConnected,
              ),
              onTap: () => _editServerUrl(context),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel(l10n.mobileScanner, theme, scheme),
          Card(
            child: ListTile(
              title: Text(l10n.mobilePhoneCamera, style: theme.textTheme.titleMedium),
              subtitle: Text(l10n.mobileDefault),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: Text(
                l10n.mobileBluetoothScanner,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(l10n.mobileNotPaired),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel(l10n.navInventory, theme, scheme),
          Card(
            child: ListTile(
              title: Text(
                l10n.webLowStockThreshold,
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                l10n.mobileDefaultThresholdUnits(
                  controller.settings.defaultLowStockThreshold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionLabel(l10n.mobileAccount, theme, scheme),
          Card(
            child: ListTile(
              title: Text(
                l10n.mobileSignedInAs(user?.displayName ?? ''),
                style: theme.textTheme.titleMedium,
              ),
              subtitle: Text(
                l10n.mobileRoleLabel(
                  user != null ? user.role.localizedLabel(l10n) : '',
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: controller.logout,
              child: Text(l10n.commonSignOut),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              l10n.mobileVersion(controller.appVersion),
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
