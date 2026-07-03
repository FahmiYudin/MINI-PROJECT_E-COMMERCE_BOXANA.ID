import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/favorites/favorites_cubit.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/product_card.dart';

// ============================================================
// FAVORITES PAGE
// Grid of saved favorite products with remove option
// ============================================================

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<FavoritesCubit>().loadFavorites(auth.user.id!);
    }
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
        title: const Text('Favorit Saya'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<FavoritesCubit, FavoritesState>(
        builder: (_, state) {
          if (state is FavoritesLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.gold));
          }

          if (state is FavoritesLoaded) {
            if (state.favorites.isEmpty) {
              return EmptyState(
                icon: Icons.favorite_border,
                title: 'Belum Ada Favorit',
                message:
                    'Kamu belum menyimpan produk favorit.\nTap ❤️ pada produk untuk menyimpannya!',
                actionLabel: 'Jelajahi Produk',
                onAction: () => Navigator.pop(context),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemCount: state.favorites.length,
              itemBuilder: (_, i) {
                final fav = state.favorites[i];
                final product = fav.product!;
                return ProductCard(
                  product: product,
                  isFavorite: true,
                  onTap: () => Navigator.pushNamed(
                      context, '/product',
                      arguments: product.id),
                  onFavorite: () => _toggleFavorite(product.id!),
                  width: double.infinity,
                );
              },
            );
          }

          if (state is FavoritesError) {
            return Center(child: Text(state.message));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
