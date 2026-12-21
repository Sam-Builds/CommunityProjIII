import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/kiosk_controller.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({
    super.key,
    required this.controller,
    this.localeController,
  });

  final KioskController controller;
  final LocaleController? localeController;

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _pin = '';
  bool _verifying = false;
  String? _error;

  Future<void> _onDigit(String digit) async {
    if (_verifying || _pin.length >= 4) return;
    setState(() {
      _pin += digit;
      _error = null;
    });

    if (_pin.length == 4) {
      setState(() => _verifying = true);
      final ok = await widget.controller.unlockWithPin(_pin);
      if (!mounted) return;
      if (!ok) {
        setState(() {
          _pin = '';
          _verifying = false;
          _error = context.l10n.kioskIncorrectPin;
        });
      }
    }
  }

  void _onBackspace() {
    if (_verifying || _pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final l10n = context.l10n;
    final userName =
        widget.controller.session?.user.displayName ?? l10n.roleCashier;

    return Scaffold(
      backgroundColor: extra.sidebar,
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.appTitle, style: theme.textTheme.headlineMedium),
                        const SizedBox(height: 6),
                        Text(l10n.kioskEnterYourPin, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.controller.counterLabel} · $userName',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) {
                        final filled = index < _pin.length;
                        return Container(
                          width: 14,
                          height: 14,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: filled ? scheme.primary : Colors.transparent,
                            border: Border.all(
                              color: filled ? scheme.primary : scheme.outline,
                              width: 1.5,
                            ),
                          ),
                        );
                      }),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _buildKeypadRow(['1', '2', '3'], scheme, theme),
                    const SizedBox(height: 10),
                    _buildKeypadRow(['4', '5', '6'], scheme, theme),
                    const SizedBox(height: 10),
                    _buildKeypadRow(['7', '8', '9'], scheme, theme),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 84, height: 56),
                        const SizedBox(width: 10),
                        _KeypadButton(
                          label: '0',
                          onTap: () => _onDigit('0'),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 84,
                          height: 56,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: _onBackspace,
                            child: const Icon(Symbols.backspace, size: 24),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      onPressed: widget.controller.signOut,
                      child: Text(l10n.commonSignOut),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      if (widget.localeController != null)
        Positioned(
          top: 20,
          right: 24,
          child: LanguageSwitchButton(
            controller: widget.localeController!,
            foregroundColor: extra.onSidebar,
            borderColor: extra.onSidebar.withValues(alpha: 0.35),
            backgroundColor: extra.sidebarActive,
          ),
        ),
    ],
  ),
);
  }

  Widget _buildKeypadRow(
    List<String> digits,
    ColorScheme scheme,
    ThemeData theme,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < digits.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          _KeypadButton(
            label: digits[i],
            onTap: () => _onDigit(digits[i]),
          ),
        ],
      ],
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 56,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
