import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/favorite_model.dart';
import '../../services/favorites_repository.dart';

part 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit() : super(FavoritesInitial());

  final _repo = FavoritesRepository.instance;

  Future<void> loadFavorites(int userId) async {
    emit(FavoritesLoading());
    try {
      final items = await _repo.getFavorites(userId);
      final ids = items.map((f) => f.productId).toSet();
      emit(FavoritesLoaded(items, favoriteIds: ids));
    } catch (e) {
      emit(FavoritesError('Gagal memuat favorit: $e'));
    }
  }

  Future<void> toggleFavorite(int userId, int productId) async {
    final current = state;
    if (current is! FavoritesLoaded) return;

    if (current.favoriteIds.contains(productId)) {
      await _repo.removeFavorite(userId, productId);
    } else {
      await _repo.addFavorite(userId, productId);
    }
    await loadFavorites(userId);
  }

  bool isFavorite(int productId) {
    final current = state;
    if (current is FavoritesLoaded) {
      return current.favoriteIds.contains(productId);
    }
    return false;
  }
}
