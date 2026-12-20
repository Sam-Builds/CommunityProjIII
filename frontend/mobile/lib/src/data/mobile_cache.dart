import 'dart:convert';
import 'package:shared/shared.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class MobileCacheStore {
  Future<String?> getServerUrl();
  Future<void> setServerUrl(String url);
  Future<List<Product>> getCachedProducts();
  Future<List<Product>> getCachedLowStock();
  Future<DateTime?> getLastSyncAt();
  Future<void> saveSync({
    required List<Product> products,
    required List<Product> lowStock,
    required DateTime syncTime,
  });
}

class InMemoryMobileCache implements MobileCacheStore {
  String? _serverUrl;
  List<Product> _products = const [];
  List<Product> _lowStock = const [];
  DateTime? _lastSync;

  @override
  Future<String?> getServerUrl() async => _serverUrl;

  @override
  Future<void> setServerUrl(String url) async {
    _serverUrl = url;
  }

  @override
  Future<List<Product>> getCachedProducts() async => _products;

  @override
  Future<List<Product>> getCachedLowStock() async => _lowStock;

  @override
  Future<DateTime?> getLastSyncAt() async => _lastSync;

  @override
  Future<void> saveSync({
    required List<Product> products,
    required List<Product> lowStock,
    required DateTime syncTime,
  }) async {
    _products = List.unmodifiable(products);
    _lowStock = List.unmodifiable(lowStock);
    _lastSync = syncTime;
  }
}

class PrefsMobileCache implements MobileCacheStore {
  static const _keyServerUrl = 'mobile_server_url';
  static const _keyProducts = 'mobile_cached_products';
  static const _keyLowStock = 'mobile_cached_low_stock';
  static const _keyLastSync = 'mobile_last_sync';

  @override
  Future<String?> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyServerUrl);
  }

  @override
  Future<void> setServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyServerUrl, url);
  }

  @override
  Future<List<Product>> getCachedProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyProducts);
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<Product>> getCachedLowStock() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLowStock);
    if (raw == null) return const [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<DateTime?> getLastSyncAt() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastSync);
    return raw != null ? DateTime.tryParse(raw) : null;
  }

  @override
  Future<void> saveSync({
    required List<Product> products,
    required List<Product> lowStock,
    required DateTime syncTime,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyProducts,
      jsonEncode(products.map((p) => p.toJson()).toList()),
    );
    await prefs.setString(
      _keyLowStock,
      jsonEncode(lowStock.map((p) => p.toJson()).toList()),
    );
    await prefs.setString(_keyLastSync, syncTime.toIso8601String());
  }
}
