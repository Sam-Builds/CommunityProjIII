import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

class PaymentMethodSummary {
  const PaymentMethodSummary({
    required this.method,
    required this.billCount,
    required this.totalPaise,
  });

  final PaymentMethod method;
  final int billCount;
  final int totalPaise;
}

class WebPortalController extends ChangeNotifier {
  WebPortalController({
    required this.apiClient,
    ThemeMode initialThemeMode = ThemeMode.light,
  }) : _themeMode = initialThemeMode;

  final ApiClient apiClient;

  Session? _session;
  ThemeMode _themeMode;
  bool _loading = false;
  String? _error;

  List<Product> _products = const [];
  List<Category> _categories = const [];
  List<Sale> _sales = const [];
  List<DailySalesReport> _dailySales = const [];
  List<ProductPerformanceReport> _productPerformance = const [];
  StockValuationReport? _stockValuation;
  List<User> _users = const [];
  List<AuditLog> _auditLogs = const [];
  ShopSettings _settings = const ShopSettings();

  Session? get session => _session;
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _loading;
  String? get error => _error;

  List<Product> get products => _products;
  List<Category> get categories => _categories;
  List<Sale> get sales => _sales;
  List<DailySalesReport> get dailySales => _dailySales;
  List<ProductPerformanceReport> get productPerformance => _productPerformance;
  StockValuationReport? get stockValuation => _stockValuation;
  List<User> get users => _users;
  List<AuditLog> get auditLogs => _auditLogs;
  ShopSettings get settings => _settings;

  UserRole? get role => _session?.role;

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setSession(Session? session) {
    _session = session;
    notifyListeners();
  }

  void setSales(List<Sale> sales) {
    _sales = List.unmodifiable(sales);
    notifyListeners();
  }

  void setProducts(List<Product> products) {
    _products = List.unmodifiable(products);
    notifyListeners();
  }

  void setCategories(List<Category> categories) {
    _categories = List.unmodifiable(categories);
    notifyListeners();
  }

  void setDailySales(List<DailySalesReport> reports) {
    _dailySales = List.unmodifiable(reports);
    notifyListeners();
  }

  void setProductPerformance(List<ProductPerformanceReport> reports) {
    _productPerformance = List.unmodifiable(reports);
    notifyListeners();
  }

  Future<void> saveSettings(ShopSettings updated) async {
    _settings = await apiClient.updateSettings(updated);
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await apiClient.loginWithPassword(username, password);
      _session = Session(
        user: res.user,
        token: res.token,
        expiresAt: res.expiresAt,
      );
      await loadRoleData();
    } on ApiException catch (e) {
      _error = e.message;
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await apiClient.logout();
    _session = null;
    _products = const [];
    _categories = const [];
    _sales = const [];
    _dailySales = const [];
    _productPerformance = const [];
    _stockValuation = null;
    _users = const [];
    _auditLogs = const [];
    notifyListeners();
  }

  Future<void> loadRoleData() async {
    final currentRole = _session?.role;
    if (currentRole == null) return;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await apiClient.getProducts();
      _categories = await apiClient.getCategories();
      _settings = await apiClient.getSettings();

      if (currentRole == UserRole.admin || currentRole == UserRole.cashier) {
        _sales = await apiClient.getSales();
      }

      if (currentRole == UserRole.admin ||
          currentRole == UserRole.stockKeeper) {
        _stockValuation = await apiClient.getStockValuation();
      }

      if (currentRole == UserRole.admin) {
        _dailySales = await apiClient.getSalesByDay(days: 30);
        _productPerformance = await apiClient.getProductPerformance();
        _users = await apiClient.getUsers();
        _auditLogs = await apiClient.getAuditLogs(limit: 100);
      }
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> createProduct(CreateProductRequest request) async {
    await apiClient.createProduct(request);
    await loadRoleData();
  }

  Future<void> updateProduct(int id, UpdateProductRequest request) async {
    await apiClient.updateProduct(id, request);
    await loadRoleData();
  }

  Future<void> deactivateProduct(int id) async {
    await apiClient.deactivateProduct(id);
    await loadRoleData();
  }

  Future<void> adjustStock(CreateStockMovementRequest request) async {
    await apiClient.createStockMovement(request);
    await loadRoleData();
  }

  Future<void> createCategory(String name, {String? description}) async {
    await apiClient.createCategory(name, description: description);
    await loadRoleData();
  }

  Future<void> renameCategory(int id, String name, {String? description}) async {
    await apiClient.renameCategory(id, name, description: description);
    await loadRoleData();
  }

  Future<void> deleteCategory(int id) async {
    await apiClient.deleteCategory(id);
    await loadRoleData();
  }

  Future<void> createUser(CreateUserRequest request) async {
    await apiClient.createUser(request);
    await loadRoleData();
  }

  Future<void> changeUserRole(int id, UserRole role) async {
    await apiClient.changeUserRole(id, role);
    await loadRoleData();
  }

  Future<void> deactivateUser(int id) async {
    await apiClient.deactivateUser(id);
    await loadRoleData();
  }

  /// Returns payment breakdown rows for Cash, Card, UPI, and Other independently.
  static List<PaymentMethodSummary> paymentBreakdown(List<Sale> sales) {
    final completed =
        sales.where((s) => s.status == SaleStatus.completed).toList();
    return PaymentMethod.values.map((method) {
      final matching =
          completed.where((s) => s.paymentMethod == method).toList();
      return PaymentMethodSummary(
        method: method,
        billCount: matching.length,
        totalPaise: matching.fold<int>(0, (sum, s) => sum + s.totalPaise),
      );
    }).toList();
  }

  /// Cash totals include ONLY [PaymentMethod.cash] completed sales.
  static int cashOnlyTotalPaise(List<Sale> sales) {
    return sales
        .where(
          (s) =>
              s.status == SaleStatus.completed &&
              s.paymentMethod == PaymentMethod.cash,
        )
        .fold<int>(0, (sum, s) => sum + s.totalPaise);
  }

  static String salesToCsv(List<Sale> sales) {
    final buffer = StringBuffer(
      'Bill,CreatedAt,Cashier,Items,Payment,Status,Total\n',
    );
    for (final s in sales) {
      final itemsCount = s.lines.fold<int>(0, (sum, l) => sum + l.quantity);
      buffer.writeln(
        '${s.billNumber},${s.createdAt.toIso8601String()},${s.cashierName},$itemsCount,${s.paymentMethod.label},${s.status.label},${MoneyFormatter.formatPaise(s.totalPaise)}',
      );
    }
    return buffer.toString();
  }
}
