// ============================================================
// PRODUCT MODEL
// ============================================================

class ProductModel {
  final int? id;
  final String name;
  final String description;
  final String categoryId;
  final double price;
  final int discountPercent;
  final String imageUrl;
  final List<String> imageUrls;
  final int stock;
  final double rating;
  final int reviewCount;
  final bool isPopular;
  final bool isFeatured;
  final bool isFlashSale;
  final bool isNew;
  final String animeName;
  final String material;
  final String dimension;
  final String ledColor;
  final DateTime createdAt;

  const ProductModel({
    this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.price,
    this.discountPercent = 0,
    required this.imageUrl,
    this.imageUrls = const [],
    required this.stock,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isPopular = false,
    this.isFeatured = false,
    this.isFlashSale = false,
    this.isNew = false,
    required this.animeName,
    this.material = 'Premium Acrylic & Paper 3D',
    required this.dimension,
    required this.ledColor,
    required this.createdAt,
  });

  double get discountedPrice =>
      price - (price * discountPercent / 100);

  bool get hasDiscount => discountPercent > 0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'category_id': categoryId,
        'price': price,
        'discount_percent': discountPercent,
        'image_url': imageUrl,
        'image_urls': imageUrls.join(','),
        'stock': stock,
        'rating': rating,
        'review_count': reviewCount,
        'is_popular': isPopular ? 1 : 0,
        'is_featured': isFeatured ? 1 : 0,
        'is_flash_sale': isFlashSale ? 1 : 0,
        'is_new': isNew ? 1 : 0,
        'anime_name': animeName,
        'material': material,
        'dimension': dimension,
        'led_color': ledColor,
        'created_at': createdAt.toIso8601String(),
      };

  factory ProductModel.fromMap(Map<String, dynamic> map) => ProductModel(
        id: map['id'] as int?,
        name: map['name'] as String,
        description: map['description'] as String,
        categoryId: map['category_id'] as String,
        price: (map['price'] as num).toDouble(),
        discountPercent: map['discount_percent'] as int? ?? 0,
        imageUrl: map['image_url'] as String,
        imageUrls: (map['image_urls'] as String?)
                ?.split(',')
                .where((e) => e.isNotEmpty)
                .toList() ??
            [],
        stock: map['stock'] as int,
        rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: map['review_count'] as int? ?? 0,
        isPopular: (map['is_popular'] as int?) == 1,
        isFeatured: (map['is_featured'] as int?) == 1,
        isFlashSale: (map['is_flash_sale'] as int?) == 1,
        isNew: (map['is_new'] as int?) == 1,
        animeName: map['anime_name'] as String,
        material: map['material'] as String? ?? 'Premium Acrylic & Paper 3D',
        dimension: map['dimension'] as String,
        ledColor: map['led_color'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  ProductModel copyWith({
    int? id,
    String? name,
    String? description,
    String? categoryId,
    double? price,
    int? discountPercent,
    String? imageUrl,
    List<String>? imageUrls,
    int? stock,
    double? rating,
    int? reviewCount,
    bool? isPopular,
    bool? isFeatured,
    bool? isFlashSale,
    bool? isNew,
    String? animeName,
    String? material,
    String? dimension,
    String? ledColor,
    DateTime? createdAt,
  }) =>
      ProductModel(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        categoryId: categoryId ?? this.categoryId,
        price: price ?? this.price,
        discountPercent: discountPercent ?? this.discountPercent,
        imageUrl: imageUrl ?? this.imageUrl,
        imageUrls: imageUrls ?? this.imageUrls,
        stock: stock ?? this.stock,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
        isPopular: isPopular ?? this.isPopular,
        isFeatured: isFeatured ?? this.isFeatured,
        isFlashSale: isFlashSale ?? this.isFlashSale,
        isNew: isNew ?? this.isNew,
        animeName: animeName ?? this.animeName,
        material: material ?? this.material,
        dimension: dimension ?? this.dimension,
        ledColor: ledColor ?? this.ledColor,
        createdAt: createdAt ?? this.createdAt,
      );
}
