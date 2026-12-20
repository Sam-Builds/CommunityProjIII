import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:shared/shared.dart';
import '../state/mobile_controller.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({
    super.key,
    required this.controller,
    required this.onClose,
    required this.onFoundProduct,
    required this.onSearchFallback,
    this.scannerBuilder,
  });

  final MobileController controller;
  final VoidCallback onClose;
  final ValueChanged<Product> onFoundProduct;
  final ValueChanged<String> onSearchFallback;

  /// Optional override for widget tests where native camera preview isn't available.
  final Widget Function(ValueChanged<String> onBarcode)? scannerBuilder;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  MobileScannerController? _scannerController;
  bool _torchOn = false;
  bool _notFound = false;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    if (widget.scannerBuilder == null) {
      _scannerController = MobileScannerController();
    }
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _handleCode(String code) async {
    if (!widget.controller.shouldProcessBarcode(code)) return;

    final product = await widget.controller.lookupBarcode(code);
    if (!mounted) return;

    if (product != null) {
      setState(() => _notFound = false);
      widget.onFoundProduct(product);
    } else {
      setState(() {
        _notFound = true;
        _lastQuery = code;
      });
    }
  }

  Future<void> _enterSkuManually() async {
    final skuCtrl = TextEditingController();
    final entered = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter SKU or barcode'),
        content: TextField(
          controller: skuCtrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. 884021'),
          onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(skuCtrl.text.trim()),
            child: const Text('Look up'),
          ),
        ],
      ),
    );
    if (entered != null && entered.isNotEmpty) {
      await _handleCode(entered);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final extra = context.shopColors;
    final lastScan = widget.controller.recentScans.isNotEmpty
        ? widget.controller.recentScans.first
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: widget.onClose,
          tooltip: 'Back',
          icon: const Icon(Symbols.close, size: 24),
        ),
        title: const Text('Scan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 280,
              color: extra.sidebar,
              child: widget.scannerBuilder != null
                  ? widget.scannerBuilder!(_handleCode)
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        MobileScanner(
                          controller: _scannerController,
                          onDetect: (capture) {
                            for (final barcode in capture.barcodes) {
                              final raw = barcode.rawValue;
                              if (raw != null && raw.isNotEmpty) {
                                _handleCode(raw);
                                break;
                              }
                            }
                          },
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Point the camera at a barcode',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  await _scannerController?.toggleTorch();
                  if (mounted) {
                    setState(() => _torchOn = !_torchOn);
                  }
                },
                icon: Icon(
                  _torchOn ? Symbols.flashlight_off : Symbols.flashlight_on,
                  size: 20,
                ),
                label: Text(_torchOn ? 'Torch off' : 'Torch on'),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: _enterSkuManually,
                child: const Text('Enter SKU'),
              ),
            ],
          ),
          if (_notFound) ...[
            const SizedBox(height: 16),
            Card(
              color: scheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Not found',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'No product matched "$_lastQuery".',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () => widget.onSearchFallback(_lastQuery),
                      child: const Text('Search by SKU or name'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (lastScan != null) ...[
            const SizedBox(height: 20),
            Text(
              'Last scan',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => widget.onFoundProduct(lastScan),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(lastScan.name, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        lastScan.sellPricePaise != null
                            ? 'SKU ${lastScan.sku} · ${MoneyFormatter.formatPaise(lastScan.sellPricePaise!)}'
                            : 'SKU ${lastScan.sku}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      StatusChip(status: lastScan.status),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
