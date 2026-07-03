import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/products/products_cubit.dart';
import '../../cubit/favorites/favorites_cubit.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/product_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _search(String q) => context.read<ProductsCubit>().search(q);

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
        automaticallyImplyLeading: false,
        title: TextField(
          controller: _ctrl,
          focusNode: _focus,
          onChanged: _search,
          decoration: InputDecoration(
            hintText: 'Cari lightbox anime...',
            prefixIcon: const Icon(Icons.search, color: AppColors.lightGray),
            suffixIcon: _ctrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _ctrl.clear();
                      _search('');
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: isDark ? AppColors.mediumGray : AppColors.surfaceLight,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (_, state) {
          if (state is ProductsInitial) {
            return const EmptyState(
              icon: Icons.search,
              title: 'Cari Lightbox',
              message: 'Ketik nama anime atau karakter favoritmu',
            );
          }

          if (state is ProductsLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.gold));
          }

          if (state is ProductsLoaded) {
            if (state.products.isEmpty) {
              return EmptyState(
                icon: Icons.search_off,
                title: 'Tidak Ditemukan',
                message:
                    'Hasil pencarian "${state.searchQuery}" tidak ditemukan.\nCoba kata kunci lain.',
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
                    childAspectRatio: 0.65,
                  ),
                  itemCount: state.products.length,
                  itemBuilder: (_, i) {
                    final p = state.products[i];
                    return ProductCard(
                      product: p,
                      isFavorite: favIds.contains(p.id),
                      onTap: () => Navigator.pushNamed(context, '/product',
                          arguments: p.id),
                      onFavorite: () => _toggleFavorite(p.id!),
                      width: double.infinity,
                    );
                  },
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
