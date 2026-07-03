import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/products/products_cubit.dart';
import '../../cubit/cart/cart_cubit.dart';
import '../../cubit/favorites/favorites_cubit.dart';
import '../../models/product_model.dart';
import '../../models/review_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/product_card.dart';

// ============================================================
// PRODUCT DETAIL PAGE
// Full product info: gallery, specs, reviews, add to cart
// ============================================================

class ProductDetailPage extends StatefulWidget {
  final int productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage>
    with SingleTickerProviderStateMixin {
  int _selectedImageIndex = 0;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<ProductsCubit>().loadDetail(widget.productId);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _addToCart(ProductModel product) {
    final auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) {
      Navigator.pushNamed(context, '/login');
      return;
    }
    context.read<CartCubit>().addToCart(auth.user.id!, product.id!);
    showSnackBar(context, '${product.name} ditambahkan ke keranjang 🛒');
  }

  void _toggleFavorite(int productId) {
    final auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) {
      Navigator.pushNamed(context, '/login');
      return;
    }
    context.read<FavoritesCubit>().toggleFavorite(auth.user.id!, productId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        if (state is ProductDetailLoading || state is ProductsLoading) {
          return Scaffold(
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? AppColors.black
                : AppColors.offWhite,
            body: const Center(
                child: CircularProgressIndicator(color: AppColors.gold)),
          );
        }

        if (state is ProductsError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(state.message)),
          );
        }

        if (state is ProductDetailLoaded) {
          return _ProductDetailContent(
            product: state.product,
            reviews: state.reviews,
            recommendations: state.recommendations,
            selectedImageIndex: _selectedImageIndex,
            tabController: _tabController,
            onImageSelect: (i) => setState(() => _selectedImageIndex = i),
            onAddToCart: () => _addToCart(state.product),
            onBuyNow: () {
              _addToCart(state.product);
              Navigator.pushNamed(context, '/cart');
            },
            onToggleFavorite: () => _toggleFavorite(state.product.id!),
          );
        }

        return const Scaffold();
      },
    );
  }
}

class _ProductDetailContent extends StatelessWidget {
  final ProductModel product;
  final List<ReviewModel> reviews;
  final List<ProductModel> recommendations;
  final int selectedImageIndex;
  final TabController tabController;
  final ValueChanged<int> onImageSelect;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;
  final VoidCallback onToggleFavorite;

