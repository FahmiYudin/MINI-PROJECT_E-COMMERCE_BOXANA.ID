import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';
import '../models/user_model.dart';
import 'database_helper.dart';

// ============================================================
// SEED DATA SERVICE
// Populates the database with realistic demo data on first launch
// ============================================================

class SeedDataService {
  SeedDataService._();
  static final SeedDataService instance = SeedDataService._();

  final _db = DatabaseHelper.instance;

  Future<void> seedAll() async {
    await _seedCategories();
    await _seedProducts();
    await _seedUsers();
    await _seedReviews();
  }

  // ─── Categories ──────────────────────────────────────────

  Future<void> _seedCategories() async {
    final categories = [
      CategoryModel(id: 'anime', name: 'Anime', iconName: 'star', productCount: 15),
      CategoryModel(id: 'movie', name: 'Movie', iconName: 'movie', productCount: 5),
      CategoryModel(id: 'game', name: 'Game', iconName: 'games', productCount: 4),
      CategoryModel(id: 'custom', name: 'Custom Design', iconName: 'brush', productCount: 3),
      CategoryModel(id: 'limited', name: 'Limited Edition', iconName: 'diamond', productCount: 2),
      CategoryModel(id: 'bestseller', name: 'Best Seller', iconName: 'trending_up', productCount: 8),
    ];

    for (final c in categories) {
      await _db.insert('categories', c.toMap());
    }
  }

  // ─── Products ─────────────────────────────────────────────

  Future<void> _seedProducts() async {
    final products = _buildProducts();
    for (final p in products) {
      await _db.insert('products', p.toMap());
    }
  }

  List<ProductModel> _buildProducts() {
    final now = DateTime.now();

    return [
      // ── Naruto
      ProductModel(
        name: 'Lightbox Anime 3D Naruto',
        description:
            'Hadirkan semangat ninja Konoha ke dalam ruanganmu! Lightbox Anime 3D Naruto menampilkan karakter ikonik Naruto Uzumaki dengan aksi rasengan yang epik. Dibuat dengan teknik paper art 3D berlapis yang menghasilkan efek kedalaman visual yang memukau saat LED menyala.',
        categoryId: 'anime',
        price: 185000,
        discountPercent: 10,
        imageUrl: 'https://picsum.photos/seed/boxana1/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana1a/400/400',
          'https://picsum.photos/seed/boxana1b/400/400',
          'https://picsum.photos/seed/boxana1c/400/400',
        ],
        stock: 25,
        rating: 4.8,
        reviewCount: 124,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Naruto',
        dimension: '20 x 20 cm',
        ledColor: 'Kuning & Oranye (Multi-color)',
        createdAt: now.subtract(const Duration(days: 60)),
      ),

      // ── One Piece
      ProductModel(
        name: 'Lightbox Anime 3D One Piece',
        description:
            'Petualangan bajak laut terbaik kini hadir dalam bentuk lightbox premium! Menampilkan Monkey D. Luffy dengan Gear 5 yang legendaris. Setiap layer kertas dirancang dengan detail tinggi untuk menangkap esensi dunia Grand Line.',
        categoryId: 'anime',
        price: 195000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana2/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana2a/400/400',
          'https://picsum.photos/seed/boxana2b/400/400',
        ],
        stock: 18,
        rating: 4.9,
        reviewCount: 98,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'One Piece',
        dimension: '20 x 20 cm',
        ledColor: 'Merah & Putih (Warm White)',
        createdAt: now.subtract(const Duration(days: 55)),
      ),

