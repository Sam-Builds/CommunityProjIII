import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';
import '../widgets/kiosk_top_bar.dart';

class KioskSettingsScreen extends StatelessWidget {
  const KioskSettingsScreen({
    super.key,
    required this.controller,
    this.localeController,
    required this.onBack,
  });

  final KioskController controller;
  final LocaleController? localeController;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      body: Column(
        children: [
          KioskTopBar(
            controller: controller,
            localeController: localeController,
            breadcrumb: l10n.commonSettings,
            onBack: onBack,
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.kioskSettingsTitle, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 16),
                        Text(
                          l10n.kioskIdleTimeoutTitle,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final mins in [1, 5, 10, 15])
                              ChoiceChip(
                                label: Text(l10n.kioskMinutes(mins)),
                                selected: controller.idleTimeoutMinutes == mins,
                                onSelected: (_) =>
                                    controller.setIdleTimeoutMinutes(mins),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.kioskServerConnection),
                          subtitle: Text(
                            controller.isConnected
                                ? l10n.commonConnected
                                : l10n.commonOffline,
                          ),
                          value: controller.isConnected,
                          onChanged: controller.setConnected,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
