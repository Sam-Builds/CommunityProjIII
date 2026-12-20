class Category {
  const Category({
    required this.id,
    required this.name,
    this.description,
    this.productCount = 0,
  });

  final int id;
  final String name;
  final String? description;
  final int productCount;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      productCount: (json['productCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'productCount': productCount,
      };
}
