import 'enums.dart';

class SaleItem {
  const SaleItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPricePaise,
    required this.taxRatePercent,
    required this.taxAmountPaise,
    required this.lineTotalPaise,
  });

  final int id;
  final int productId;
  final String productName;
  final int quantity;
  final int unitPricePaise;
  final double taxRatePercent;
  final int taxAmountPaise;
  final int lineTotalPaise;

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      id: json['id'] as int,
      productId: json['productId'] as int,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPricePaise: (json['unitPricePaise'] as num).toInt(),
      taxRatePercent: (json['taxRatePercent'] as num?)?.toDouble() ?? 0,
      taxAmountPaise: (json['taxAmountPaise'] as num).toInt(),
      lineTotalPaise: (json['lineTotalPaise'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'productName': productName,
        'quantity': quantity,
        'unitPricePaise': unitPricePaise,
        'taxRatePercent': taxRatePercent,
        'taxAmountPaise': taxAmountPaise,
        'lineTotalPaise': lineTotalPaise,
      };
}

class Sale {
  const Sale({
    required this.id,
    required this.billNumber,
    required this.cashierId,
    required this.cashierName,
    required this.paymentMethod,
    required this.status,
    required this.subtotalPaise,
    required this.discountPaise,
    required this.taxTotalPaise,
    required this.totalPaise,
    required this.amountTenderedPaise,
    required this.changeDuePaise,
    this.voidReason,
    this.voidedAt,
    required this.createdAt,
    required this.lines,
  });

  final int id;
  final String billNumber;
  final int cashierId;
  final String cashierName;
  final PaymentMethod paymentMethod;
  final SaleStatus status;
  final int subtotalPaise;
  final int discountPaise;
  final int taxTotalPaise;
  final int totalPaise;
  final int amountTenderedPaise;
  final int changeDuePaise;
  final String? voidReason;
  final DateTime? voidedAt;
  final DateTime createdAt;
  final List<SaleItem> lines;

  factory Sale.fromJson(Map<String, dynamic> json) {
    final rawLines = (json['lines'] as List<dynamic>?) ?? const [];
    return Sale(
      id: json['id'] as int,
      billNumber: json['billNumber'] as String,
      cashierId: json['cashierId'] as int,
      cashierName: (json['cashierName'] as String?) ?? '',
      paymentMethod: PaymentMethod.fromApi(json['paymentMethod'] as String),
      status: SaleStatus.fromApi(json['status'] as String),
      subtotalPaise: (json['subtotalPaise'] as num).toInt(),
      discountPaise: (json['discountPaise'] as num).toInt(),
      taxTotalPaise: (json['taxTotalPaise'] as num).toInt(),
      totalPaise: (json['totalPaise'] as num).toInt(),
      amountTenderedPaise: (json['amountTenderedPaise'] as num).toInt(),
      changeDuePaise: (json['changeDuePaise'] as num).toInt(),
      voidReason: json['voidReason'] as String?,
      voidedAt: json['voidedAt'] != null
          ? DateTime.parse(json['voidedAt'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
      lines: rawLines
          .map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class CreateSaleLineRequest {
  const CreateSaleLineRequest({
    required this.productId,
    required this.quantity,
  });

  final int productId;
  final int quantity;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'quantity': quantity,
      };
}

class CreateSaleRequest {
  const CreateSaleRequest({
    required this.paymentMethod,
    this.discountPaise = 0,
    required this.amountTenderedPaise,
    required this.lines,
  });

  final PaymentMethod paymentMethod;
  final int discountPaise;
  final int amountTenderedPaise;
  final List<CreateSaleLineRequest> lines;

  Map<String, dynamic> toJson() => {
        'paymentMethod': paymentMethod.apiValue,
        'discountPaise': discountPaise,
        'amountTenderedPaise': amountTenderedPaise,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}
