import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/web_portal_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final WebPortalController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _shopNameCtrl =
      TextEditingController(text: widget.controller.settings.shopName);
  late final TextEditingController _addressCtrl =
      TextEditingController(text: widget.controller.settings.address);
  late final TextEditingController _taxCtrl = TextEditingController(
    text: '${widget.controller.settings.taxRatePercent.toInt()}',
  );
  late final TextEditingController _footerCtrl =
      TextEditingController(text: widget.controller.settings.receiptFooter);
  late final TextEditingController _thresholdCtrl = TextEditingController(
    text: '${widget.controller.settings.defaultLowStockThreshold}',
  );
  late final TextEditingController _idleLockCtrl = TextEditingController(
    text: '${widget.controller.settings.idleLockMinutes}',
  );

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _addressCtrl.dispose();
    _taxCtrl.dispose();
    _footerCtrl.dispose();
    _thresholdCtrl.dispose();
    _idleLockCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.controller.saveSettings(
        widget.controller.settings.copyWith(
          shopName: _shopNameCtrl.text.trim().isEmpty
              ? 'Main store'
              : _shopNameCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
          taxRatePercent: double.tryParse(_taxCtrl.text.trim()) ?? 5,
          receiptFooter: _footerCtrl.text.trim(),
          defaultLowStockThreshold:
              int.tryParse(_thresholdCtrl.text.trim()) ?? 10,
          idleLockMinutes:
              (int.tryParse(_idleLockCtrl.text.trim()) ?? 5).clamp(1, 60),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved.')),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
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
                  Text('Settings', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Shop details, receipts and defaults',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving...' : 'Save changes'),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Could not save settings: $_error',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Shop profile',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _shopNameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Shop name',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _addressCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Address',
                                hintText: 'Enter the shop address',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: 'Currency',
                                hintText:
                                    '₹ Indian rupee (${widget.controller.settings.currencyCode})',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _taxCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Tax rate (%)',
                                suffixText: '%',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Receipts',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _footerCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Receipt footer',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Inventory & kiosk defaults',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _thresholdCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Default low-stock threshold',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _idleLockCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Kiosk idle lock (minutes)',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Devices',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            _DeviceRow(
                              name: 'Counter 1 kiosk',
                              detail: 'Windows · last seen now',
                              badgeColor: extra.successContainer,
                              badgeTextColor: extra.success,
                            ),
                            const Divider(),
                            _DeviceRow(
                              name: 'USB barcode scanner',
                              detail: 'Works as a keyboard · no setup',
                              badgeColor: extra.successContainer,
                              badgeTextColor: extra.success,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.name,
    required this.detail,
    required this.badgeColor,
    required this.badgeTextColor,
  });

  final String name;
  final String detail;
  final Color badgeColor;
  final Color badgeTextColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.titleMedium),
                Text(
                  detail,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Connected',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: badgeTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
