import 'package:flutter/material.dart';
import '../state/kiosk_controller.dart';
import '../widgets/kiosk_top_bar.dart';

class KioskSettingsScreen extends StatelessWidget {
  const KioskSettingsScreen({
    super.key,
    required this.controller,
    required this.onBack,
  });

  final KioskController controller;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Column(
        children: [
          KioskTopBar(
            controller: controller,
            breadcrumb: 'Settings',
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
                        Text('Kiosk settings', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 16),
                        Text(
                          'Idle PIN lock timeout',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final mins in [1, 5, 10, 15])
                              ChoiceChip(
                                label: Text('$mins min'),
                                selected: controller.idleTimeoutMinutes == mins,
                                onSelected: (_) =>
                                    controller.setIdleTimeoutMinutes(mins),
                              ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Server connection'),
                          subtitle: Text(
                            controller.isConnected ? 'Connected' : 'Offline',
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
