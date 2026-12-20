import 'enums.dart';

class StockMovement {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    this.userId,
    this.userName,
    required this.type,
    required this.quantity,
    required this.balanceAfter,
    required this.reason,
    this.note,
    required this.createdAt,
  });

  final int id;
  final int productId;
  final String productName;
  final int? userId;
  final String? userName;
  final StockMovementType type;
  final int quantity;
  final int balanceAfter;
  final StockMovementReason reason;
  final String? note;
  final DateTime createdAt;

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: json['id'] as int,
      productId: json['productId'] as int,
      productName: (json['productName'] as String?) ?? '',
      userId: json['userId'] as int?,
      userName: json['userName'] as String?,
      type: StockMovementType.fromApi(json['type'] as String),
      quantity: (json['quantity'] as num).toInt(),
      balanceAfter: (json['balanceAfter'] as num).toInt(),
      reason: StockMovementReason.fromApi(json['reason'] as String),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}

class CreateStockMovementRequest {
  const CreateStockMovementRequest({
    required this.productId,
    required this.type,
    required this.quantity,
    this.reason,
    this.note,
  });

  final int productId;
  final StockMovementType type;
  final int quantity;
  final StockMovementReason? reason;
  final String? note;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'type': type.apiValue,
        'quantity': quantity,
        if (reason != null) 'reason': reason!.apiValue,
        if (note != null) 'note': note,
      };
}
