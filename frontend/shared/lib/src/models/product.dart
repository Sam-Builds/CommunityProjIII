import 'enums.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode,
    required this.categoryId,
    required this.categoryName,
    this.costPricePaise,
    this.sellPricePaise,
    required this.taxRatePercent,
    required this.stockQuantity,
    required this.lowStockThreshold,
    required this.status,
    this.description,
    required this.isActive,
  });

  final int id;
  final String name;
  final String sku;
  final String? barcode;
  final int categoryId;
  final String categoryName;
  final int? costPricePaise;
  final int? sellPricePaise;
  final double taxRatePercent;
  final int stockQuantity;
  final int lowStockThreshold;
  final StockStatus status;
  final String? description;
  final bool isActive;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      sku: json['sku'] as String,
      barcode: json['barcode'] as String?,
      categoryId: json['categoryId'] as int,
      categoryName: (json['categoryName'] as String?) ?? '',
      costPricePaise: (json['costPricePaise'] as num?)?.toInt(),
      sellPricePaise: (json['sellPricePaise'] as num?)?.toInt(),
      taxRatePercent: (json['taxRatePercent'] as num?)?.toDouble() ?? 0,
      stockQuantity: (json['stockQuantity'] as num).toInt(),
      lowStockThreshold: (json['lowStockThreshold'] as num).toInt(),
      status: StockStatus.fromApi(json['status'] as String),
      description: json['description'] as String?,
      isActive: (json['isActive'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sku': sku,
        'barcode': barcode,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'costPricePaise': costPricePaise,
        'sellPricePaise': sellPricePaise,
        'taxRatePercent': taxRatePercent,
        'stockQuantity': stockQuantity,
        'lowStockThreshold': lowStockThreshold,
        'status': status.apiValue,
        'description': description,
        'isActive': isActive,
      };
}

class CreateProductRequest {
  const CreateProductRequest({
    required this.name,
    required this.sku,
    this.barcode,
    required this.categoryId,
    required this.costPricePaise,
    required this.sellPricePaise,
    required this.taxRatePercent,
    required this.openingStock,
    this.lowStockThreshold = 10,
    this.description,
  });

  final String name;
  final String sku;
  final String? barcode;
  final int categoryId;
  final int costPricePaise;
  final int sellPricePaise;
  final double taxRatePercent;
  final int openingStock;
  final int lowStockThreshold;
  final String? description;

  Map<String, dynamic> toJson() => {
        'name': name,
        'sku': sku,
        'barcode': barcode,
        'categoryId': categoryId,
        'costPricePaise': costPricePaise,
        'sellPricePaise': sellPricePaise,
        'taxRatePercent': taxRatePercent,
        'openingStock': openingStock,
        'lowStockThreshold': lowStockThreshold,
        'description': description,
      };
}

class UpdateProductRequest {
  const UpdateProductRequest({
    required this.name,
    required this.sku,
    this.barcode,
    required this.categoryId,
    required this.costPricePaise,
    required this.sellPricePaise,
    required this.taxRatePercent,
    required this.lowStockThreshold,
    this.description,
    required this.isActive,
  });

  final String name;
  final String sku;
  final String? barcode;
  final int categoryId;
  final int costPricePaise;
  final int sellPricePaise;
  final double taxRatePercent;
  final int lowStockThreshold;
  final String? description;
  final bool isActive;

  Map<String, dynamic> toJson() => {
        'name': name,
        'sku': sku,
        'barcode': barcode,
        'categoryId': categoryId,
        'costPricePaise': costPricePaise,
        'sellPricePaise': sellPricePaise,
        'taxRatePercent': taxRatePercent,
        'lowStockThreshold': lowStockThreshold,
        'description': description,
        'isActive': isActive,
      };
}
