import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import 'database_helper.dart';

// ============================================================
// PRODUCT REPOSITORY
// Handles product and category data operations
// ============================================================

class ProductRepository {
  ProductRepository._();
  static final ProductRepository instance = ProductRepository._();

  final _db = DatabaseHelper.instance;

  // ─── Products ─────────────────────────────────────────────

  Future<List<ProductModel>> getAllProducts() async {
    final rows = await _db.query('products', orderBy: 'created_at DESC');
    return rows.map(ProductModel.fromMap).toList();
  }

  Future<List<ProductModel>> getFeaturedProducts() async {
    final rows = await _db.query(
      'products',
      where: 'is_featured = 1',
      limit: 10,
      orderBy: 'rating DESC',
    );
    return rows.map(ProductModel.fromMap).toList();
  }

  Future<List<ProductModel>> getPopularProducts() async {
    final rows = await _db.query(
      'products',
      where: 'is_popular = 1',
      limit: 10,
      orderBy: 'review_count DESC',
    );
    return rows.map(ProductModel.fromMap).toList();
  }

  Future<List<ProductModel>> getNewestProducts() async {
    final rows = await _db.query(
      'products',
      where: 'is_new = 1',
      limit: 10,
      orderBy: 'created_at DESC',
    );
    return rows.map(ProductModel.fromMap).toList();
  }

  Future<List<ProductModel>> getFlashSaleProducts() async {
    final rows = await _db.query(
      'products',
      where: 'is_flash_sale = 1',
      limit: 6,
      orderBy: 'discount_percent DESC',
    );
    return rows.map(ProductModel.fromMap).toList();
  }

  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    final rows = await _db.query(
      'products',
      where: 'category_id = ?',
      whereArgs: [categoryId],
      orderBy: 'rating DESC',
    );
    return rows.map(ProductModel.fromMap).toList();
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final q = '%$query%';
    final rows = await _db.rawQuery(
      'SELECT * FROM products WHERE name LIKE ? OR description LIKE ? OR anime_name LIKE ?',
      [q, q, q],
    );
    return rows.map(ProductModel.fromMap).toList();
  }

  Future<ProductModel?> getProductById(int id) async {
    final rows = await _db.query('products', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return ProductModel.fromMap(rows.first);
  }

  Future<List<ProductModel>> getRecommendations(int excludeId, String categoryId) async {
    final rows = await _db.rawQuery(
      'SELECT * FROM products WHERE id != ? ORDER BY rating DESC LIMIT 8',
      [excludeId],
    );
    return rows.map(ProductModel.fromMap).toList();
  }

  // ─── Categories ───────────────────────────────────────────

  Future<List<CategoryModel>> getAllCategories() async {
    final rows = await _db.query('categories');
    return rows.map(CategoryModel.fromMap).toList();
  }

  // ─── Reviews ──────────────────────────────────────────────

  Future<List<ReviewModel>> getProductReviews(int productId) async {
    final rows = await _db.query(
      'reviews',
      where: 'product_id = ?',
      whereArgs: [productId],
      orderBy: 'created_at DESC',
    );
    return rows.map(ReviewModel.fromMap).toList();
  }

  Future<void> addReview(ReviewModel review) async {
    await _db.insert('reviews', review.toMap());
  }
}
