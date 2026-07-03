import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/cart_item_model.dart';
import '../../services/cart_repository.dart';

part 'cart_state.dart';

// ============================================================
// CART CUBIT
// Manages shopping cart state
// ============================================================

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartInitial());

  final _repo = CartRepository.instance;

  Future<void> loadCart(int userId) async {
    emit(CartLoading());
    try {
      final items = await _repo.getCartItems(userId);
      emit(_buildLoaded(items));
    } catch (e) {
      emit(CartError('Gagal memuat keranjang: $e'));
    }
  }

  Future<void> addToCart(int userId, int productId) async {
    try {
      await _repo.addToCart(userId, productId);
      await loadCart(userId);
    } catch (e) {
      emit(CartError('Gagal menambah produk: $e'));
    }
  }

  Future<void> increaseQuantity(int userId, CartItemModel item) async {
    await _repo.updateQuantity(item.id!, item.quantity + 1);
    await loadCart(userId);
  }

  Future<void> decreaseQuantity(int userId, CartItemModel item) async {
    if (item.quantity <= 1) {
      await removeItem(userId, item.id!);
    } else {
      await _repo.updateQuantity(item.id!, item.quantity - 1);
      await loadCart(userId);
    }
  }

  Future<void> removeItem(int userId, int cartItemId) async {
    await _repo.removeFromCart(cartItemId);
    await loadCart(userId);
  }

  Future<void> clearCart(int userId) async {
    await _repo.clearCart(userId);
    emit(CartLoaded(items: [], total: 0, itemCount: 0));
  }

  CartLoaded _buildLoaded(List<CartItemModel> items) {
    final total = items.fold<double>(0, (sum, i) => sum + i.subtotal);
    final count = items.fold<int>(0, (sum, i) => sum + i.quantity);
    return CartLoaded(items: items, total: total, itemCount: count);
  }
}
