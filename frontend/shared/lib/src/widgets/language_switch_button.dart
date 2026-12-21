import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/locale_controller.dart';

/// Visible "English / ಕನ್ನಡ" language switch button for headers, login, and PIN screens.
class LanguageSwitchButton extends StatelessWidget {
  const LanguageSwitchButton({
    super.key,
    required this.controller,
    this.foregroundColor,
    this.borderColor,
    this.backgroundColor,
    this.compact = false,
  });

  final LocaleController controller;
  final Color? foregroundColor;
  final Color? borderColor;
  final Color? backgroundColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = foregroundColor ?? scheme.onSurface;
    final border = borderColor ?? scheme.outline;
    final isKannada = controller.isKannada;

    return Semantics(
      button: true,
      label: 'English / ಕನ್ನಡ',
      child: OutlinedButton(
        onPressed: controller.toggle,
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          backgroundColor: backgroundColor,
          side: BorderSide(color: border),
          minimumSize: const Size(0, 40),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: 8,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Symbols.translate, size: 18, color: fg),
            const SizedBox(width: 6),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'English',
                    style: TextStyle(
                      fontWeight: isKannada ? FontWeight.w400 : FontWeight.w700,
                      color: isKannada ? fg.withValues(alpha: 0.72) : fg,
                    ),
                  ),
                  TextSpan(
                    text: ' / ',
                    style: TextStyle(color: fg.withValues(alpha: 0.6)),
                  ),
                  TextSpan(
                    text: 'ಕನ್ನಡ',
                    style: TextStyle(
                      fontWeight: isKannada ? FontWeight.w700 : FontWeight.w400,
                      color: isKannada ? fg : fg.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
              softWrap: false,
            ),
          ],
        ),
      ),
    );
  }
}
