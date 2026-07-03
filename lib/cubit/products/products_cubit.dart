import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../services/product_repository.dart';

part 'products_state.dart';

// ============================================================
// PRODUCTS CUBIT
// Manages product listing, search, and detail states
// ============================================================

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit() : super(ProductsInitial());

  final _repo = ProductRepository.instance;

  Future<void> loadHomeProducts() async {
    emit(ProductsLoading());
    try {
      final featured = await _repo.getFeaturedProducts();
      final popular = await _repo.getPopularProducts();
      final newest = await _repo.getNewestProducts();
      final flashSale = await _repo.getFlashSaleProducts();

      emit(HomeProductsLoaded(
        featured: featured,
        popular: popular,
        newest: newest,
        flashSale: flashSale,
      ));
    } catch (e) {
      emit(ProductsError('Gagal memuat produk: $e'));
    }
  }

  Future<void> loadByCategory(String categoryId) async {
    emit(ProductsLoading());
    try {
      final products = await _repo.getProductsByCategory(categoryId);
      emit(ProductsLoaded(products));
    } catch (e) {
      emit(ProductsError('Gagal memuat produk: $e'));
    }
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      emit(ProductsInitial());
      return;
    }
    emit(ProductsLoading());
    try {
      final results = await _repo.searchProducts(query);
      emit(ProductsLoaded(results, searchQuery: query));
    } catch (e) {
      emit(ProductsError('Pencarian gagal: $e'));
    }
  }

  Future<void> loadDetail(int productId) async {
    emit(ProductDetailLoading());
    try {
      final product = await _repo.getProductById(productId);
      if (product == null) {
        emit(ProductsError('Produk tidak ditemukan'));
        return;
      }
      final reviews = await _repo.getProductReviews(productId);
      final recommendations =
          await _repo.getRecommendations(productId, product.categoryId);
      emit(ProductDetailLoaded(
        product: product,
        reviews: reviews,
        recommendations: recommendations,
      ));
    } catch (e) {
      emit(ProductsError('Gagal memuat detail produk: $e'));
    }
  }
}
