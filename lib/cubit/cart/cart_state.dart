part of 'cart_cubit.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final List<CartItemModel> items;
  final double total;
  final int itemCount;

  CartLoaded({
    required this.items,
    required this.total,
    required this.itemCount,
  });
}

class CartError extends CartState {
  final String message;
  CartError(this.message);
}
