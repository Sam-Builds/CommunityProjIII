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
          SnackBar(content: Text(context.l10n.webSettingsSaved)),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = ApiErrorLocalizer.localize(context.l10n, e));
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
                  Text(l10n.navSettings, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.webSettingsSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(
                  _saving ? l10n.webSavingChanges : l10n.webSaveChanges,
                ),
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
                l10n.webCouldNotSaveSettings(_error!),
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
                              l10n.webShopProfile,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _shopNameCtrl,
                              decoration: InputDecoration(
                                labelText: l10n.webShopName,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _addressCtrl,
                              decoration: InputDecoration(
                                labelText: l10n.webAddress,
                                hintText: l10n.webAddressHint,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              enabled: false,
                              decoration: InputDecoration(
                                labelText: l10n.webCurrency,
                                hintText: l10n.webCurrencyValue(
                                  widget.controller.settings.currencyCode,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _taxCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.webTaxRatePercent,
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
                              l10n.webReceipts,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _footerCtrl,
                              decoration: InputDecoration(
                                labelText: l10n.webReceiptFooter,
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
                              l10n.webInventoryKioskDefaults,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _thresholdCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.webLowStockThreshold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _idleLockCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.webKioskIdleLockMinutes,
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
                              l10n.webDevices,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            _DeviceRow(
                              name: l10n.webCounter1Kiosk,
                              detail: l10n.webCounter1KioskDetail,
                              statusLabel: l10n.commonConnected,
                              badgeColor: extra.successContainer,
                              badgeTextColor: extra.success,
                            ),
                            const Divider(),
                            _DeviceRow(
                              name: l10n.webUsbScanner,
                              detail: l10n.webUsbScannerDetail,
                              statusLabel: l10n.commonConnected,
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
    required this.statusLabel,
    required this.badgeColor,
    required this.badgeTextColor,
  });

  final String name;
  final String detail;
  final String statusLabel;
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
              statusLabel,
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
