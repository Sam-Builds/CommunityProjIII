import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';

class DiscountDialog extends StatefulWidget {
  const DiscountDialog({
    super.key,
    required this.subtotalPaise,
    this.initialDiscount,
    this.onVerifyManagerPin,
  });

  final int subtotalPaise;
  final DiscountConfig? initialDiscount;
  final Future<bool> Function(String pin)? onVerifyManagerPin;

  static Future<DiscountConfig?> show(
    BuildContext context, {
    required int subtotalPaise,
    DiscountConfig? initialDiscount,
    Future<bool> Function(String pin)? onVerifyManagerPin,
  }) {
    return showDialog<DiscountConfig?>(
      context: context,
      builder: (_) => DiscountDialog(
        subtotalPaise: subtotalPaise,
        initialDiscount: initialDiscount,
        onVerifyManagerPin: onVerifyManagerPin,
      ),
    );
  }

  @override
  State<DiscountDialog> createState() => _DiscountDialogState();
}

class _DiscountDialogState extends State<DiscountDialog> {
  late DiscountMode _mode = widget.initialDiscount?.mode ?? DiscountMode.percent;
  late final TextEditingController _valueController = TextEditingController(
    text: widget.initialDiscount != null
        ? (_mode == DiscountMode.percent
            ? '${widget.initialDiscount!.value}'
            : '${widget.initialDiscount!.value ~/ 100}')
        : '10',
  );
  late final TextEditingController _reasonController = TextEditingController(
    text: widget.initialDiscount?.reason ?? '',
  );
  final TextEditingController _pinController = TextEditingController();
  bool _verifying = false;
  String? _error;

  @override
  void dispose() {
    _valueController.dispose();
    _reasonController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  int get _parsedValue {
    final raw = int.tryParse(_valueController.text.trim()) ?? 0;
    if (raw < 0) return 0;
    return _mode == DiscountMode.percent ? raw.clamp(0, 100) : raw * 100;
  }

  bool get _needsPin => DiscountConfig.requiresManagerPin(
        mode: _mode,
        value: _parsedValue,
        subtotalPaise: widget.subtotalPaise,
      );

  Future<void> _apply() async {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      setState(() => _error = 'Please enter a discount reason.');
      return;
    }

    final pin = _pinController.text.trim();
    if (_needsPin) {
      if (pin.length < 4) {
        setState(() => _error = 'Manager PIN (4 digits) is required above 10%.');
        return;
      }

      if (widget.onVerifyManagerPin != null) {
        setState(() {
          _verifying = true;
          _error = null;
        });
        final ok = await widget.onVerifyManagerPin!(pin);
        if (!mounted) return;
        if (!ok) {
          _pinController.clear();
          setState(() {
            _verifying = false;
            _error = 'Incorrect manager PIN.';
          });
          return;
        }
      }
    }

    Navigator.of(context).pop(
      DiscountConfig(
        mode: _mode,
        value: _parsedValue,
        reason: reason,
        managerPin: _needsPin ? pin : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Apply discount', style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Subtotal: ${MoneyFormatter.formatPaise(widget.subtotalPaise)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CategoryChip(
                      label: 'Percent',
                      selected: _mode == DiscountMode.percent,
                      onSelected: () => setState(() {
                        _mode = DiscountMode.percent;
                        _valueController.text = '10';
                        _error = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                    CategoryChip(
                      label: 'Amount',
                      selected: _mode == DiscountMode.amount,
                      onSelected: () => setState(() {
                        _mode = DiscountMode.amount;
                        _valueController.text = '0';
                        _error = null;
                      }),
                    ),
                  ],
                ),
                if (_mode == DiscountMode.percent) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final pct in [5, 10, 15]) ...[
                        if (pct != 5) const SizedBox(width: 8),
                        ActionChip(
                          label: Text('$pct%'),
                          backgroundColor: scheme.primaryContainer,
                          labelStyle: theme.textTheme.labelLarge?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onPressed: () {
                            _valueController.text = '$pct';
                            setState(() => _error = null);
                          },
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                Text('Discount value', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 6),
                TextField(
                  controller: _valueController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    prefixText: _mode == DiscountMode.amount ? '₹' : null,
                    suffixText: _mode == DiscountMode.percent ? '%' : null,
                  ),
                  onChanged: (_) => setState(() => _error = null),
                ),
                const SizedBox(height: 16),
                Text('Reason', style: theme.textTheme.bodyMedium),
                const SizedBox(height: 6),
                TextField(
                  controller: _reasonController,
                  decoration: const InputDecoration(
                    hintText: 'Loyalty customer',
                  ),
                ),
                if (_needsPin) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: extra.warningContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manager PIN needed above 10%',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: extra.warning,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Ask a manager to enter their PIN',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: extra.warning,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    decoration: const InputDecoration(
                      hintText: 'Manager 4-digit PIN',
                      counterText: '',
                    ),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: ShopPosButtonStyles.kiosk(scheme),
                        onPressed: _verifying ? null : _apply,
                        child: Text(_verifying ? 'Verifying...' : 'Apply discount'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
