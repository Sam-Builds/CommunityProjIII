import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../data/mobile_cache.dart';

class MobileController extends ChangeNotifier {
  MobileController({
    required ApiClient apiClient,
    MobileCacheStore? cache,
    String initialServerUrl = 'http://10.0.2.2:5000',
    String appVersion = '1.0.0',
  })  : _apiClient = apiClient,
        _cache = cache ?? PrefsMobileCache(),
        _serverUrl = initialServerUrl,
        _appVersion = appVersion;

  ApiClient _apiClient;
  final MobileCacheStore _cache;

  Session? _session;
  String _serverUrl;
  String _appVersion;
  List<Product> _products = const [];
  List<Product> _lowStockProducts = const [];
  final List<Product> _recentScans = [];
  ShopSettings _settings = const ShopSettings();
  bool _isOffline = false;
  DateTime? _lastSyncAt;
  bool _loading = false;
  String? _error;

  String? _lastScannedCode;
  DateTime? _lastScannedAt;

  ApiClient get apiClient => _apiClient;
  Session? get session => _session;
  UserRole? get role => _session?.role;
  String get serverUrl => _serverUrl;
  String get appVersion => _appVersion;
  List<Product> get products => _products;
  List<Product> get lowStockProducts => _lowStockProducts;
  List<Product> get recentScans => List.unmodifiable(_recentScans);
  ShopSettings get settings => _settings;
  bool get isOffline => _isOffline;
  DateTime? get lastSyncAt => _lastSyncAt;
  bool get isLoading => _loading;
  String? get error => _error;

  bool get canAdjustStock =>
      role == UserRole.admin || role == UserRole.stockKeeper;

  Future<void> initFromCache() async {
    final savedUrl = await _cache.getServerUrl();
    if (savedUrl != null && savedUrl.isNotEmpty) {
      _serverUrl = savedUrl;
    }
    _products = await _cache.getCachedProducts();
    _lowStockProducts = await _cache.getCachedLowStock();
    _lastSyncAt = await _cache.getLastSyncAt();
    notifyListeners();
  }

  void setAppVersion(String version) {
    _appVersion = version;
    notifyListeners();
  }

  Future<void> setServerUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    _serverUrl = trimmed;
    await _cache.setServerUrl(trimmed);
    _apiClient = ApiClient(
      baseUrl: trimmed,
      tokenStorage: _apiClient.tokenStorage,
      onUnauthorized: _apiClient.onUnauthorized,
    );
    notifyListeners();
  }

  void setSession(Session? session) {
    _session = session;
    notifyListeners();
  }

  void setProducts(List<Product> products) {
    _products = List.unmodifiable(products);
    _lowStockProducts = List.unmodifiable(
      products.where((p) => p.status != StockStatus.inStock).toList(),
    );
    notifyListeners();
  }

  void setOffline(bool offline, {DateTime? lastSyncAt}) {
    _isOffline = offline;
    if (lastSyncAt != null) {
      _lastSyncAt = lastSyncAt;
    }
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _apiClient.loginWithPassword(username, password);
      _session = Session(
        user: res.user,
        token: res.token,
        expiresAt: res.expiresAt,
      );
      _isOffline = false;
      await syncData();
    } on ApiException catch (e) {
      _error = e.message;
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _apiClient.logout();
    _session = null;
    _recentScans.clear();
    notifyListeners();
  }

  Future<void> syncData() async {
    if (_session == null) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final products = await _apiClient.getProducts();
      List<Product> lowStock = const [];
      if (canAdjustStock) {
        lowStock = await _apiClient.getLowStockProducts();
      }
      _settings = await _apiClient.getSettings();

      _products = List.unmodifiable(products);
      _lowStockProducts = List.unmodifiable(lowStock);
      _lastSyncAt = DateTime.now();
      _isOffline = false;

      await _cache.saveSync(
        products: _products,
        lowStock: _lowStockProducts,
        syncTime: _lastSyncAt!,
      );
    } on ApiException catch (e) {
      if (e.statusCode == null) {
        _isOffline = true;
        _products = await _cache.getCachedProducts();
        _lowStockProducts = await _cache.getCachedLowStock();
        _lastSyncAt = await _cache.getLastSyncAt();
      }
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Prevents double-firing on the same barcode within 2 seconds.
  bool shouldProcessBarcode(String code, {DateTime? now}) {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return false;
    final current = now ?? DateTime.now();

    if (_lastScannedCode == trimmed &&
        _lastScannedAt != null &&
        current.difference(_lastScannedAt!) < const Duration(seconds: 2)) {
      return false;
    }

    _lastScannedCode = trimmed;
    _lastScannedAt = current;
    return true;
  }

  /// Looks up a product by barcode (or SKU fallback in local cache).
  Future<Product?> lookupBarcode(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return null;

    if (!_isOffline) {
      try {
        final product = await _apiClient.getProductByBarcode(trimmed);
        _recordRecentScan(product);
        return product;
      } on ApiException catch (e) {
        if (e.statusCode == null) {
          _isOffline = true;
          notifyListeners();
        } else if (e.statusCode != 404) {
          rethrow;
        }
      }
    }

    // Fallback to local cache by barcode or SKU
    final lower = trimmed.toLowerCase();
    for (final p in _products) {
      if ((p.barcode?.toLowerCase() == lower) || p.sku.toLowerCase() == lower) {
        _recordRecentScan(p);
        return p;
      }
    }
    return null;
  }

  void _recordRecentScan(Product product) {
    _recentScans.removeWhere((p) => p.id == product.id);
    _recentScans.insert(0, product);
    if (_recentScans.length > 10) {
      _recentScans.removeLast();
    }
    notifyListeners();
  }

  Future<List<StockMovement>> getProductMovements(int productId) async {
    if (_isOffline || !canAdjustStock) return const [];
    try {
      return await _apiClient.getStockMovementsByProduct(productId);
    } on ApiException {
      return const [];
    }
  }

  Future<StockMovement> saveStockIn({
    required int productId,
    required int quantity,
    StockMovementReason reason = StockMovementReason.stockIn,
    String? note,
  }) async {
    if (!canAdjustStock) {
      throw const ApiException(
        statusCode: 403,
        message: 'Cashiers cannot adjust stock.',
      );
    }
    if (_isOffline) {
      throw const ApiException(
        message:
            'No connection. Stock changes need to be saved when you are back online.',
      );
    }
    if (quantity < 1) {
      throw const ApiException(message: 'Quantity must be at least 1.');
    }

    try {
      final movement = await _apiClient.createStockMovement(
        CreateStockMovementRequest(
          productId: productId,
          type: StockMovementType.inMovement,
          quantity: quantity,
          reason: reason,
          note: note?.trim().isEmpty == true ? null : note?.trim(),
        ),
      );
      await syncData();
      return movement;
    } on ApiException catch (e) {
      if (e.statusCode == null) {
        _isOffline = true;
        notifyListeners();
        throw const ApiException(
          message:
              'No connection. Stock changes need to be saved when you are back online.',
        );
      }
      rethrow;
    }
  }
}