      // ── Attack on Titan
      ProductModel(
        name: 'Lightbox Anime 3D Attack on Titan',
        description:
            'Rasakan ketegangan dunia Survey Corps dengan lightbox eksklusif Attack on Titan. Menampilkan Eren Yeager dalam wujud Attack Titan yang megah dengan latar tembok besar Maria. Efek bayangan 3D yang dramatis menciptakan suasana epik.',
        categoryId: 'anime',
        price: 205000,
        discountPercent: 15,
        imageUrl: 'https://picsum.photos/seed/boxana3/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana3a/400/400',
          'https://picsum.photos/seed/boxana3b/400/400',
        ],
        stock: 12,
        rating: 4.7,
        reviewCount: 87,
        isPopular: true,
        isFeatured: false,
        isFlashSale: true,
        isNew: false,
        animeName: 'Attack on Titan',
        dimension: '25 x 20 cm',
        ledColor: 'Biru & Putih (Cool White)',
        createdAt: now.subtract(const Duration(days: 45)),
      ),

      // ── Demon Slayer
      ProductModel(
        name: 'Lightbox Anime 3D Demon Slayer',
        description:
            'Keanggunan Tanjiro Kamado dan semangat pemadam iblis hadir dalam karya seni lightbox premium ini. Desain menampilkan pola air dan api khas Demon Slayer dengan gradasi warna yang memukau saat cahaya LED menerangi setiap lapisan paper art.',
        categoryId: 'anime',
        price: 210000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana4/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana4a/400/400',
          'https://picsum.photos/seed/boxana4b/400/400',
        ],
        stock: 20,
        rating: 4.9,
        reviewCount: 156,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Demon Slayer',
        dimension: '20 x 25 cm',
        ledColor: 'Merah & Biru (Dual Color)',
        createdAt: now.subtract(const Duration(days: 40)),
      ),

      // ── Solo Leveling
      ProductModel(
        name: 'Lightbox Anime 3D Solo Leveling',
        description:
            'Sung Jinwoo dan Shadow Army-nya kini hadir dalam lightbox premium yang memukau! Desain menampilkan hunter terkuat dunia dengan efek bayangan 3D berlapis yang menciptakan kedalaman visual luar biasa. Sempurna untuk kolektor manhwa.',
        categoryId: 'anime',
        price: 220000,
        discountPercent: 5,
        imageUrl: 'https://picsum.photos/seed/boxana5/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana5a/400/400',
          'https://picsum.photos/seed/boxana5b/400/400',
        ],
        stock: 15,
        rating: 4.8,
        reviewCount: 73,
        isPopular: false,
        isFeatured: true,
        isFlashSale: false,
        isNew: true,
        animeName: 'Solo Leveling',
        dimension: '20 x 20 cm',
        ledColor: 'Ungu & Biru (Purple Glow)',
        createdAt: now.subtract(const Duration(days: 10)),
      ),

      // ── Jujutsu Kaisen
      ProductModel(
        name: 'Lightbox Anime 3D Jujutsu Kaisen',
        description:
            'Dunia Jujutsu Kaisen dengan teknik kutukan dan domain expansion hadir dalam lightbox eksklusif. Menampilkan Yuji Itadori dan Ryomen Sukuna dengan efek energi kutukan biru-merah yang dramatis. Limited production dengan detail paper art tertinggi.',
        categoryId: 'anime',
        price: 215000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana6/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana6a/400/400',
          'https://picsum.photos/seed/boxana6b/400/400',
        ],
        stock: 8,
        rating: 4.9,
        reviewCount: 112,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Jujutsu Kaisen',
        dimension: '20 x 25 cm',
        ledColor: 'Biru & Merah (Curse Energy)',
        createdAt: now.subtract(const Duration(days: 35)),
      ),

      // ── Dragon Ball
      ProductModel(
        name: 'Lightbox Anime 3D Dragon Ball',
        description:
            'Kekuatan Super Saiyan God hadir dalam lightbox anime 3D yang ikonik! Menampilkan Goku Ultra Instinct dengan aura energi yang meluap. Cocok sebagai dekorasi kamar atau hadiah untuk fans Dragon Ball dari generasi manapun.',
        categoryId: 'anime',
        price: 190000,
        discountPercent: 20,
        imageUrl: 'https://picsum.photos/seed/boxana7/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana7a/400/400',
          'https://picsum.photos/seed/boxana7b/400/400',
        ],
        stock: 30,
        rating: 4.6,
        reviewCount: 89,
        isPopular: false,
        isFeatured: false,
        isFlashSale: true,
        isNew: false,
        animeName: 'Dragon Ball',
        dimension: '20 x 20 cm',
        ledColor: 'Kuning & Biru (Super Saiyan)',
        createdAt: now.subtract(const Duration(days: 70)),
      ),

      // ── Chainsaw Man
      ProductModel(
        name: 'Lightbox Anime 3D Chainsaw Man',
        description:
            'Denji si Chainsaw Devil hadir dengan desain dark dan edgy yang khas! Lightbox ini menampilkan siluet dramatis dengan gergaji dan efek darah yang distilisasi menjadi seni visual yang unik. Cocok untuk kolektor yang menyukai estetika dark anime.',
        categoryId: 'anime',
        price: 225000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana8/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana8a/400/400',
          'https://picsum.photos/seed/boxana8b/400/400',
        ],
        stock: 10,
        rating: 4.7,
        reviewCount: 64,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: true,
        animeName: 'Chainsaw Man',
        dimension: '20 x 25 cm',
        ledColor: 'Merah & Oranye (Blood Red)',
        createdAt: now.subtract(const Duration(days: 7)),
      ),

      // ── Bleach
      ProductModel(
        name: 'Lightbox Anime 3D Bleach',
        description:
            'Ichigo Kurosaki dengan Bankai Tensa Zangetsu hadir dalam lightbox premium! Desain menampilkan suasana Soul Society dengan efek reiatsu hitam dan putih yang kontras dan memukau. Koleksi sempurna untuk fans Bleach.',
        categoryId: 'anime',
        price: 195000,
        discountPercent: 10,
        imageUrl: 'https://picsum.photos/seed/boxana9/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana9a/400/400',
          'https://picsum.photos/seed/boxana9b/400/400',
        ],
        stock: 14,
        rating: 4.5,
        reviewCount: 78,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'Bleach',
        dimension: '20 x 20 cm',
        ledColor: 'Hitam & Putih (Monochrome)',
        createdAt: now.subtract(const Duration(days: 50)),
      ),

      // ── Spy x Family
      ProductModel(
        name: 'Lightbox Anime 3D Spy x Family',
        description:
            'Keluarga Forger yang menggemaskan dan penuh rahasia hadir dalam lightbox cute dan elegan! Menampilkan Loid, Yor, dan Anya dalam pose yang menghangatkan hati. Pilihan terbaik sebagai kado ulang tahun atau hadiah spesial.',
        categoryId: 'anime',
        price: 185000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana10/400/400',
        imageUrls: [
          'https://picsum.photos/seed/boxana10a/400/400',
          'https://picsum.photos/seed/boxana10b/400/400',
        ],
        stock: 22,
        rating: 4.8,
        reviewCount: 102,
        isPopular: true,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'Spy x Family',
        dimension: '20 x 20 cm',
        ledColor: 'Pink & Putih (Soft Warm)',
        createdAt: now.subtract(const Duration(days: 42)),
      ),

      // ── My Hero Academia
      ProductModel(
        name: 'Lightbox Anime 3D My Hero Academia',
        description:
            'Deku dan teman-teman UA High School hadir dalam lightbox anime 3D yang penuh semangat! Menampilkan Izuku Midoriya dengan One For All dalam aksi spektakuler. Inspirasi "Plus Ultra" yang sempurna untuk kamarmu.',
        categoryId: 'anime',
        price: 188000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana11/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana11a/400/400'],
        stock: 16,
        rating: 4.6,
        reviewCount: 55,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'My Hero Academia',
        dimension: '20 x 20 cm',
        ledColor: 'Hijau & Putih (Emerald)',
        createdAt: now.subtract(const Duration(days: 58)),
      ),

      // ── Sword Art Online
      ProductModel(
        name: 'Lightbox Anime 3D Sword Art Online',
        description:
            'Kirito dan Asuna dalam dunia Aincrad hadir dalam lightbox yang romantis dan epik! Desain menampilkan pemandangan floating castle dengan dua hero terkuat SAO. Sempurna sebagai hadiah untuk pasangan yang sama-sama menggemari SAO.',
        categoryId: 'anime',
        price: 200000,
        discountPercent: 12,
        imageUrl: 'https://picsum.photos/seed/boxana12/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana12a/400/400'],
        stock: 11,
        rating: 4.7,
        reviewCount: 67,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'Sword Art Online',
        dimension: '25 x 20 cm',
        ledColor: 'Biru & Hitam (Night Sky)',
        createdAt: now.subtract(const Duration(days: 62)),
      ),

      // ── Hunter x Hunter
      ProductModel(
        name: 'Lightbox Anime 3D Hunter x Hunter',
        description:
            'Gon dan Killua dalam petualangan hunter mereka! Lightbox ini menampilkan kedua karakter dengan Nen ability mereka masing-masing - aura petir biru Killua dan energi emas Gon yang berpendar dengan indah.',
        categoryId: 'anime',
        price: 198000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana13/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana13a/400/400'],
        stock: 9,
        rating: 4.8,
        reviewCount: 83,
        isPopular: true,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'Hunter x Hunter',
        dimension: '20 x 20 cm',
        ledColor: 'Biru & Emas (Lightning)',
        createdAt: now.subtract(const Duration(days: 48)),
      ),

      // ── Tokyo Revengers
      ProductModel(
        name: 'Lightbox Anime 3D Tokyo Revengers',
        description:
            'Takemichi Hanagaki dan Toman gang hadir dalam lightbox dengan vibes delinquent Jepang yang keren! Desain menampilkan logo Toman yang ikonik dengan latar motor dan suasana malam Tokyo yang dramatis.',
        categoryId: 'anime',
        price: 192000,
        discountPercent: 8,
        imageUrl: 'https://picsum.photos/seed/boxana14/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana14a/400/400'],
        stock: 13,
        rating: 4.5,
        reviewCount: 49,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'Tokyo Revengers',
        dimension: '20 x 25 cm',
        ledColor: 'Oranye & Hitam (Street)',
        createdAt: now.subtract(const Duration(days: 52)),
      ),

      // ── Black Clover
      ProductModel(
        name: 'Lightbox Anime 3D Black Clover',
        description:
            'Asta dengan Anti-Magic dan Grimoire lima daun hadir dalam lightbox yang memukau! Efek energi hitam Asta dan sihir khas dunia Black Clover dihadirkan dalam paper art 3D yang detail dan mengesankan.',
        categoryId: 'anime',
        price: 187000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana15/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana15a/400/400'],
        stock: 17,
        rating: 4.4,
        reviewCount: 38,
        isPopular: false,
        isFeatured: false,
        isFlashSale: true,
        isNew: false,
        animeName: 'Black Clover',
        dimension: '20 x 20 cm',
        ledColor: 'Hitam & Putih (Anti-Magic)',
        createdAt: now.subtract(const Duration(days: 65)),
      ),

      // ── Movie: Your Name
      ProductModel(
        name: 'Lightbox 3D Your Name (Kimi no Na wa)',
        description:
            'Karya masterpiece Makoto Shinkai hadir dalam lightbox paling romantis! Menampilkan Mitsuha dan Taki di bawah langit berbintang yang indah. Setiap layer paper art didesain untuk menangkap keindahan visual khas Shinkai.',
        categoryId: 'movie',
        price: 230000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana16/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana16a/400/400'],
        stock: 7,
        rating: 4.9,
        reviewCount: 145,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Your Name',
        dimension: '25 x 20 cm',
        ledColor: 'Biru & Emas (Starry Night)',
        createdAt: now.subtract(const Duration(days: 80)),
      ),

      // ── Movie: Spirited Away
      ProductModel(
        name: 'Lightbox 3D Spirited Away',
        description:
            'Dunia magis Studio Ghibli dari film Spirited Away hadir dalam lightbox yang memukau! Menampilkan Chihiro dan No-Face di jembatan ikonik dengan latar bathhouse yang penuh warna. Koleksi prestisius untuk pecinta Ghibli.',
        categoryId: 'movie',
        price: 245000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana17/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana17a/400/400'],
        stock: 5,
        rating: 5.0,
        reviewCount: 201,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Spirited Away',
        dimension: '25 x 25 cm',
        ledColor: 'Multi-color (Ghibli Magic)',
        createdAt: now.subtract(const Duration(days: 90)),
      ),

      // ── Movie: Weathering with You
      ProductModel(
        name: 'Lightbox 3D Weathering with You',
        description:
            'Kisah cinta Hodaka dan Hina di Tokyo hujan hadir dalam lightbox yang menyentuh hati! Efek cahaya matahari menembus awan menjadi visual yang indah dan emosional dalam paper art 3D berlapis.',
        categoryId: 'movie',
        price: 228000,
        discountPercent: 10,
        imageUrl: 'https://picsum.photos/seed/boxana18/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana18a/400/400'],
        stock: 8,
        rating: 4.8,
        reviewCount: 92,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'Weathering with You',
        dimension: '20 x 25 cm',
        ledColor: 'Kuning & Biru (Sunshine)',
        createdAt: now.subtract(const Duration(days: 75)),
      ),

      // ── Movie: Violet Evergarden
      ProductModel(
        name: 'Lightbox 3D Violet Evergarden',
        description:
            'Violet Evergarden, boneka post-war yang belajar memahami cinta hadir dalam lightbox paling elegan! Desain menampilkan Violet dengan mesin ketik dan surat terbang di latar bunga violet yang bermekaran.',
        categoryId: 'movie',
        price: 235000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana19/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana19a/400/400'],
        stock: 6,
        rating: 4.9,
        reviewCount: 118,
        isPopular: false,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Violet Evergarden',
        dimension: '20 x 25 cm',
        ledColor: 'Ungu & Putih (Violet)',
        createdAt: now.subtract(const Duration(days: 68)),
      ),

      // ── Movie: A Silent Voice
      ProductModel(
        name: 'Lightbox 3D A Silent Voice',
        description:
            'Koe no Katachi hadir dalam lightbox yang penuh emosi! Menampilkan Shoya dan Shoko dalam momen ikonik jembatan dengan kelopak bunga sakura beterbangan. Karya seni yang menyentuh hati.',
        categoryId: 'movie',
        price: 222000,
        discountPercent: 5,
        imageUrl: 'https://picsum.photos/seed/boxana20/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana20a/400/400'],
        stock: 9,
        rating: 4.7,
        reviewCount: 76,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'A Silent Voice',
        dimension: '20 x 20 cm',
        ledColor: 'Pink & Putih (Sakura)',
        createdAt: now.subtract(const Duration(days: 72)),
      ),

      // ── Game: Genshin Impact
      ProductModel(
        name: 'Lightbox 3D Genshin Impact',
        description:
            'Teyvat hadir dalam kamarmu! Lightbox Genshin Impact menampilkan Lumine/Aether dengan berbagai karakter populer seperti Hu Tao, Zhongli, dan Raiden Shogun. Efek elemen Vision yang berwarna-warni menjadi daya tarik utama.',
        categoryId: 'game',
        price: 240000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana21/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana21a/400/400'],
        stock: 12,
        rating: 4.8,
        reviewCount: 134,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Genshin Impact',
        dimension: '25 x 20 cm',
        ledColor: 'Multi-color (Elemental)',
        createdAt: now.subtract(const Duration(days: 38)),
      ),

      // ── Game: Honkai Star Rail
      ProductModel(
        name: 'Lightbox 3D Honkai Star Rail',
        description:
            'Petualangan luar angkasa bersama Trailblazer hadir dalam lightbox bintang yang memukau! Desain menampilkan Stelle/Caelus dengan karakter seperti Welt, Bronya, dan Seele dalam setting kosmik yang indah.',
        categoryId: 'game',
        price: 238000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana22/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana22a/400/400'],
        stock: 10,
        rating: 4.7,
        reviewCount: 67,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: true,
        animeName: 'Honkai Star Rail',
        dimension: '20 x 25 cm',
        ledColor: 'Biru & Ungu (Stellar)',
        createdAt: now.subtract(const Duration(days: 5)),
      ),

      // ── Game: Valorant
      ProductModel(
        name: 'Lightbox 3D Valorant',
        description:
            'Agent favorit Valorantmu hadir dalam lightbox gaming yang keren! Menampilkan Jett dalam aksi dengan pisau anginnya, dengan efek partikel radiant yang berpendar. Dekorasi wajib untuk gaming setup ultimate.',
        categoryId: 'game',
        price: 215000,
        discountPercent: 15,
        imageUrl: 'https://picsum.photos/seed/boxana23/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana23a/400/400'],
        stock: 8,
        rating: 4.6,
        reviewCount: 45,
        isPopular: false,
        isFeatured: false,
        isFlashSale: true,
        isNew: false,
        animeName: 'Valorant',
        dimension: '20 x 20 cm',
        ledColor: 'Merah & Putih (Radiant)',
        createdAt: now.subtract(const Duration(days: 33)),
      ),

      // ── Game: Blue Archive
      ProductModel(
        name: 'Lightbox 3D Blue Archive',
        description:
            'Kivotos dan siswi-siswi Schale hadir dalam lightbox yang imut dan colorful! Menampilkan Sensei bersama karakter favorit seperti Arona, Plana, dan Karin. Perfecto untuk penggemar gacha dan slice of life.',
        categoryId: 'game',
        price: 230000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana24/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana24a/400/400'],
        stock: 14,
        rating: 4.8,
        reviewCount: 58,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: true,
        animeName: 'Blue Archive',
        dimension: '20 x 20 cm',
        ledColor: 'Biru & Pink (Academy)',
        createdAt: now.subtract(const Duration(days: 3)),
      ),

      // ── Custom Design - Couple
      ProductModel(
        name: 'Lightbox 3D Custom Couple Anime',
        description:
            'Buat lightbox dengan karakter anime favoritmu dan pasanganmu! Kamu bisa request karakter apapun dari anime manapun dengan pose dan warna LED sesuai keinginan. Dijamin menjadi hadiah anniversary paling berkesan dan unik!',
        categoryId: 'custom',
        price: 320000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana25/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana25a/400/400'],
        stock: 50,
        rating: 4.9,
        reviewCount: 203,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Custom (Request)',
        material: 'Premium Acrylic + Paper Art 3D (Custom)',
        dimension: 'Custom (20x20 / 20x25 / 25x25 cm)',
        ledColor: 'Custom (Pilihan Bebas)',
        createdAt: now.subtract(const Duration(days: 100)),
      ),

      // ── Custom Design - Portrait
      ProductModel(
        name: 'Lightbox 3D Custom Portrait',
        description:
            'Jadikan foto dirimu atau orang tersayang sebagai karakter anime dalam lightbox! Kami mengubah foto portrait menjadi ilustrasi anime custom yang kemudian diwujudkan dalam paper art 3D yang menakjubkan.',
        categoryId: 'custom',
        price: 380000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana26/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana26a/400/400'],
        stock: 30,
        rating: 4.8,
        reviewCount: 87,
        isPopular: false,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'Custom Portrait',
        material: 'Premium Acrylic + Paper Art 3D (Custom)',
        dimension: 'Custom (20x25 / 25x25 cm)',
        ledColor: 'Custom (Pilihan Bebas)',
        createdAt: now.subtract(const Duration(days: 95)),
      ),

      // ── Custom - Birthday Special
      ProductModel(
        name: 'Lightbox 3D Custom Birthday Special',
        description:
            'Hadiah ulang tahun paling spesial! Custom lightbox dengan karakter anime favorit orang terkasih, lengkap dengan nama dan pesan ulang tahun yang diukir pada frame. Tersedia dalam box gift premium.',
        categoryId: 'custom',
        price: 350000,
        discountPercent: 10,
        imageUrl: 'https://picsum.photos/seed/boxana27/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana27a/400/400'],
        stock: 40,
        rating: 4.9,
        reviewCount: 167,
        isPopular: true,
        isFeatured: false,
        isFlashSale: false,
        isNew: false,
        animeName: 'Custom Birthday',
        material: 'Premium Acrylic + Paper Art 3D + Gift Box',
        dimension: 'Custom (20x20 / 20x25 cm)',
        ledColor: 'Custom (Pilihan Bebas)',
        createdAt: now.subtract(const Duration(days: 85)),
      ),

      // ── Limited Edition
      ProductModel(
        name: 'Lightbox 3D Limited Edition - Demon Slayer Mugen Train',
        description:
            'Edisi terbatas peringatan 3 tahun film Demon Slayer: Mugen Train! Menampilkan Rengoku Kyojuro dalam flame breathing paling epik dengan box packaging premium bertanda tangan artist. Hanya 50 unit diproduksi!',
        categoryId: 'limited',
        price: 450000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana28/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana28a/400/400'],
        stock: 3,
        rating: 5.0,
        reviewCount: 28,
        isPopular: false,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Demon Slayer: Mugen Train',
        material: 'Premium Acrylic + Handcut Paper Art 3D + Certificate',
        dimension: '30 x 25 cm',
        ledColor: 'Api Merah & Kuning (Signature Edition)',
        createdAt: now.subtract(const Duration(days: 14)),
      ),

      // ── Limited Edition 2
      ProductModel(
        name: 'Lightbox 3D Limited Edition - One Piece 25th Anniversary',
        description:
            'Peringatan 25 tahun manga One Piece dalam lightbox edisi terbatas paling prestisius! Menampilkan seluruh Straw Hat Pirates dalam satu komposisi epik. Hanya 100 unit dengan nomor seri dan sertifikat keaslian.',
        categoryId: 'limited',
        price: 550000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana29/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana29a/400/400'],
        stock: 5,
        rating: 5.0,
        reviewCount: 42,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'One Piece 25th Anniversary',
        material: 'Premium Acrylic + Handcut Paper Art 3D + Gold Certificate',
        dimension: '35 x 25 cm',
        ledColor: 'Multi-color Premium (Grand Line)',
        createdAt: now.subtract(const Duration(days: 20)),
      ),

      // ── Best Seller - Naruto Shippuden
      ProductModel(
        name: 'Lightbox 3D Naruto Shippuden - Team 7',
        description:
            'Team 7 terlengkap! Naruto, Sasuke, Sakura, dan Kakashi Sensei dalam satu lightbox ikonik. Komposisi group shot yang sempurna dengan efek Rasengan, Chidori, dan aura Sharingan yang memukau. Bestseller terlaris kami!',
        categoryId: 'bestseller',
        price: 265000,
        discountPercent: 0,
        imageUrl: 'https://picsum.photos/seed/boxana30/400/400',
        imageUrls: ['https://picsum.photos/seed/boxana30a/400/400'],
        stock: 35,
        rating: 4.9,
        reviewCount: 312,
        isPopular: true,
        isFeatured: true,
        isFlashSale: false,
        isNew: false,
        animeName: 'Naruto Shippuden',
        dimension: '30 x 25 cm',
        ledColor: 'Oranye & Biru & Merah (Team 7)',
        createdAt: now.subtract(const Duration(days: 120)),
      ),
    ];
  }

  // ─── Users ────────────────────────────────────────────────

  Future<void> _seedUsers() async {
    final dummyUsers = [
      UserModel(
        name: 'Admin Boxana',
        email: 'admin@boxana.id',
        password: 'admin123',
        phone: '081234567890',
        address: 'Jl. Anime No. 1, Jakarta Selatan',
        createdAt: DateTime.now().subtract(const Duration(days: 200)),
      ),
      UserModel(
        name: 'Demo User',
        email: 'demo@boxana.id',
        password: 'demo123',
        phone: '087654321000',
        address: 'Jl. Otaku No. 99, Bandung',
        createdAt: DateTime.now().subtract(const Duration(days: 150)),
      ),
    ];

    for (final u in dummyUsers) {
      await _db.insert('users', u.toMap());
    }
  }

  // ─── Reviews ──────────────────────────────────────────────

  Future<void> _seedReviews() async {
    final reviewData = [
      _review(1, 1, 'Riko Amelia', 4.8, 'Kualitas sangat premium! Warnanya indah banget saat LED nyala. Packaging juga aman. Rekomen banget!'),
      _review(1, 2, 'Budi Santoso', 5.0, 'Udah pesan 3x, selalu puas. Ini kado terbaik buat pacar saya yang suka Naruto. Worth it!'),
      _review(2, 1, 'Cindy Pratiwi', 4.9, 'One Piece edition ini mantap! Detail papernya rapi, LED-nya terang dan tidak panas. 5 bintang!'),
      _review(3, 2, 'Dani Kusuma', 4.7, 'AOT edition yang paling keren di antara koleksi saya. Siluet Eren Titan-nya megah banget!'),
      _review(4, 1, 'Emma Widya', 5.0, 'Demon Slayer ini cantik banget! Dual color LED biru-merahnya pas banget sama tema Tanjiro dan Inosuke.'),
      _review(16, 2, 'Fauzi Rahman', 4.9, 'Kimi no Na wa edition-nya paling romantis! Beli buat hadiah anniversary, istri suka banget!'),
      _review(17, 1, 'Gita Nirmala', 5.0, 'Spirited Away yang terindah! Warna-warninya persis seperti di film. Worth every rupiah!'),
      _review(21, 2, 'Hendra Wijaya', 4.8, 'Genshin Impact lightbox is perfect for my gaming setup! Multi-color LED-nya keren poll!'),
      _review(25, 1, 'Indah Permata', 4.9, 'Custom couple request kita sesuai banget! Proses order komunikasinya ramah dan hasilnya melebihi ekspektasi!'),
      _review(30, 2, 'Joko Setiawan', 5.0, 'Team 7 best seller ini emang layak jadi bestseller! Kualitasnya outstanding. Udah jadi dekorasi utama kamar!'),
    ];

    for (final r in reviewData) {
      await _db.insert('reviews', r);
    }
  }

  Map<String, dynamic> _review(
    int productId,
    int userId,
    String userName,
    double rating,
    String comment,
  ) =>
      {
        'product_id': productId,
        'user_id': userId,
        'user_name': userName,
        'rating': rating,
        'comment': comment,
        'created_at':
            DateTime.now().subtract(Duration(days: productId * 3)).toIso8601String(),
      };
}
