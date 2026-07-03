// ============================================================
// APP CONSTANTS
// Central file for all app-wide constants
// ============================================================

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Boxana.id';
  static const String appTagline = 'Premium Anime Lightbox 3D';
  static const String appVersion = '1.0.0';

  // Database
  static const String dbName = 'boxana.db';
  static const int dbVersion = 1;

  // SharedPreferences Keys
  static const String keyIsFirstLaunch = 'is_first_launch';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyRememberMe = 'remember_me';
  static const String keyIsDarkMode = 'is_dark_mode';

  // Product Categories
  static const String categoryAnime = 'Anime';
  static const String categoryMovie = 'Movie';
  static const String categoryGame = 'Game';
  static const String categoryCustom = 'Custom Design';
  static const String categoryLimited = 'Limited Edition';
  static const String categoryBestSeller = 'Best Seller';

  // Order Status
  static const String statusPending = 'Pending';
  static const String statusProcessing = 'Processing';
  static const String statusShipped = 'Shipped';
  static const String statusCompleted = 'Completed';
  static const String statusCancelled = 'Cancelled';

  // Payment Methods
  static const List<String> paymentMethods = [
    'Transfer Bank BCA',
    'Transfer Bank Mandiri',
    'GoPay',
    'OVO',
    'DANA',
    'ShopeePay',
    'COD (Cash on Delivery)',
  ];

  // Courier Options
  static const List<Map<String, dynamic>> couriers = [
    {'name': 'JNE Reguler', 'price': 15000, 'estimate': '3-5 hari'},
    {'name': 'JNE YES', 'price': 25000, 'estimate': '1-2 hari'},
    {'name': 'J&T Express', 'price': 12000, 'estimate': '3-4 hari'},
    {'name': 'SiCepat Reguler', 'price': 13000, 'estimate': '3-4 hari'},
    {'name': 'Anteraja Same Day', 'price': 35000, 'estimate': 'Hari ini'},
  ];

  // Vouchers
  static const List<Map<String, dynamic>> vouchers = [
    {'code': 'BOXANA10', 'discount': 10, 'type': 'percent', 'label': '10% Off'},
    {'code': 'NEWUSER20', 'discount': 20000, 'type': 'fixed', 'label': 'Rp20.000 Off'},
    {'code': 'ANIME15', 'discount': 15, 'type': 'percent', 'label': '15% Off'},
  ];

  // Placeholder image URLs using picsum with deterministic seeds
  static String productImageUrl(int seed) =>
      'https://picsum.photos/seed/boxana$seed/400/400';

  static String bannerImageUrl(int seed) =>
      'https://picsum.photos/seed/banner$seed/800/400';
}
