// ============================================================
// CART ITEM MODEL
// ============================================================

import 'product_model.dart';

class CartItemModel {
  final int? id;
  final int userId;
  final int productId;
  int quantity;
  final ProductModel? product;

  CartItemModel({
    this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
    this.product,
  });

  double get subtotal =>
      (product?.discountedPrice ?? 0) * quantity;

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity,
      };

  factory CartItemModel.fromMap(Map<String, dynamic> map,
      {ProductModel? product}) =>
      CartItemModel(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        productId: map['product_id'] as int,
        quantity: map['quantity'] as int,
        product: product,
      );

  CartItemModel copyWith({int? quantity, ProductModel? product}) =>
      CartItemModel(
        id: id,
        userId: userId,
        productId: productId,
        quantity: quantity ?? this.quantity,
        product: product ?? this.product,
      );
}
