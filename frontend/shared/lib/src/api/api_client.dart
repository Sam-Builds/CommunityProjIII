import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import '../models/audit_log.dart';
import '../models/category.dart';
import '../models/enums.dart';
import '../models/product.dart';
import '../models/reports.dart';
import '../models/sale.dart';
import '../models/shop_settings.dart';
import '../models/stock_movement.dart';
import '../models/user.dart';
import 'api_exception.dart';
import 'token_storage.dart';

class ApiClient {
  ApiClient({
    required String baseUrl,
    TokenStorage? tokenStorage,
    Dio? dio,
    this.onUnauthorized,
  })  : _tokenStorage = tokenStorage ?? SecureTokenStorage(),
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl.endsWith('/')
                    ? baseUrl.substring(0, baseUrl.length - 1)
                    : baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _tokenStorage.clearToken();
            onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final VoidCallback? onUnauthorized;

  String get baseUrl => _dio.options.baseUrl;
  TokenStorage get tokenStorage => _tokenStorage;

  Future<LoginResponse> loginWithPassword(String username, String password) async {
    return _login({'username': username, 'password': password});
  }

  Future<LoginResponse> loginWithPin(String username, String pin) async {
    return _login({'username': username, 'pin': pin});
  }

  Future<LoginResponse> _login(Map<String, dynamic> body) async {
    final data = await _post<Map<String, dynamic>>('/api/auth/login', data: body);
    final result = LoginResponse.fromJson(data);
    await _tokenStorage.writeToken(result.token);
    return result;
  }

  Future<void> logout() => _tokenStorage.clearToken();

  // Products
  Future<List<Product>> getProducts({
    String? search,
    int? categoryId,
    bool includeInactive = false,
  }) async {
    final list = await _get<List<dynamic>>(
      '/api/products',
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'categoryId': ?categoryId,
        if (includeInactive) 'includeInactive': true,
      },
    );
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Product> getProduct(int id) async {
    final data = await _get<Map<String, dynamic>>('/api/products/$id');
    return Product.fromJson(data);
  }

  Future<Product> getProductByBarcode(String barcode) async {
    final encoded = Uri.encodeComponent(barcode);
    final data = await _get<Map<String, dynamic>>('/api/products/barcode/$encoded');
    return Product.fromJson(data);
  }

