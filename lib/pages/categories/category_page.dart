import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/products/products_cubit.dart';
import '../../cubit/favorites/favorites_cubit.dart';
import '../../models/category_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/product_card.dart';

// ============================================================
// CATEGORY / ALL PRODUCTS PAGE
// Grid layout for browsing all products in a category
// ============================================================

class CategoryPage extends StatefulWidget {
  final CategoryModel category;
  const CategoryPage({super.key, required this.category});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProductsCubit>().loadByCategory(widget.category.id);
  }

  void _toggleFavorite(int productId) {
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<FavoritesCubit>().toggleFavorite(auth.user.id!, productId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.offWhite,
      appBar: AppBar(
        title: Text(widget.category.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (_, state) {
          if (state is ProductsLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.gold));
          }

          if (state is ProductsLoaded) {
            if (state.products.isEmpty) {
              return const EmptyState(
                icon: Icons.inbox_outlined,
                title: 'Belum Ada Produk',
                message: 'Produk untuk kategori ini sedang dalam persiapan.',
              );
            }

            return BlocBuilder<FavoritesCubit, FavoritesState>(
              builder: (_, favState) {
                final favIds = favState is FavoritesLoaded
                    ? favState.favoriteIds
                    : <int>{};

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.62,
                  ),
                  itemCount: state.products.length,
                  itemBuilder: (_, i) {
                    final p = state.products[i];
                    return ProductCard(
                      product: p,
                      isFavorite: favIds.contains(p.id),
                      onTap: () => Navigator.pushNamed(
                          context, '/product',
                          arguments: p.id),
                      onFavorite: () => _toggleFavorite(p.id!),
                      width: double.infinity,
                    );
                  },
                );
              },
            );
          }

          if (state is ProductsError) {
            return Center(child: Text(state.message));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
