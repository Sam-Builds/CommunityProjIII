import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';
import '../widgets/kiosk_top_bar.dart';

class ShiftScreen extends StatefulWidget {
  const ShiftScreen({
    super.key,
    required this.controller,
    required this.onBackToSale,
  });

  final KioskController controller;
  final VoidCallback onBackToSale;

  @override
  State<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends State<ShiftScreen> {
  final _startingCashController = TextEditingController(text: '2000');
  final _countedCashController = TextEditingController();

  static const _denominationsRupees = [500, 200, 100, 50, 20, 10];

  @override
  void dispose() {
    _startingCashController.dispose();
    _countedCashController.dispose();
    super.dispose();
  }

  int _parseRupeesToPaise(String raw) {
    final cleaned = raw.replaceAll('₹', '').replaceAll(',', '').trim();
    final rupees = int.tryParse(cleaned) ?? 0;
    return rupees < 0 ? 0 : rupees * 100;
  }

  void _addDenomination(int rupees) {
    final currentRupees = int.tryParse(
          _startingCashController.text.replaceAll(',', '').trim(),
        ) ??
        0;
    _startingCashController.text = '${currentRupees + rupees}';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shift = widget.controller.shift;
    final countedPaise = _parseRupeesToPaise(_countedCashController.text);
    final diffPaise = shift.differencePaise(countedPaise);

    return Scaffold(
      body: Column(
        children: [
          KioskTopBar(
            controller: widget.controller,
            breadcrumb: 'Shift',
            onBack: shift.isOpen ? widget.onBackToSale : null,
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    alignment: WrapAlignment.center,
                    children: [
                      SizedBox(
                        width: 440,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Open shift',
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Count the cash in the drawer before the first sale.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Starting cash',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _startingCashController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    prefixText: '₹',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final denom in _denominationsRupees)
                                      ActionChip(
                                        label: Text('+₹$denom'),
                                        backgroundColor: scheme.primaryContainer,
                                        labelStyle: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          color: scheme.onPrimaryContainer,
                                        ),
                                        side: BorderSide.none,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        onPressed: () =>
                                            _addDenomination(denom),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    style: ShopPosButtonStyles.kiosk(scheme),
                                    onPressed: shift.isOpen
                                        ? null
                                        : () {
                                            final startPaise =
                                                _parseRupeesToPaise(
                                              _startingCashController.text,
                                            );
                                            widget.controller
                                                .openShift(startPaise);
                                            widget.onBackToSale();
                                          },
                                    child: Text(
                                      shift.isOpen
                                          ? 'Shift already open'
                                          : 'Open shift',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 440,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Close shift',
                                  style: theme.textTheme.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  shift.isOpen
                                      ? 'Opened by ${shift.openedBy ?? 'Cashier'}'
                                      : 'No shift currently open',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Expected cash',
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                    Text(
                                      MoneyFormatter.formatPaise(
                                        shift.expectedCashPaise,
                                      ),
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Counted cash',
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _countedCashController,
                                  enabled: shift.isOpen,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    prefixText: '₹',
                                    hintText: '0',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: diffPaise != 0 && shift.isOpen
                                        ? scheme.errorContainer
                                        : scheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Difference',
                                        style:
                                            theme.textTheme.bodyMedium?.copyWith(
                                          color: diffPaise != 0 && shift.isOpen
                                              ? scheme.error
                                              : scheme.onSurface,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      Text(
                                        MoneyFormatter.formatPaise(
                                          shift.isOpen ? diffPaise : 0,
                                        ),
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: diffPaise != 0 && shift.isOpen
                                              ? scheme.error
                                              : scheme.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    style: ShopPosButtonStyles.kiosk(scheme),
                                    onPressed: !shift.isOpen
                                        ? null
                                        : () {
                                            widget.controller.closeShift();
                                          },
                                    child: const Text('Close shift'),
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
            ),
          ),
        ],
      ),
    );
  }
}
