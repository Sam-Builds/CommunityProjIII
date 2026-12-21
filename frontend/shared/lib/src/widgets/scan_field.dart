import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../l10n/generated/app_localizations.dart';

/// Auto-focused input that accepts both USB barcode scanner bursts (Enter-terminated)
/// and manual typed SKU/barcode/name searches.
class ScanField extends StatefulWidget {
  const ScanField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.autofocus = true,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<ScanField> createState() => _ScanFieldState();
}

class _ScanFieldState extends State<ScanField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();
  late final bool _ownsController = widget.controller == null;

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: (value) {
        setState(() {});
        widget.onChanged?.call(value);
      },
      onSubmitted: (value) {
        final trimmed = value.trim();
        if (trimmed.isNotEmpty) {
          widget.onSubmitted?.call(trimmed);
        }
      },
      decoration: InputDecoration(
        hintText: widget.hintText ??
            AppLocalizations.of(context)?.scanFieldHint ??
            'Scan barcode or type SKU / product name',
        prefixIcon: const Icon(Symbols.barcode_scanner, size: 24),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _controller.clear();
                  setState(() {});
                  widget.onChanged?.call('');
                },
                tooltip: AppLocalizations.of(context)?.commonClear ?? 'Clear',
                icon: const Icon(Symbols.close, size: 24),
              ),
      ),
    );
  }
}
