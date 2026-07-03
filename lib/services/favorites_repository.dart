import '../models/favorite_model.dart';
import '../models/product_model.dart';
import 'database_helper.dart';

// ============================================================
// FAVORITES REPOSITORY
// Handles user favorite products
// ============================================================

class FavoritesRepository {
  FavoritesRepository._();
  static final FavoritesRepository instance = FavoritesRepository._();

  final _db = DatabaseHelper.instance;

  Future<List<FavoriteModel>> getFavorites(int userId) async {
    final rows = await _db.rawQuery(
      '''
      SELECT f.*, p.id as p_id, p.name, p.description, p.category_id,
             p.price, p.discount_percent, p.image_url, p.image_urls,
             p.stock, p.rating, p.review_count, p.is_popular, p.is_featured,
             p.is_flash_sale, p.is_new, p.anime_name, p.material,
             p.dimension, p.led_color, p.created_at as p_created_at
      FROM favorites f
      JOIN products p ON f.product_id = p.id
      WHERE f.user_id = ?
      ORDER BY f.created_at DESC
      ''',
      [userId],
    );

    return rows.map((row) {
      final product = ProductModel(
        id: row['p_id'] as int,
        name: row['name'] as String,
        description: row['description'] as String,
        categoryId: row['category_id'] as String,
        price: (row['price'] as num).toDouble(),
        discountPercent: row['discount_percent'] as int? ?? 0,
        imageUrl: row['image_url'] as String,
        imageUrls: (row['image_urls'] as String?)
                ?.split(',')
                .where((e) => e.isNotEmpty)
                .toList() ??
            [],
        stock: row['stock'] as int,
        rating: (row['rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: row['review_count'] as int? ?? 0,
        isPopular: (row['is_popular'] as int?) == 1,
        isFeatured: (row['is_featured'] as int?) == 1,
        isFlashSale: (row['is_flash_sale'] as int?) == 1,
        isNew: (row['is_new'] as int?) == 1,
        animeName: row['anime_name'] as String,
        material: row['material'] as String? ?? 'Premium Acrylic & Paper 3D',
        dimension: row['dimension'] as String,
        ledColor: row['led_color'] as String,
        createdAt: DateTime.parse(row['p_created_at'] as String),
      );

      return FavoriteModel(
        id: row['id'] as int?,
        userId: row['user_id'] as int,
        productId: row['product_id'] as int,
        createdAt: DateTime.parse(row['created_at'] as String),
        product: product,
      );
    }).toList();
  }

  Future<bool> isFavorite(int userId, int productId) async {
    final count = await _db.count(
      'favorites',
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );
    return count > 0;
  }

  Future<void> addFavorite(int userId, int productId) async {
    await _db.insert('favorites', {
      'user_id': userId,
      'product_id': productId,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> removeFavorite(int userId, int productId) async {
    await _db.delete(
      'favorites',
      'user_id = ? AND product_id = ?',
      [userId, productId],
    );
  }
}