  Future<List<Product>> getLowStockProducts() async {
    final list = await _get<List<dynamic>>('/api/products/low-stock');
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Product> createProduct(CreateProductRequest request) async {
    final data = await _post<Map<String, dynamic>>('/api/products', data: request.toJson());
    return Product.fromJson(data);
  }

  Future<Product> updateProduct(int id, UpdateProductRequest request) async {
    final data = await _put<Map<String, dynamic>>('/api/products/$id', data: request.toJson());
    return Product.fromJson(data);
  }

  Future<void> deactivateProduct(int id) => _delete('/api/products/$id');

  // Categories
  Future<List<Category>> getCategories() async {
    final list = await _get<List<dynamic>>('/api/categories');
    return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Category> createCategory(String name, {String? description}) async {
    final data = await _post<Map<String, dynamic>>(
      '/api/categories',
      data: {'name': name, 'description': ?description},
    );
    return Category.fromJson(data);
  }

  Future<Category> renameCategory(int id, String name, {String? description}) async {
    final data = await _put<Map<String, dynamic>>(
      '/api/categories/$id',
      data: {'name': name, 'description': ?description},
    );
    return Category.fromJson(data);
  }

  Future<void> deleteCategory(int id) => _delete('/api/categories/$id');

  // Stock movements
  Future<StockMovement> createStockMovement(CreateStockMovementRequest request) async {
    final data = await _post<Map<String, dynamic>>('/api/stock-movements', data: request.toJson());
    return StockMovement.fromJson(data);
  }

  Future<List<StockMovement>> getStockMovementsByProduct(int productId) async {
    final list = await _get<List<dynamic>>('/api/stock-movements/product/$productId');
    return list.map((e) => StockMovement.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Sales
  Future<Sale> createSale(CreateSaleRequest request) async {
    final data = await _post<Map<String, dynamic>>('/api/sales', data: request.toJson());
    return Sale.fromJson(data);
  }

  Future<List<Sale>> getSales() async {
    final list = await _get<List<dynamic>>('/api/sales');
    return list.map((e) => Sale.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Sale> getSale(int id) async {
    final data = await _get<Map<String, dynamic>>('/api/sales/$id');
    return Sale.fromJson(data);
  }

  Future<Sale> voidSale(int id, String reason) async {
    final data = await _post<Map<String, dynamic>>(
      '/api/sales/$id/void',
      data: {'reason': reason},
    );
    return Sale.fromJson(data);
  }

  // Reports
  Future<List<DailySalesReport>> getSalesByDay({int days = 30}) async {
    final list = await _get<List<dynamic>>(
      '/api/reports/sales-by-day',
      queryParameters: {'days': days},
    );
    return list.map((e) => DailySalesReport.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ProductPerformanceReport>> getProductPerformance() async {
    final list = await _get<List<dynamic>>('/api/reports/product-performance');
    return list
        .map((e) => ProductPerformanceReport.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<StockValuationReport> getStockValuation() async {
    final data = await _get<Map<String, dynamic>>('/api/reports/stock-valuation');
    return StockValuationReport.fromJson(data);
  }

  // Users
  Future<List<User>> getUsers() async {
    final list = await _get<List<dynamic>>('/api/users');
    return list.map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<User> createUser(CreateUserRequest request) async {
    final data = await _post<Map<String, dynamic>>('/api/users', data: request.toJson());
    return User.fromJson(data);
  }

  Future<User> changeUserRole(int id, UserRole role) async {
    final data = await _put<Map<String, dynamic>>(
      '/api/users/$id/role',
      data: {'role': role.apiValue},
    );
    return User.fromJson(data);
  }

  Future<void> deactivateUser(int id) => _putVoid('/api/users/$id/deactivate');

  // Audit logs
  Future<List<AuditLog>> getAuditLogs({AuditCategory? category, int limit = 100}) async {
    final list = await _get<List<dynamic>>(
      '/api/audit-logs',
      queryParameters: {
        if (category != null) 'category': category.apiValue,
        'limit': limit,
      },
    );
    return list.map((e) => AuditLog.fromJson(e as Map<String, dynamic>)).toList();
  }

  // Settings
  Future<ShopSettings> getSettings() async {
    final data = await _get<Map<String, dynamic>>('/api/settings');
    return ShopSettings.fromJson(data);
  }

  Future<ShopSettings> updateSettings(ShopSettings settings) async {
    final data = await _put<Map<String, dynamic>>(
      '/api/settings',
      data: settings.toJson(),
    );
    return ShopSettings.fromJson(data);
  }

  Future<T> _get<T>(String path, {Map<String, dynamic>? queryParameters}) async {
    return _guard(() async {
      final response = await _dio.get<T>(path, queryParameters: queryParameters);
      return response.data as T;
    });
  }

  Future<T> _post<T>(String path, {Object? data}) async {
    return _guard(() async {
      final response = await _dio.post<T>(path, data: data);
      return response.data as T;
    });
  }

  Future<T> _put<T>(String path, {Object? data}) async {
    return _guard(() async {
      final response = await _dio.put<T>(path, data: data);
      return response.data as T;
    });
  }

  Future<void> _putVoid(String path) async {
    await _guard(() async {
      await _dio.put<void>(path);
    });
  }

  Future<void> _delete(String path) async {
    await _guard(() async {
      await _dio.delete<void>(path);
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  ApiException _toApiException(DioException error) {
    final status = error.response?.statusCode;
    final data = error.response?.data;

    String? code;
    String message;
    if (data is String && data.trim().isNotEmpty) {
      message = data.trim();
    } else if (data is Map<String, dynamic>) {
      code = data['code']?.toString();
      message = (data['detail'] ?? data['title'] ?? data['message'] ?? error.message ?? 'Request failed')
          .toString();
    } else {
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        code = 'NETWORK_ERROR';
      }
      message = error.message ?? 'Network error';
    }

    return ApiException(statusCode: status, code: code, message: message);
  }
}
