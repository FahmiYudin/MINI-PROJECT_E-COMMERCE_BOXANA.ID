// ============================================================
// CATEGORY MODEL
// ============================================================

class CategoryModel {
  final String id;
  final String name;
  final String iconName;
  final String? imageUrl;
  final int productCount;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.iconName,
    this.imageUrl,
    this.productCount = 0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'icon_name': iconName,
        'image_url': imageUrl,
        'product_count': productCount,
      };

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
        id: map['id'] as String,
        name: map['name'] as String,
        iconName: map['icon_name'] as String,
        imageUrl: map['image_url'] as String?,
        productCount: map['product_count'] as int? ?? 0,
      );

  CategoryModel copyWith({int? productCount}) => CategoryModel(
        id: id,
        name: name,
        iconName: iconName,
        imageUrl: imageUrl,
        productCount: productCount ?? this.productCount,
      );
}