  const _ProductDetailContent({
    required this.product,
    required this.reviews,
    required this.recommendations,
    required this.selectedImageIndex,
    required this.tabController,
    required this.onImageSelect,
    required this.onAddToCart,
    required this.onBuyNow,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final allImages = [product.imageUrl, ...product.imageUrls];

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.offWhite,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.4),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_ios_rounded,
                color: Colors.white, size: 18),
          ),
        ),
        actions: [
          BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (_, favState) {
              final isFav = favState is FavoritesLoaded &&
                  favState.favoriteIds.contains(product.id);
              return GestureDetector(
                onTap: onToggleFavorite,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.4),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : Colors.white,
                    size: 20,
                  ),
                ),
              );
            },
          ),
          GestureDetector(
            onTap: () {
              Clipboard.setData(
                  ClipboardData(text: 'Cek produk ini di Boxana.id: ${product.name}'));
              showSnackBar(context, 'Link disalin ke clipboard!');
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.4),
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.share_outlined,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Hero Image
                  Hero(
                    tag: 'product-${product.id}',
                    child: Container(
                      height: 340,
                      width: double.infinity,
                      color: isDark ? AppColors.darkGray : AppColors.surfaceLight,
                      child: Image.network(
                        allImages[selectedImageIndex],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.mediumGray,
                          child: const Icon(Icons.image_outlined,
                              size: 64, color: AppColors.lightGray),
                        ),
                      ),
                    ),
                  ),

                  // ── Thumbnail Strip
                  if (allImages.length > 1)
                    Container(
                      height: 72,
                      color: isDark ? AppColors.darkGray : Colors.white,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        itemCount: allImages.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final selected = i == selectedImageIndex;
                          return GestureDetector(
                            onTap: () => onImageSelect(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.gold
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(allImages[i],
                                    fit: BoxFit.cover),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                  // ── Product Info Card
                  Container(
                    color: isDark ? AppColors.black : AppColors.offWhite,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badge row
                        Row(
                          children: [
                            if (product.isNew)
                              _badge('NEW', Colors.green),
                            if (product.isFlashSale) ...[
                              if (product.isNew) const SizedBox(width: 6),
                              _badge('FLASH SALE', Colors.red),
                            ],
                            if (product.isPopular) ...[
                              if (product.isNew || product.isFlashSale)
                                const SizedBox(width: 6),
                              _badge('POPULER', AppColors.gold,
                                  textColor: AppColors.black),
                            ],
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(product.name,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800)),

                        const SizedBox(height: 8),

                        // Rating row
                        Row(
                          children: [
                            RatingStars(rating: product.rating),
                            const SizedBox(width: 6),
                            Text(
                              '${Formatters.rating(product.rating)} (${product.reviewCount} ulasan)',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 1,
                              height: 14,
                              color: AppColors.lightGray,
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.inventory_2_outlined,
                                size: 14, color: AppColors.lightGray),
                            const SizedBox(width: 4),
                            Text('Stok: ${product.stock}',
                                style: theme.textTheme.bodySmall),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Price
                        if (product.hasDiscount) ...[
                          Row(
                            children: [
                              Text(
                                Formatters.currency(product.price),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  decoration: TextDecoration.lineThrough,
                                  color: AppColors.lightGray,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  gradient: AppColors.goldGradient,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '-${product.discountPercent}%',
                                  style: const TextStyle(
                                    color: AppColors.black,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          Formatters.currency(product.discountedPrice),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: isDark ? AppColors.gold : AppColors.black,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ── Tabs: Deskripsi / Spesifikasi / Ulasan
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkGray
                                : AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: TabBar(
                            controller: tabController,
                            labelColor: AppColors.gold,
                            unselectedLabelColor: AppColors.lightGray,
                            indicator: BoxDecoration(
                              gradient: AppColors.goldGradient,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelStyle: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13),
                            labelPadding: EdgeInsets.zero,
                            tabs: const [
                              Tab(text: 'Deskripsi'),
                              Tab(text: 'Spesifikasi'),
                              Tab(text: 'Ulasan'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          height: 300,
                          child: TabBarView(
                            controller: tabController,
                            children: [
                              // ── Description
                              SingleChildScrollView(
                                child: Text(
                                  product.description,
                                  style: theme.textTheme.bodyMedium
                                      ?.copyWith(height: 1.7),
                                ),
                              ),

                              // ── Specifications
                              SingleChildScrollView(
                                child: Column(
                                  children: [
                                    _specRow('Nama Anime',
                                        product.animeName, theme),
                                    _specRow('Material',
                                        product.material, theme),
                                    _specRow('Dimensi',
                                        product.dimension, theme),
                                    _specRow('Warna LED',
                                        product.ledColor, theme),
                                    _specRow('Stok',
                                        '${product.stock} unit', theme),
                                    _specRow(
                                        'Kategori',
                                        product.categoryId
                                            .toUpperCase(),
                                        theme),
                                  ],
                                ),
                              ),

                              // ── Reviews
                              reviews.isEmpty
                                  ? const Center(
                                      child: Text(
                                          'Belum ada ulasan untuk produk ini'))
                                  : ListView.separated(
                                      itemCount: reviews.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(height: 1),
                                      itemBuilder: (_, i) =>
                                          _ReviewTile(review: reviews[i]),
                                    ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ── Recommendations
                        if (recommendations.isNotEmpty) ...[
                          Text('Produk Lainnya',
                              style: theme.textTheme.titleLarge),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 270,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: recommendations.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (_, i) {
                                final p = recommendations[i];
                                return ProductCard(
                                  product: p,
                                  onTap: () => Navigator.pushReplacementNamed(
                                    context,
                                    '/product',
                                    arguments: p.id,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom Action Bar
          Container(
            padding: EdgeInsets.fromLTRB(
                16, 12, 16, MediaQuery.of(context).padding.bottom + 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkGray : AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Add to Cart
                Expanded(
                  child: OutlinedDarkButton(
                    label: 'Keranjang',
                    icon: Icons.shopping_cart_outlined,
                    onPressed:
                        product.stock > 0 ? onAddToCart : null,
                  ),
                ),
                const SizedBox(width: 12),
                // Buy Now
                Expanded(
                  flex: 2,
                  child: GoldButton(
                    label: product.stock > 0 ? 'Beli Sekarang' : 'Stok Habis',
                    icon: product.stock > 0
                        ? Icons.bolt_rounded
                        : Icons.remove_shopping_cart_outlined,
                    onPressed: product.stock > 0 ? onBuyNow : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color, {Color textColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: textColor, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _specRow(String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppColors.lightGray)),
          ),
          const Text(': ',
              style: TextStyle(color: AppColors.lightGray)),
          Expanded(
            child: Text(value,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ── Single review tile
class _ReviewTile extends StatelessWidget {
  final ReviewModel review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.gold.withOpacity(0.2),
            child: Text(
              review.userName[0].toUpperCase(),
              style: const TextStyle(
                  color: AppColors.gold, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(review.userName,
                        style: theme.textTheme.labelLarge),
                    const Spacer(),
                    Text(Formatters.date(review.createdAt),
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: AppColors.lightGray)),
                  ],
                ),
                const SizedBox(height: 4),
                RatingStars(rating: review.rating, size: 13),
                const SizedBox(height: 6),
                Text(review.comment,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
