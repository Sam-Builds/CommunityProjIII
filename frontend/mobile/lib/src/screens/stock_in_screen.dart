import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';
import '../widgets/offline_banner.dart';

class StockInScreen extends StatefulWidget {
  const StockInScreen({
    super.key,
    required this.controller,
    required this.product,
    required this.onBack,
  });

  final MobileController controller;
  final Product product;
  final VoidCallback onBack;

  @override
  State<StockInScreen> createState() => _StockInScreenState();
}

class _StockInScreenState extends State<StockInScreen> {
  int _quantity = 10;
  StockMovementReason _reason = StockMovementReason.stockIn;
  final _noteCtrl = TextEditingController();
  bool _saving = false;
  int? _newBalance;
  String? _error;

  static const _acceptedReasons = [
    StockMovementReason.stockIn,
    StockMovementReason.adjustment,
    StockMovementReason.refundReturn,
  ];

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  String _reasonLabel(StockMovementReason r) => switch (r) {
        StockMovementReason.stockIn => 'Received from supplier',
        StockMovementReason.adjustment => 'Stock count adjustment',
        StockMovementReason.refundReturn => 'Customer return',
        _ => r.apiValue,
      };

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final movement = await widget.controller.saveStockIn(
        productId: widget.product.id,
        quantity: _quantity,
        reason: _reason,
        note: _noteCtrl.text,
      );
      if (mounted) {
        setState(() => _newBalance = movement.balanceAfter);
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
    final isOffline = widget.controller.isOffline;
    final currentStock = _newBalance ?? widget.product.stockQuantity;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onBack,
          tooltip: 'Back',
          icon: const Icon(Symbols.arrow_back, size: 24),
        ),
        title: const Text('Stock in'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OfflineBanner(controller: widget.controller),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.product.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '$currentStock in stock now',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Quantity', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(56, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _quantity <= 1
                      ? null
                      : () => setState(() => _quantity -= 1),
                  child: const Icon(Symbols.remove, size: 24),
                ),
                SizedBox(
                  width: 96,
                  child: Text(
                    '$_quantity',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(56, 56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => setState(() => _quantity += 1),
                  child: const Icon(Symbols.add, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Reason', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 6),
            DropdownButtonFormField<StockMovementReason>(
              isExpanded: true,
              initialValue: _reason,
              items: [
                for (final r in _acceptedReasons)
                  DropdownMenuItem(value: r, child: Text(_reasonLabel(r))),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _reason = v);
              },
            ),
            const SizedBox(height: 16),
            Text('Note (optional)', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 6),
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(hintText: 'Add a note'),
            ),
            if (_newBalance != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: extra.successContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Saved! New stock count: $_newBalance',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: extra.success,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            if (_error != null || isOffline) ...[
              const SizedBox(height: 12),
              Text(
                _error ??
                    'No connection. Stock changes need to be saved when you are back online.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.error,
                ),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: (_saving || isOffline) ? null : _save,
                child: Text(_saving ? 'Saving...' : 'Save stock in'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
