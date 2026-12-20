enum UserRole {
  admin('Admin'),
  cashier('Cashier'),
  stockKeeper('StockKeeper');

  const UserRole(this.apiValue);
  final String apiValue;

  static UserRole fromApi(String value) {
    return UserRole.values.firstWhere(
      (r) => r.apiValue.toLowerCase() == value.toLowerCase(),
      orElse: () => UserRole.cashier,
    );
  }
}

enum StockStatus {
  inStock('InStock', 'In stock'),
  lowStock('LowStock', 'Low stock'),
  outOfStock('OutOfStock', 'Out of stock');

  const StockStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static StockStatus fromApi(String value) {
    return StockStatus.values.firstWhere(
      (s) => s.apiValue.toLowerCase() == value.toLowerCase(),
      orElse: () => StockStatus.inStock,
    );
  }
}

enum PaymentMethod {
  cash('Cash', 'Cash'),
  card('Card', 'Card'),
  upi('Upi', 'UPI'),
  other('Other', 'Other');

  const PaymentMethod(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static PaymentMethod fromApi(String value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.apiValue.toLowerCase() == value.toLowerCase(),
      orElse: () => PaymentMethod.cash,
    );
  }
}

enum SaleStatus {
  completed('Completed', 'Completed'),
  refunded('Refunded', 'Refunded'),
  voided('Voided', 'Voided');

  const SaleStatus(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static SaleStatus fromApi(String value) {
    return SaleStatus.values.firstWhere(
      (s) => s.apiValue.toLowerCase() == value.toLowerCase(),
      orElse: () => SaleStatus.completed,
    );
  }
}

enum StockMovementType {
  inMovement('In', 'In'),
  outMovement('Out', 'Out'),
  adjust('Adjust', 'Adjust');

  const StockMovementType(this.apiValue, this.label);
  final String apiValue;
  final String label;

  static StockMovementType fromApi(String value) {
    return StockMovementType.values.firstWhere(
      (t) => t.apiValue.toLowerCase() == value.toLowerCase(),
      orElse: () => StockMovementType.adjust,
    );
  }
}

enum StockMovementReason {
  openingStock('OpeningStock'),
  stockIn('StockIn'),
  sale('Sale'),
  adjustment('Adjustment'),
  voidReturn('VoidReturn'),
  refundReturn('RefundReturn');

  const StockMovementReason(this.apiValue);
  final String apiValue;

  static StockMovementReason fromApi(String value) {
    return StockMovementReason.values.firstWhere(
      (r) => r.apiValue.toLowerCase() == value.toLowerCase(),
      orElse: () => StockMovementReason.adjustment,
    );
  }
}

enum AuditCategory {
  prices('Prices'),
  stock('Stock'),
  voidedSales('VoidedSales'),
  users('Users'),
  products('Products');

  const AuditCategory(this.apiValue);
  final String apiValue;

  static AuditCategory fromApi(String value) {
    return AuditCategory.values.firstWhere(
      (c) => c.apiValue.toLowerCase() == value.toLowerCase(),
      orElse: () => AuditCategory.products,
    );
  }
}
