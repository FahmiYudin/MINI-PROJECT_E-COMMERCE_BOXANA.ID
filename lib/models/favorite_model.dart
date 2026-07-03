// ============================================================
// FAVORITE MODEL
// ============================================================

import 'product_model.dart';

class FavoriteModel {
  final int? id;
  final int userId;
  final int productId;
  final DateTime createdAt;
  final ProductModel? product;

  const FavoriteModel({
    this.id,
    required this.userId,
    required this.productId,
    required this.createdAt,
    this.product,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'product_id': productId,
        'created_at': createdAt.toIso8601String(),
      };

  factory FavoriteModel.fromMap(Map<String, dynamic> map,
      {ProductModel? product}) =>
      FavoriteModel(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        productId: map['product_id'] as int,
        createdAt: DateTime.parse(map['created_at'] as String),
        product: product,
      );
}
