import 'package:flutter/foundation.dart';
import 'package:shared/shared.dart';

enum DiscountMode { percent, amount }

enum KioskPaymentOption {
  cash('Cash'),
  card('Card'),
  upi('UPI'),
  other('Other');

  const KioskPaymentOption(this.label);
  final String label;

  PaymentMethod toApiPaymentMethod() => switch (this) {
        KioskPaymentOption.cash => PaymentMethod.cash,
        KioskPaymentOption.card => PaymentMethod.card,
        KioskPaymentOption.upi => PaymentMethod.upi,
        KioskPaymentOption.other => PaymentMethod.other,
      };
}

enum AddToCartOutcome { added, needsStockOverride }

class KioskCartLine {
  const KioskCartLine({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  int get unitPricePaise => product.sellPricePaise ?? 0;
  int get subtotalPaise => unitPricePaise * quantity;

  /// Per-line tax rounded half-away-from-zero in integer paise.
  int get taxAmountPaise =>
      ((subtotalPaise * product.taxRatePercent) / 100.0).round();

  int get lineTotalPaise => subtotalPaise + taxAmountPaise;

  KioskCartLine copyWith({int? quantity}) => KioskCartLine(
        product: product,
        quantity: quantity ?? this.quantity,
      );

  SaleItem toSaleItem() => SaleItem(
        id: 0,
        productId: product.id,
        productName: product.name,
        quantity: quantity,
        unitPricePaise: unitPricePaise,
        taxRatePercent: product.taxRatePercent,
        taxAmountPaise: taxAmountPaise,
        lineTotalPaise: lineTotalPaise,
      );
}

class DiscountConfig {
  const DiscountConfig({
    required this.mode,
    required this.value,
    required this.reason,
    this.managerPin,
  });

  final DiscountMode mode;
  /// Percent (0–100) when [mode] is [DiscountMode.percent], or paise when [DiscountMode.amount].
  final int value;
  final String reason;
  final String? managerPin;

  int computeDiscountPaise(int subtotalPaise) {
    if (subtotalPaise <= 0 || value <= 0) return 0;
    final raw = mode == DiscountMode.percent
        ? ((subtotalPaise * value) / 100.0).round()
        : value;
    return raw.clamp(0, subtotalPaise);
  }

  static bool requiresManagerPin({
    required DiscountMode mode,
    required int value,
    required int subtotalPaise,
  }) {
    if (mode == DiscountMode.percent) {
      return value > 10;
    }
    if (subtotalPaise <= 0) return false;
    return value * 100 > subtotalPaise * 10;
  }
}

class HeldSale {
  const HeldSale({
    required this.id,
    required this.heldAt,
    required this.note,
    required this.lines,
    this.discount,
  });

  final String id;
  final DateTime heldAt;
  final String note;
  final List<KioskCartLine> lines;
  final DiscountConfig? discount;

  int get itemCount => lines.fold(0, (sum, l) => sum + l.quantity);
  int get totalPaise => lines.fold(0, (sum, l) => sum + l.lineTotalPaise);
}

class ShiftState {
  const ShiftState({
    this.isOpen = false,
    this.openedAt,
    this.openedBy,
    this.startingCashPaise = 0,
    this.cashSalesPaise = 0,
  });

  final bool isOpen;
  final DateTime? openedAt;
  final String? openedBy;
  final int startingCashPaise;
  final int cashSalesPaise;

  int get expectedCashPaise => startingCashPaise + cashSalesPaise;

  int differencePaise(int countedCashPaise) =>
      countedCashPaise - expectedCashPaise;
}

class KioskController extends ChangeNotifier {
  KioskController({
    required this.apiClient,
    required this.capabilities,
    this.counterLabel = 'Counter 1',
    bool initialConnected = true,
    Future<bool> Function(String pin)? managerPinVerifier,
  })  : _isConnected = initialConnected,
        _managerPinVerifier = managerPinVerifier;

  final ApiClient apiClient;
  final PlatformCapabilities capabilities;
  final String counterLabel;
  final Future<bool> Function(String pin)? _managerPinVerifier;

  Session? _session;
  List<Product> _catalog = const [];
  final List<KioskCartLine> _cart = [];
  DiscountConfig? _discount;
  final List<HeldSale> _heldSales = [];
  ShiftState _shift = const ShiftState();
  Sale? _lastReceipt;
  bool _isConnected;
  bool _isPinLocked = false;
  int _idleTimeoutMinutes = 5;
  int _heldCounter = 0;

  Session? get session => _session;
  List<Product> get catalog => _catalog;
  List<KioskCartLine> get cart => List.unmodifiable(_cart);
  DiscountConfig? get discount => _discount;
  List<HeldSale> get heldSales => List.unmodifiable(_heldSales);
  ShiftState get shift => _shift;
  Sale? get lastReceipt => _lastReceipt;
  bool get isConnected => _isConnected;
  bool get isPinLocked => _isPinLocked;
  int get idleTimeoutMinutes => _idleTimeoutMinutes;

  bool get isAdmin => _session?.role == UserRole.admin;
  bool get isStockKeeper => _session?.role == UserRole.stockKeeper;

  int get totalItemCount => _cart.fold(0, (sum, l) => sum + l.quantity);
  int get subtotalPaise => _cart.fold(0, (sum, l) => sum + l.subtotalPaise);
  int get taxTotalPaise => _cart.fold(0, (sum, l) => sum + l.taxAmountPaise);
  int get discountPaise => _discount?.computeDiscountPaise(subtotalPaise) ?? 0;

  int get totalDuePaise {
    final total = subtotalPaise + taxTotalPaise - discountPaise;
    return total < 0 ? 0 : total;
  }

  static int calculateChangeDuePaise(int totalDuePaise, int amountTenderedPaise) {
    final diff = amountTenderedPaise - totalDuePaise;
    return diff < 0 ? 0 : diff;
  }

  void setConnected(bool connected) {
    if (_isConnected == connected) return;
    _isConnected = connected;
    notifyListeners();
  }

  void setIdleTimeoutMinutes(int minutes) {
    _idleTimeoutMinutes = minutes.clamp(1, 60);
    notifyListeners();
  }

  void setSession(Session? session) {
    _session = session;
    _isPinLocked = false;
    notifyListeners();
  }

  void setCatalog(List<Product> products) {
    _catalog = List.unmodifiable(products);
    notifyListeners();
  }

  Future<void> loginWithPin(String username, String pin) async {
    final res = await apiClient.loginWithPin(username, pin);
    if (res.user.role == UserRole.stockKeeper) {
      await apiClient.logout();
      throw const ApiException(
        statusCode: 403,
        code: 'KIOSK_STOCK_KEEPER_FORBIDDEN',
        message: 'Stock keepers cannot sign in to the kiosk.',
      );
    }
    _session = Session(user: res.user, token: res.token, expiresAt: res.expiresAt);
    _isConnected = true;
    _isPinLocked = false;
    await loadCatalog();
    notifyListeners();
  }

  Future<void> loginWithPassword(String username, String password) async {
    final res = await apiClient.loginWithPassword(username, password);
    if (res.user.role == UserRole.stockKeeper) {
      await apiClient.logout();
      throw const ApiException(
        statusCode: 403,
        code: 'KIOSK_STOCK_KEEPER_FORBIDDEN',
        message: 'Stock keepers cannot sign in to the kiosk.',
      );
    }
    _session = Session(user: res.user, token: res.token, expiresAt: res.expiresAt);
    _isConnected = true;
    _isPinLocked = false;
    await loadCatalog();
    notifyListeners();
  }

  Future<void> loadCatalog() async {
    try {
      final products = await apiClient.getProducts();
      _catalog = List.unmodifiable(products);
      _isConnected = true;
      notifyListeners();
    } on ApiException catch (e) {
      if (e.statusCode == null) {
        _isConnected = false;
        notifyListeners();
      }
      rethrow;
    }
  }

  Future<void> signOut() async {
    await apiClient.logout();
    _session = null;
    _isPinLocked = false;
    _cart.clear();
    _discount = null;
    notifyListeners();
  }

  void lockScreen() {
    if (_session != null) {
      _isPinLocked = true;
      notifyListeners();
    }
  }

  Future<bool> unlockWithPin(String pin) async {
    final user = _session?.user;
    if (user == null) return false;
    try {
      final res = await apiClient.loginWithPin(user.username, pin);
      _session = Session(user: res.user, token: res.token, expiresAt: res.expiresAt);
      _isPinLocked = false;
      _isConnected = true;
      notifyListeners();
      return true;
    } on ApiException {
      return false;
    }
  }

  void openShift(int startingCashPaise) {
    _shift = ShiftState(
      isOpen: true,
      openedAt: DateTime.now(),
      openedBy: _session?.user.displayName ?? 'Cashier',
      startingCashPaise: startingCashPaise,
      cashSalesPaise: 0,
    );
    notifyListeners();
  }

  void closeShift() {
    _shift = const ShiftState();
    notifyListeners();
  }

  List<Product> searchProducts(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _catalog
        .where(
          (p) =>
              p.isActive &&
              (p.name.toLowerCase().contains(q) ||
                  p.sku.toLowerCase().contains(q) ||
                  (p.barcode?.toLowerCase().contains(q) ?? false)),
        )
        .toList();
  }

  Product? findExactBarcodeOrSku(String code) {
    final c = code.trim().toLowerCase();
    if (c.isEmpty) return null;
    for (final p in _catalog) {
      if (!p.isActive) continue;
      if ((p.barcode?.toLowerCase() == c) || p.sku.toLowerCase() == c) {
        return p;
      }
    }
    return null;
  }

  AddToCartOutcome addProductToCart(
    Product product, {
    bool allowOutOfStockOverride = false,
  }) {
    final index = _cart.indexWhere((l) => l.product.id == product.id);
    final currentQty = index >= 0 ? _cart[index].quantity : 0;
    final nextQty = currentQty + 1;

    if (!allowOutOfStockOverride && nextQty > product.stockQuantity) {
      return AddToCartOutcome.needsStockOverride;
    }

    if (index >= 0) {
      _cart[index] = _cart[index].copyWith(quantity: nextQty);
    } else {
      _cart.add(KioskCartLine(product: product, quantity: 1));
    }

    notifyListeners();
    return AddToCartOutcome.added;
  }

  AddToCartOutcome incrementLine(
    int productId, {
    bool allowOutOfStockOverride = false,
  }) {
    final index = _cart.indexWhere((l) => l.product.id == productId);
    if (index < 0) return AddToCartOutcome.added;
    final line = _cart[index];
    final nextQty = line.quantity + 1;

    if (!allowOutOfStockOverride && nextQty > line.product.stockQuantity) {
      return AddToCartOutcome.needsStockOverride;
    }

    _cart[index] = line.copyWith(quantity: nextQty);
    notifyListeners();
    return AddToCartOutcome.added;
  }

  void decrementLine(int productId) {
    final index = _cart.indexWhere((l) => l.product.id == productId);
    if (index < 0) return;
    final line = _cart[index];
    if (line.quantity <= 1) {
      _cart.removeAt(index);
    } else {
      _cart[index] = line.copyWith(quantity: line.quantity - 1);
    }
    notifyListeners();
  }

  void removeLine(int productId) {
    _cart.removeWhere((l) => l.product.id == productId);
    notifyListeners();
  }

  void applyDiscount(DiscountConfig? config) {
    _discount = config;
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _discount = null;
    notifyListeners();
  }

  void holdCurrentSale({String note = 'Customer waiting'}) {
    if (_cart.isEmpty) return;
    _heldCounter += 1;
    _heldSales.insert(
      0,
      HeldSale(
        id: 'held-$_heldCounter',
        heldAt: DateTime.now(),
        note: note.trim().isEmpty ? 'Held bill' : note.trim(),
        lines: List<KioskCartLine>.from(_cart),
        discount: _discount,
      ),
    );
    _cart.clear();
    _discount = null;
    notifyListeners();
  }

  void resumeHeldSale(HeldSale held) {
    _cart
      ..clear()
      ..addAll(held.lines);
    _discount = held.discount;
    _heldSales.removeWhere((h) => h.id == held.id);
    notifyListeners();
  }

  void discardHeldSale(String id) {
    _heldSales.removeWhere((h) => h.id == id);
    notifyListeners();
  }

  Future<bool> verifyManagerPin(String pin) async {
    final trimmed = pin.trim();
    if (trimmed.length < 4) return false;
    if (_managerPinVerifier != null) {
      return _managerPinVerifier(trimmed);
    }
    try {
      // Verify against admin PIN without replacing the active cashier's token.
      final tempClient = ApiClient(
        baseUrl: apiClient.baseUrl,
        tokenStorage: InMemoryTokenStorage(),
      );
      final res = await tempClient.loginWithPin('admin', trimmed);
      return res.user.role == UserRole.admin;
    } on ApiException {
      return false;
    }
  }

  Future<Sale> completeSale({
    required KioskPaymentOption paymentOption,
    required int amountTenderedPaise,
  }) async {
    if (!_shift.isOpen) {
      throw const ApiException(
        code: 'SHIFT_NOT_OPEN',
        message: 'Open a shift before completing a sale.',
      );
    }
    if (!_isConnected) {
      throw const ApiException(
        code: 'NETWORK_ERROR',
        message: 'Offline: cannot complete sale without server connection.',
      );
    }
    if (_cart.isEmpty) {
      throw const ApiException(
        code: 'SALE_LINES_REQUIRED',
        message: 'Cart is empty.',
      );
    }
    if (paymentOption == KioskPaymentOption.cash &&
        amountTenderedPaise < totalDuePaise) {
      throw const ApiException(
        code: 'SALE_UNDERPAYMENT',
        message: 'Amount tendered is less than total due.',
      );
    }

    final request = CreateSaleRequest(
      paymentMethod: paymentOption.toApiPaymentMethod(),
      discountPaise: discountPaise,
      amountTenderedPaise: amountTenderedPaise,
      lines: _cart
          .map(
            (l) => CreateSaleLineRequest(
              productId: l.product.id,
              quantity: l.quantity,
            ),
          )
          .toList(),
    );

    try {
      final sale = await apiClient.createSale(request);
      _lastReceipt = sale;

      if (paymentOption == KioskPaymentOption.cash) {
        _shift = ShiftState(
          isOpen: _shift.isOpen,
          openedAt: _shift.openedAt,
          openedBy: _shift.openedBy,
          startingCashPaise: _shift.startingCashPaise,
          cashSalesPaise: _shift.cashSalesPaise + sale.totalPaise,
        );
      }

      _cart.clear();
      _discount = null;
      notifyListeners();
      return sale;
    } on ApiException catch (e) {
      if (e.statusCode == null) {
        _isConnected = false;
        notifyListeners();
      }
      rethrow;
    }
  }
}
