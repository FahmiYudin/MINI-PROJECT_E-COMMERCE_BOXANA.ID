
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'cubit/auth/auth_cubit.dart';
import 'cubit/cart/cart_cubit.dart';
import 'cubit/categories/categories_cubit.dart';
import 'cubit/checkout/checkout_cubit.dart';
import 'cubit/favorites/favorites_cubit.dart';
import 'cubit/orders/orders_cubit.dart';
import 'cubit/products/products_cubit.dart';
import 'cubit/theme/theme_cubit.dart';

import 'models/cart_item_model.dart';
import 'models/category_model.dart';

import 'pages/splash/splash_page.dart';
import 'pages/onboarding/onboarding_page.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/register_page.dart';
import 'pages/main_scaffold.dart';
import 'pages/product/product_detail_page.dart';
import 'pages/cart/cart_page.dart';
import 'pages/checkout/checkout_page.dart';
import 'pages/orders/orders_page.dart';
import 'pages/favorites/favorites_page.dart';
import 'pages/profile/profile_page.dart';
import 'pages/categories/category_page.dart';
import 'pages/home/search_page.dart';

import 'utils/app_theme.dart';

// ============================================================
// MAIN ENTRY POINT
// Bootstraps all Cubits, themes, locales, and routing
// ============================================================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize locale formatting for Indonesian dates & currency
  await initializeDateFormatting('id_ID', null);

  // Force portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const BoxanaApp());
}

class BoxanaApp extends StatelessWidget {
  const BoxanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()..loadTheme()),
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => ProductsCubit()),
        BlocProvider(create: (_) => CategoriesCubit()),
        BlocProvider(create: (_) => CartCubit()),
        BlocProvider(create: (_) => CheckoutCubit()),
        BlocProvider(create: (_) => OrdersCubit()),
        BlocProvider(create: (_) => FavoritesCubit()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (_, themeMode) {
          return MaterialApp(
            title: 'Boxana.id',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            initialRoute: '/',
            onGenerateRoute: _generateRoute,
          );
        },
      ),
    );
  }

  /// Centralized route generator
  Route<dynamic>? _generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      // ── Auth & Onboarding
      case '/':
        return _fade(const SplashPage());
      case '/onboarding':
        return _slide(const OnboardingPage());
      case '/login':
        return _fade(const LoginPage());
      case '/register':
        return _slide(const RegisterPage());

      // ── Main Shell
      case '/home':
        return _fade(const MainScaffold());

      // ── Search
      case '/search':
        return _slide(const SearchPage());

      // ── Product Detail
      case '/product':
        final productId = args as int;
        return _slide(ProductDetailPage(productId: productId));

      // ── Category
      case '/category':
        final category = args as CategoryModel;
        return _slide(CategoryPage(category: category));

      // ── Cart
      case '/cart':
        return _slide(const CartPage());

      // ── Checkout
      case '/checkout':
        final map = args as Map<String, dynamic>;
        return _slide(CheckoutPage(
          items: map['items'] as List<CartItemModel>,
          shippingCost: map['shippingCost'] as double,
          courierIndex: map['courierIndex'] as int,
          voucherCode: map['voucherCode'] as String?,
          voucherDiscount: map['voucherDiscount'] as double? ?? 0,
        ));

      // ── Orders
      case '/orders':
        return _slide(const OrdersPage());

      case '/order-detail':
        final orderId = args as int;
        return _slide(OrderDetailPage(orderId: orderId));

      // ── Favorites
      case '/favorites':
        return _slide(const FavoritesPage());

      // ── Profile
      case '/profile':
        return _slide(const ProfilePage());

      default:
        return _fade(const SplashPage());
    }
  }

  /// Fade page transition
  PageRoute _fade(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  /// Slide up page transition
  PageRoute _slide(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween(
          begin: const Offset(1.0, 0.0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}
