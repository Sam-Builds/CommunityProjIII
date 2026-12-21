import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';
import '../widgets/kiosk_top_bar.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({
    super.key,
    required this.controller,
    this.localeController,
    required this.onBackToSale,
    required this.onSaleCompleted,
  });

  final KioskController controller;
  final LocaleController? localeController;
  final VoidCallback onBackToSale;
  final ValueChanged<Sale> onSaleCompleted;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  KioskPaymentOption _selected = KioskPaymentOption.cash;
  late final TextEditingController _tenderedController = TextEditingController(
    text: '${(widget.controller.totalDuePaise / 100).ceil()}',
  );
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _tenderedController.dispose();
    super.dispose();
  }

  int get _tenderedPaise {
    if (_selected != KioskPaymentOption.cash) {
      return widget.controller.totalDuePaise;
    }
    final cleaned = _tenderedController.text.replaceAll(',', '').trim();
    final rupees = double.tryParse(cleaned) ?? 0;
    return (rupees * 100).round();
  }

  Future<void> _completeSale() async {
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final sale = await widget.controller.completeSale(
        paymentOption: _selected,
        amountTenderedPaise: _tenderedPaise,
      );
      if (mounted) {
        widget.onSaleCompleted(sale);
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = ApiErrorLocalizer.localize(context.l10n, e));
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    final ctrl = widget.controller;
    final totalDue = ctrl.totalDuePaise;
    final changeDue =
        KioskController.calculateChangeDuePaise(totalDue, _tenderedPaise);
    final canComplete = !_submitting &&
        ctrl.isConnected &&
        ctrl.shift.isOpen &&
        (_selected != KioskPaymentOption.cash || _tenderedPaise >= totalDue);

    return Scaffold(
      body: Column(
        children: [
          KioskTopBar(
            controller: ctrl,
            localeController: widget.localeController,
            breadcrumb: l10n.kioskPaymentTitle,
            onBack: widget.onBackToSale,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.kioskHowPaying,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 3.4,
                          children: [
                            _PaymentTile(
                              label: l10n.paymentCash,
                              icon: Symbols.payments,
                              selected: _selected == KioskPaymentOption.cash,
                              onTap: () => setState(
                                () => _selected = KioskPaymentOption.cash,
                              ),
                            ),
                            _PaymentTile(
                              label: l10n.paymentCard,
                              icon: Symbols.credit_card,
                              selected: _selected == KioskPaymentOption.card,
                              onTap: () => setState(
                                () => _selected = KioskPaymentOption.card,
                              ),
                            ),
                            _PaymentTile(
                              label: l10n.paymentUpi,
                              icon: Symbols.qr_code_2,
                              selected: _selected == KioskPaymentOption.upi,
                              onTap: () => setState(
                                () => _selected = KioskPaymentOption.upi,
                              ),
                            ),
                            _PaymentTile(
                              label: l10n.paymentOther,
                              icon: Symbols.more_horiz,
                              selected: _selected == KioskPaymentOption.other,
                              onTap: () => setState(
                                () => _selected = KioskPaymentOption.other,
                              ),
                            ),
                          ],
                        ),
                        if (_selected == KioskPaymentOption.cash) ...[
                          const SizedBox(height: 20),
                          Text(
                            l10n.kioskAmountTendered,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ActionChip(
                                label: Text(l10n.kioskExact),
                                backgroundColor: scheme.primaryContainer,
                                labelStyle: theme.textTheme.labelLarge
                                    ?.copyWith(color: scheme.onPrimaryContainer),
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                onPressed: () {
                                  final exactRupees = totalDue % 100 == 0
                                      ? '${totalDue ~/ 100}'
                                      : (totalDue / 100).toStringAsFixed(2);
                                  _tenderedController.text = exactRupees;
                                  setState(() {});
                                },
                              ),
                              for (final amount in [500, 1000, 2000])
                                ActionChip(
                                  label: Text('₹$amount'),
                                  backgroundColor: scheme.primaryContainer,
                                  labelStyle: theme.textTheme.labelLarge
                                      ?.copyWith(
                                          color: scheme.onPrimaryContainer),
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  onPressed: () {
                                    _tenderedController.text = '$amount';
                                    setState(() {});
                                  },
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  SizedBox(
                    width: 380,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.kioskAmountDue,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              MoneyFormatter.formatPaise(totalDue),
                              style: theme.textTheme.headlineMedium,
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Divider(),
                            ),
                            if (_selected == KioskPaymentOption.cash) ...[
                              Text(
                                l10n.kioskTendered,
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _tenderedController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  prefixText: '₹',
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.kioskChangeDue,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                MoneyFormatter.formatPaise(changeDue),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: scheme.primary,
                                ),
                              ),
                            ],
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                _error!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.error,
                                ),
                              ),
                            ],
                            const Spacer(),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                style: ShopPosButtonStyles.kiosk(scheme),
                                onPressed: canComplete ? _completeSale : null,
                                child: Text(
                                  _submitting
                                      ? l10n.kioskCompleting
                                      : l10n.kioskCompleteSale,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outline,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 24,
                color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  color:
                      selected ? scheme.onPrimaryContainer : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
