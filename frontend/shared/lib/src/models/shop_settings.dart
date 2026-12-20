class ShopSettings {
  const ShopSettings({
    this.shopName = 'Main store',
    this.address = '',
    this.currencyCode = 'INR',
    this.taxRatePercent = 5,
    this.receiptFooter = 'Thank you for shopping with us',
    this.defaultLowStockThreshold = 10,
    this.idleLockMinutes = 5,
  });

  final String shopName;
  final String address;
  final String currencyCode;
  final double taxRatePercent;
  final String receiptFooter;
  final int defaultLowStockThreshold;
  final int idleLockMinutes;

  ShopSettings copyWith({
    String? shopName,
    String? address,
    String? currencyCode,
    double? taxRatePercent,
    String? receiptFooter,
    int? defaultLowStockThreshold,
    int? idleLockMinutes,
  }) {
    return ShopSettings(
      shopName: shopName ?? this.shopName,
      address: address ?? this.address,
      currencyCode: currencyCode ?? this.currencyCode,
      taxRatePercent: taxRatePercent ?? this.taxRatePercent,
      receiptFooter: receiptFooter ?? this.receiptFooter,
      defaultLowStockThreshold:
          defaultLowStockThreshold ?? this.defaultLowStockThreshold,
      idleLockMinutes: idleLockMinutes ?? this.idleLockMinutes,
    );
  }

  factory ShopSettings.fromJson(Map<String, dynamic> json) {
    return ShopSettings(
      shopName: (json['shopName'] as String?) ?? 'Main store',
      address: (json['address'] as String?) ?? '',
      currencyCode: (json['currencyCode'] as String?) ?? 'INR',
      taxRatePercent: (json['taxRatePercent'] as num?)?.toDouble() ?? 5,
      receiptFooter: (json['receiptFooter'] as String?) ?? '',
      defaultLowStockThreshold:
          (json['defaultLowStockThreshold'] as num?)?.toInt() ?? 10,
      idleLockMinutes: (json['idleLockMinutes'] as num?)?.toInt() ?? 5,
    );
  }

  Map<String, dynamic> toJson() => {
        'shopName': shopName,
        'address': address,
        'currencyCode': currencyCode,
        'taxRatePercent': taxRatePercent,
        'receiptFooter': receiptFooter,
        'defaultLowStockThreshold': defaultLowStockThreshold,
        'idleLockMinutes': idleLockMinutes,
      };
}
