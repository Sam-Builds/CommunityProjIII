import 'enums.dart';

class DailySalesReport {
  const DailySalesReport({
    required this.date,
    required this.billCount,
    required this.revenuePaise,
    required this.taxPaise,
  });

  final DateTime date;
  final int billCount;
  final int revenuePaise;
  final int taxPaise;

  factory DailySalesReport.fromJson(Map<String, dynamic> json) {
    return DailySalesReport(
      date: DateTime.parse(json['date'] as String),
      billCount: (json['billCount'] as num).toInt(),
      revenuePaise: (json['revenuePaise'] as num).toInt(),
      taxPaise: (json['taxPaise'] as num).toInt(),
    );
  }
}

class ProductPerformanceReport {
  const ProductPerformanceReport({
    required this.productId,
    required this.productName,
    required this.sku,
    required this.unitsSold,
    required this.revenuePaise,
  });

  final int productId;
  final String productName;
  final String sku;
  final int unitsSold;
  final int revenuePaise;

  factory ProductPerformanceReport.fromJson(Map<String, dynamic> json) {
    return ProductPerformanceReport(
      productId: json['productId'] as int,
      productName: json['productName'] as String,
      sku: json['sku'] as String,
      unitsSold: (json['unitsSold'] as num).toInt(),
      revenuePaise: (json['revenuePaise'] as num).toInt(),
    );
  }
}

class StockValuationItem {
  const StockValuationItem({
    required this.productId,
    required this.productName,
    required this.sku,
    required this.categoryName,
    required this.stockQuantity,
    required this.lowStockThreshold,
    required this.status,
    this.costValuePaise,
    this.retailValuePaise,
  });

  final int productId;
  final String productName;
  final String sku;
  final String categoryName;
  final int stockQuantity;
  final int lowStockThreshold;
  final StockStatus status;
  final int? costValuePaise;
  final int? retailValuePaise;

  factory StockValuationItem.fromJson(Map<String, dynamic> json) {
    return StockValuationItem(
      productId: json['productId'] as int,
      productName: json['productName'] as String,
      sku: json['sku'] as String,
      categoryName: (json['categoryName'] as String?) ?? '',
      stockQuantity: (json['stockQuantity'] as num).toInt(),
      lowStockThreshold: (json['lowStockThreshold'] as num).toInt(),
      status: StockStatus.fromApi(json['status'] as String),
      costValuePaise: (json['costValuePaise'] as num?)?.toInt(),
      retailValuePaise: (json['retailValuePaise'] as num?)?.toInt(),
    );
  }
}

class StockValuationReport {
  const StockValuationReport({
    required this.totalProducts,
    required this.totalUnits,
    required this.outOfStockCount,
    required this.lowStockCount,
    this.totalCostValuePaise,
    this.totalRetailValuePaise,
    required this.items,
  });

  final int totalProducts;
  final int totalUnits;
  final int outOfStockCount;
  final int lowStockCount;
  final int? totalCostValuePaise;
  final int? totalRetailValuePaise;
  final List<StockValuationItem> items;

  factory StockValuationReport.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>?) ?? const [];
    return StockValuationReport(
      totalProducts: (json['totalProducts'] as num).toInt(),
      totalUnits: (json['totalUnits'] as num).toInt(),
      outOfStockCount: (json['outOfStockCount'] as num).toInt(),
      lowStockCount: (json['lowStockCount'] as num).toInt(),
      totalCostValuePaise: (json['totalCostValuePaise'] as num?)?.toInt(),
      totalRetailValuePaise: (json['totalRetailValuePaise'] as num?)?.toInt(),
      items: rawItems
          .map((e) => StockValuationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
