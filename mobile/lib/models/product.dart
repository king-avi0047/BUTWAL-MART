class Product {
  final int id;
  final int category;
  final String categoryName;
  final String name;
  final String slug;
  final String description;
  final double price;
  final double? discountPrice;
  final String image;
  final int stock;
  final String unit;
  final Map<String, dynamic> specifications;
  final bool isActive;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.category,
    required this.categoryName,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.image,
    required this.stock,
    required this.unit,
    required this.specifications,
    required this.isActive,
    required this.createdAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      category: json['category'],
      categoryName: json['category_name'] ?? '',
      name: json['name'],
      slug: json['slug'],
      description: json['description'],
      price: double.parse(json['price'].toString()),
      discountPrice: json['discount_price'] != null 
          ? double.parse(json['discount_price'].toString()) 
          : null,
      image: json['image'],
      stock: json['stock'],
      unit: json['unit'],
      specifications: Map<String, dynamic>.from(json['specifications'] ?? {}),
      isActive: json['is_active'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  double get displayPrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((price - discountPrice!) / price) * 100).round();
  }
}
