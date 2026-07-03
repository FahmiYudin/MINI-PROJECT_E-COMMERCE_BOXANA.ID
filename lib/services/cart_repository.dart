import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import 'database_helper.dart';

// ============================================================
// CART REPOSITORY
// Handles shopping cart database operations
// ============================================================

class CartRepository {
  CartRepository._();
  static final CartRepository instance = CartRepository._();

  final _db = DatabaseHelper.instance;

  Future<List<CartItemModel>> getCartItems(int userId) async {
    final rows = await _db.rawQuery(
      '''
      SELECT c.*, p.id as p_id, p.name, p.description, p.category_id,
             p.price, p.discount_percent, p.image_url, p.image_urls,
             p.stock, p.rating, p.review_count, p.is_popular, p.is_featured,
             p.is_flash_sale, p.is_new, p.anime_name, p.material,
             p.dimension, p.led_color, p.created_at as p_created_at
      FROM cart c
      JOIN products p ON c.product_id = p.id
      WHERE c.user_id = ?
      ORDER BY c.id DESC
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

      return CartItemModel(
        id: row['id'] as int?,
        userId: row['user_id'] as int,
        productId: row['product_id'] as int,
        quantity: row['quantity'] as int,
        product: product,
      );
    }).toList();
  }

  Future<void> addToCart(int userId, int productId, {int quantity = 1}) async {
    // Check if item already in cart
    final existing = await _db.query(
      'cart',
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );

    if (existing.isNotEmpty) {
      final currentQty = existing.first['quantity'] as int;
      await _db.update(
        'cart',
        {'quantity': currentQty + quantity},
        'user_id = ? AND product_id = ?',
        [userId, productId],
      );
    } else {
      await _db.insert('cart', {
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity,
      });
    }
  }

  Future<void> updateQuantity(int cartItemId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(cartItemId);
      return;
    }
    await _db.update('cart', {'quantity': quantity}, 'id = ?', [cartItemId]);
  }

  Future<void> removeFromCart(int cartItemId) async {
    await _db.delete('cart', 'id = ?', [cartItemId]);
  }

  Future<void> clearCart(int userId) async {
    await _db.delete('cart', 'user_id = ?', [userId]);
  }

  Future<int> getCartCount(int userId) async {
    return _db.count('cart', where: 'user_id = ?', whereArgs: [userId]);
  }
}
