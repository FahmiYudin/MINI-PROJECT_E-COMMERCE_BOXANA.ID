import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/category_model.dart';
import '../../services/product_repository.dart';

part 'categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit() : super(CategoriesInitial());

  final _repo = ProductRepository.instance;

  Future<void> loadCategories() async {
    emit(CategoriesLoading());
    try {
      final cats = await _repo.getAllCategories();
      emit(CategoriesLoaded(cats));
    } catch (e) {
      emit(CategoriesError('Gagal memuat kategori: $e'));
    }
  }
}
