import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/products/products_cubit.dart';
import '../../cubit/cart/cart_cubit.dart';
import '../../cubit/favorites/favorites_cubit.dart';
import '../../cubit/categories/categories_cubit.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/product_card.dart';

// ============================================================
// HOME PAGE
// Banner slider pakai PageView bawaan Flutter (zero dependency)
// ============================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _bannerPageCtrl = PageController(viewportFraction: 0.92);
  int _bannerIndex = 0;

  static const _banners = [
    {'url': 'https://picsum.photos/seed/banner1/800/400', 'label': 'Flash Sale Minggu Ini!'},
    {'url': 'https://picsum.photos/seed/banner2/800/400', 'label': 'Koleksi Limited Edition'},
    {'url': 'https://picsum.photos/seed/banner3/800/400', 'label': 'Custom Design Tersedia'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
    _startBannerAutoPlay();
  }

  void _startBannerAutoPlay() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 4));
      if (!mounted) return false;
      final next = (_bannerIndex + 1) % _banners.length;
      _bannerPageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      return true;
    });
  }

  @override
  void dispose() {
    _bannerPageCtrl.dispose();
    super.dispose();
  }

  void _loadData() {
    final authState = context.read<AuthCubit>().state;
    context.read<ProductsCubit>().loadHomeProducts();
    context.read<CategoriesCubit>().loadCategories();
    if (authState is AuthAuthenticated) {
      context.read<CartCubit>().loadCart(authState.user.id!);
      context.read<FavoritesCubit>().loadFavorites(authState.user.id!);
    }
  }

  void _goToProduct(int productId) =>
      Navigator.pushNamed(context, '/product', arguments: productId);

  void _toggleFavorite(int productId) {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context
          .read<FavoritesCubit>()
          .toggleFavorite(authState.user.id!, productId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = context.watch<AuthCubit>().state;
    final userName = authState is AuthAuthenticated
        ? authState.user.name.split(' ').first
        : 'Guest';

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.offWhite,
      body: RefreshIndicator(
        color: AppColors.gold,
        onRefresh: () async => _loadData(),
        child: CustomScrollView(
          slivers: [
            // ── App Bar
            SliverAppBar(
              expandedHeight: 0,
              floating: true,
              pinned: false,
              backgroundColor: isDark ? AppColors.black : AppColors.white,
              elevation: 0,
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.goldGradient,
                    ),
                    child: const Center(
                      child: Text(
                        'B',
                        style: TextStyle(
                          color: AppColors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, $userName 👋',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Temukan lightbox favoritmu',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: AppColors.lightGray),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                BlocBuilder<CartCubit, CartState>(
                  builder: (_, cartState) {
                    final count =
                        cartState is CartLoaded ? cartState.itemCount : 0;
                    return Stack(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.shopping_bag_outlined),
                          onPressed: () =>
                              Navigator.pushNamed(context, '/cart'),
                        ),
                        if (count > 0)
                          Positioned(
                            right: 6,
                            top: 6,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                              ),
                              constraints: const BoxConstraints(
                                  minWidth: 16, minHeight: 16),
                              child: Text(
                                count > 9 ? '9+' : '$count',
                                style: const TextStyle(
                                  color: AppColors.black,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(width: 4),
              ],
            ),

            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Search Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/search'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 13),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.mediumGray
                              : AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search,
                                color: AppColors.lightGray, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              'Cari lightbox anime...',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: AppColors.lightGray),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(duration: 300.ms),

                  const SizedBox(height: 16),

                  // ── Banner Slider (PageView bawaan Flutter)
                  _BannerSlider(
                    banners: _banners,
                    pageController: _bannerPageCtrl,
                    currentIndex: _bannerIndex,
                    onPageChanged: (i) =>
                        setState(() => _bannerIndex = i),
                  ),

                  const SizedBox(height: 24),

                  // ── Categories
                  BlocBuilder<CategoriesCubit, CategoriesState>(
                    builder: (_, state) {
                      if (state is CategoriesLoaded) {
                        return _CategoriesSection(
                            categories: state.categories);
                      }
                      return const SizedBox.shrink();
                    },
                  ),

                  // ── Main Products
                  BlocBuilder<ProductsCubit, ProductsState>(
                    builder: (_, state) {
                      if (state is HomeProductsLoaded) {
                        return BlocBuilder<FavoritesCubit,
                            FavoritesState>(
                          builder: (_, favState) {
                            final favIds =
                                favState is FavoritesLoaded
                                    ? favState.favoriteIds
                                    : <int>{};
                            return Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                // Flash Sale
                                if (state.flashSale.isNotEmpty) ...[
                                  _FlashSaleSection(
                                    products: state.flashSale,
                                    favoriteIds: favIds,
                                    onTap: _goToProduct,
                                    onFavorite: _toggleFavorite,
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // Featured
                                if (state.featured.isNotEmpty) ...[
                                  SectionHeader(
                                    title: 'Pilihan Unggulan',
                                    subtitle: 'Koleksi terbaik Boxana.id',
                                    onSeeAll: () {},
                                  ),
                                  const SizedBox(height: 12),
                                  _HorizontalProductList(
                                    products: state.featured,
                                    favoriteIds: favIds,
                                    onTap: _goToProduct,
                                    onFavorite: _toggleFavorite,
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // Popular
                                if (state.popular.isNotEmpty) ...[
                                  SectionHeader(
                                    title: 'Terpopuler',
                                    subtitle: 'Paling banyak disukai',
                                    onSeeAll: () {},
                                  ),
                                  const SizedBox(height: 12),
                                  _HorizontalProductList(
                                    products: state.popular,
                                    favoriteIds: favIds,
                                    onTap: _goToProduct,
                                    onFavorite: _toggleFavorite,
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // Newest
                                if (state.newest.isNotEmpty) ...[
                                  SectionHeader(
                                    title: 'Terbaru',
                                    subtitle: 'Koleksi baru minggu ini',
                                    onSeeAll: () {},
                                  ),
                                  const SizedBox(height: 12),
                                  _HorizontalProductList(
                                    products: state.newest,
                                    favoriteIds: favIds,
                                    onTap: _goToProduct,
                                    onFavorite: _toggleFavorite,
                                  ),
                                  const SizedBox(height: 32),
                                ],
                              ],
                            );
                          },
                        );
                      }

                      if (state is ProductsLoading) {
                        return _HomeLoadingShimmer();
                      }

                      if (state is ProductsError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: AppColors.gold, size: 48),
                                const SizedBox(height: 12),
                                Text(state.message,
                                    textAlign: TextAlign.center),
                                const SizedBox(height: 16),
                                GoldButton(
                                  label: 'Coba Lagi',
                                  onPressed: _loadData,
                                  width: 140,
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// BANNER SLIDER — menggunakan PageView bawaan Flutter
// Tidak ada dependency eksternal, bebas konflik
// ─────────────────────────────────────────────────────────────
class _BannerSlider extends StatelessWidget {
  final List<Map<String, String>> banners;
  final PageController pageController;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  const _BannerSlider({
    required this.banners,
    required this.pageController,
    required this.currentIndex,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: pageController,
            itemCount: banners.length,
            onPageChanged: onPageChanged,
            itemBuilder: (_, i) {
              final b = banners[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Background image
                      Image.network(
                        b['url']!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          decoration: const BoxDecoration(
                              gradient: AppColors.darkGradient),
                        ),
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            color: AppColors.mediumGray,
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.gold,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        },
                      ),
                      // Gradient overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.65),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                      // Label
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Text(
                          b['label']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            shadows: [
                              Shadow(
                                color: Colors.black54,
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        // Page indicator
        AnimatedSmoothIndicator(
          activeIndex: currentIndex,
          count: banners.length,
          effect: const ExpandingDotsEffect(
            activeDotColor: AppColors.gold,
            dotColor: AppColors.lightGray,
            dotHeight: 6,
            dotWidth: 6,
            expansionFactor: 3,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// CATEGORIES SECTION
// ─────────────────────────────────────────────────────────────
class _CategoriesSection extends StatelessWidget {
  final List<CategoryModel> categories;
  const _CategoriesSection({required this.categories});

  static const _icons = <String, IconData>{
    'anime': Icons.star_rounded,
    'movie': Icons.movie_rounded,
    'game': Icons.games_rounded,
    'custom': Icons.brush_rounded,
    'limited': Icons.diamond_rounded,
    'bestseller': Icons.trending_up_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Kategori'),
        const SizedBox(height: 12),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final cat = categories[i];
              return GestureDetector(
                onTap: () => Navigator.pushNamed(
                  context,
                  '/category',
                  arguments: cat,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        _icons[cat.id] ?? Icons.category_rounded,
                        color: AppColors.black,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 64,
                      child: Text(
                        cat.name,
                        style: theme.textTheme.labelSmall,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              )
                  .animate(delay: Duration(milliseconds: i * 50))
                  .fadeIn()
                  .slideX(begin: 0.2);
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// FLASH SALE SECTION
// ─────────────────────────────────────────────────────────────
class _FlashSaleSection extends StatelessWidget {
  final List<ProductModel> products;
  final Set<int> favoriteIds;
  final ValueChanged<int> onTap;
  final ValueChanged<int> onFavorite;

  const _FlashSaleSection({
    required this.products,
    required this.favoriteIds,
    required this.onTap,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Flash Sale',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Berakhir hari ini!',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.lightGray),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _HorizontalProductList(
          products: products,
          favoriteIds: favoriteIds,
          onTap: onTap,
          onFavorite: onFavorite,
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HORIZONTAL PRODUCT LIST
// ─────────────────────────────────────────────────────────────
class _HorizontalProductList extends StatelessWidget {
  final List<ProductModel> products;
  final Set<int> favoriteIds;
  final ValueChanged<int> onTap;
  final ValueChanged<int> onFavorite;

  const _HorizontalProductList({
    required this.products,
    required this.favoriteIds,
    required this.onTap,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 270,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final p = products[i];
          return ProductCard(
            product: p,
            isFavorite: favoriteIds.contains(p.id),
            onTap: () => onTap(p.id!),
            onFavorite: () => onFavorite(p.id!),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HOME LOADING SHIMMER
// ─────────────────────────────────────────────────────────────
class _HomeLoadingShimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LoadingShimmer(height: 180, borderRadius: 16),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LoadingShimmer(height: 24, width: 140),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 270,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 4,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, __) => LoadingShimmer(
              height: 270,
              width: 160,
              borderRadius: 16,
            ),
          ),
        ),
      ],
    );
  }
}
