part of 'products_cubit.dart';

abstract class ProductsState {}

class ProductsInitial extends ProductsState {}

class ProductsLoading extends ProductsState {}

class ProductDetailLoading extends ProductsState {}

class ProductsLoaded extends ProductsState {
  final List<ProductModel> products;
  final String? searchQuery;
  ProductsLoaded(this.products, {this.searchQuery});
}

class HomeProductsLoaded extends ProductsState {
  final List<ProductModel> featured;
  final List<ProductModel> popular;
  final List<ProductModel> newest;
  final List<ProductModel> flashSale;

  HomeProductsLoaded({
    required this.featured,
    required this.popular,
    required this.newest,
    required this.flashSale,
  });
}

class ProductDetailLoaded extends ProductsState {
  final ProductModel product;
  final List<ReviewModel> reviews;
  final List<ProductModel> recommendations;

  ProductDetailLoaded({
    required this.product,
    required this.reviews,
    required this.recommendations,
  });
}

class ProductsError extends ProductsState {
  final String message;
  ProductsError(this.message);
}
