# 🏮 Boxana.id

> **Aplikasi E-Commerce Premium untuk Lightbox Anime 3D**
> Dibuat dengan Flutter · Cubit · SQLite · Material Design 3

---

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-21%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Local_DB-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Cubit](https://img.shields.io/badge/State-Cubit-FFA000?style=for-the-badge)

**Versi:** 1.0.0 &nbsp;|&nbsp; **Platform:** Android &nbsp;|&nbsp; **Bahasa:** Dart / Flutter

</div>

---

## 📖 Tentang Aplikasi

**Boxana.id** adalah aplikasi mobile e-commerce yang dirancang khusus untuk toko online **Lightbox Anime 3D** — produk lampu hias dekoratif LED premium berbentuk panel seni 3D berlapis dengan karakter anime populer.

Aplikasi ini dibangun sebagai proyek tugas mata kuliah **Mobile Programming** dengan menerapkan:
- **Clean Architecture** — pemisahan lapisan UI, logika bisnis, dan data
- **Cubit (flutter_bloc)** — manajemen state yang terstruktur
- **SQLite (sqflite)** — penyimpanan data lokal secara offline

Tampilan dirancang premium dan modern, terinspirasi dari kombinasi gaya **Apple Store**, **Tokopedia**, dan **Nike App** dengan palet warna **Hitam · Putih · Emas**.

---

## ✨ Fitur Utama

| # | Fitur | Deskripsi |
|---|-------|-----------|
| 1 | **Splash Screen** | Animasi logo dengan efek fade & scale, auto-seed database |
| 2 | **Onboarding** | 3 halaman perkenalan interaktif dengan indikator halaman |
| 3 | **Autentikasi** | Login, Register, Lupa Password (dummy), Logout, Remember Me |
| 4 | **Beranda** | Search bar, banner auto-play, flash sale, kategori, produk unggulan |
| 5 | **Kategori** | 6 kategori: Anime, Movie, Game, Custom, Limited Edition, Best Seller |
| 6 | **Detail Produk** | Galeri gambar, hero animation, spesifikasi, ulasan, rating bintang |
| 7 | **Keranjang Belanja** | Atur qty, hapus item, pilih kurir, input kode voucher, total harga |
| 8 | **Checkout** | Form pengiriman, pilihan pembayaran, ringkasan pesanan, animasi sukses |
| 9 | **Riwayat Pesanan** | Filter 5 status: Pending · Proses · Dikirim · Selesai · Batal |
| 10 | **Favorit** | Simpan & hapus produk favorit, grid tampilan |
| 11 | **Profil** | Edit profil, toggle dark mode, info kebijakan, logout |
| 12 | **Pencarian** | Real-time search berdasarkan nama produk, anime, atau deskripsi |
| 13 | **Dark Mode** | Tema gelap & terang yang tersimpan otomatis |

---

## 🗂️ Struktur Proyek

```
boxana_id/
│
├── android/                            ← Konfigurasi native Android
│   ├── app/
│   │   ├── build.gradle                ← compileSdk 36, NDK, plugin
│   │   └── src/main/
│   │       ├── AndroidManifest.xml     ← Izin INTERNET, CAMERA, dll
│   │       ├── kotlin/.../MainActivity.kt
│   │       └── res/
│   │           ├── mipmap-mdpi/        ← Icon 48×48
│   │           ├── mipmap-hdpi/        ← Icon 72×72
│   │           ├── mipmap-xhdpi/       ← Icon 96×96
│   │           ├── mipmap-xxhdpi/      ← Icon 144×144
│   │           ├── mipmap-xxxhdpi/     ← Icon 192×192
│   │           ├── mipmap-anydpi-v26/  ← Adaptive icon (Android 8+)
│   │           ├── drawable/           ← Foreground icon & splash bg
│   │           ├── values/             ← Warna & style tema (light)
│   │           └── values-night/       ← Style tema (dark)
│   ├── build.gradle                    ← Gradle root
│   ├── settings.gradle                 ← AGP 8.9.1, Kotlin 2.1.0
│   └── gradle/wrapper/
│       └── gradle-wrapper.properties   ← Gradle 8.13
│
├── assets/
│   ├── images/                         ← Placeholder gambar lokal
│   ├── icons/                          ← Icon kustom
│   └── animations/                     ← File animasi Lottie
│
├── lib/                                ← Seluruh kode Dart
│   │
│   ├── cubit/                          ← STATE MANAGEMENT
│   │   ├── auth/
│   │   │   ├── auth_cubit.dart         ← Login, register, logout, sesi
│   │   │   └── auth_state.dart         ← AuthInitial, Loading, Authenticated, Error
│   │   ├── cart/
│   │   │   ├── cart_cubit.dart         ← Tambah, kurang, hapus, clear cart
│   │   │   └── cart_state.dart         ← CartLoaded, Loading, Error
│   │   ├── categories/
│   │   │   ├── categories_cubit.dart   ← Muat daftar kategori
│   │   │   └── categories_state.dart
│   │   ├── checkout/
│   │   │   ├── checkout_cubit.dart     ← Set info pengiriman, buat pesanan
│   │   │   └── checkout_state.dart     ← CheckoutSuccess, Error, VoucherApplied
│   │   ├── favorites/
│   │   │   ├── favorites_cubit.dart    ← Toggle favorit, muat daftar
│   │   │   └── favorites_state.dart
│   │   ├── orders/
│   │   │   ├── orders_cubit.dart       ← Muat riwayat & detail pesanan
│   │   │   └── orders_state.dart
│   │   ├── products/
│   │   │   ├── products_cubit.dart     ← Home, kategori, search, detail
│   │   │   └── products_state.dart     ← HomeProductsLoaded, DetailLoaded, dll
│   │   └── theme/
│   │       └── theme_cubit.dart        ← Toggle dark/light mode
│   │
│   ├── models/                         ← DATA MODELS
│   │   ├── user_model.dart             ← UserModel + toMap/fromMap
│   │   ├── product_model.dart          ← ProductModel + computed price
│   │   ├── category_model.dart         ← CategoryModel
│   │   ├── cart_item_model.dart        ← CartItemModel + subtotal
│   │   ├── order_model.dart            ← OrderModel + OrderDetailModel
│   │   ├── review_model.dart           ← ReviewModel
│   │   └── favorite_model.dart         ← FavoriteModel
│   │
│   ├── pages/                          ← SEMUA HALAMAN UI
│   │   ├── splash/
│   │   │   └── splash_page.dart        ← Animasi logo, seed DB, cek sesi
│   │   ├── onboarding/
│   │   │   └── onboarding_page.dart    ← 3 slide, PageController, indicator
│   │   ├── auth/
│   │   │   ├── login_page.dart         ← Form login + validasi
│   │   │   └── register_page.dart      ← Form register + validasi
│   │   ├── home/
│   │   │   ├── home_page.dart          ← Banner, kategori, flash sale, produk
│   │   │   └── search_page.dart        ← Real-time search
│   │   ├── categories/
│   │   │   └── category_page.dart      ← Grid produk per kategori
│   │   ├── product/
│   │   │   └── product_detail_page.dart ← Galeri, tab, review, beli
│   │   ├── cart/
│   │   │   └── cart_page.dart          ← Item list, voucher, kurir, total
│   │   ├── checkout/
│   │   │   └── checkout_page.dart      ← Form, kurir, bayar, sukses
│   │   ├── orders/
│   │   │   └── orders_page.dart        ← Tab status + detail pesanan
│   │   ├── favorites/
│   │   │   └── favorites_page.dart     ← Grid produk favorit
│   │   ├── profile/
│   │   │   └── profile_page.dart       ← Edit profil, dark mode, logout
│   │   └── main_scaffold.dart          ← Bottom navigation shell
│   │
│   ├── services/                       ← DATABASE & REPOSITORY
│   │   ├── database_helper.dart        ← SQLite core: buat tabel, CRUD
│   │   ├── seed_data_service.dart      ← 30 produk + 6 kategori + user dummy
│   │   ├── auth_repository.dart        ← Login, register, sesi SharedPrefs
│   │   ├── product_repository.dart     ← Query produk & kategori
│   │   ├── cart_repository.dart        ← CRUD keranjang belanja
│   │   ├── order_repository.dart       ← Buat & ambil pesanan
│   │   └── favorites_repository.dart   ← Toggle & list favorit
│   │
│   ├── widgets/                        ← REUSABLE WIDGETS
│   │   ├── product_card.dart           ← Kartu produk dengan hero animation
│   │   └── common_widgets.dart         ← GoldButton, EmptyState, SectionHeader,
│   │                                      LoadingShimmer, RatingStars, GlassCard
│   │
│   ├── utils/                          ← UTILITAS
│   │   ├── app_constants.dart          ← Konstanta: DB name, voucher, kurir
│   │   ├── app_theme.dart              ← Tema light & dark + AppColors
│   │   └── formatters.dart             ← Format Rupiah, tanggal, rating
│   │
│   └── main.dart                       ← Entry point: semua BlocProvider + routing
│
├── pubspec.yaml                        ← Dependency list
└── README.md                           ← Dokumen ini
```

---

## 🛠️ Teknologi & Dependency

### Core Framework
| Package | Versi | Kegunaan |
|---------|-------|----------|
| `flutter` | SDK | Framework UI utama |
| `dart` | SDK | Bahasa pemrograman |

### State Management
| Package | Versi | Kegunaan |
|---------|-------|----------|
| `flutter_bloc` | ^8.1.3 | BlocProvider, BlocBuilder, BlocConsumer |
| `bloc` | ^8.1.2 | Core bloc library |

### Database & Storage
| Package | Versi | Kegunaan |
|---------|-------|----------|
| `sqflite` | ^2.3.0 | SQLite database lokal |
| `path` | ^1.8.3 | Path database di device |
| `shared_preferences` | ^2.2.2 | Simpan sesi login & dark mode |

### UI & Animasi
| Package | Versi | Kegunaan |
|---------|-------|----------|
| `flutter_animate` | ^4.3.0 | Animasi fade, scale, slide, shimmer |
| `smooth_page_indicator` | ^1.1.0 | Dot indicator banner & onboarding |
| `cached_network_image` | ^3.3.0 | Load & cache gambar dari internet |
| `shimmer` | ^3.0.0 | Loading skeleton placeholder |
| `lottie` | ^2.7.0 | Animasi JSON vector (opsional) |
| `animations` | ^2.0.8 | Page transition tambahan |

### Utilitas
| Package | Versi | Kegunaan |
|---------|-------|----------|
| `intl` | ^0.18.1 | Format Rupiah & tanggal Indonesia |
| `uuid` | ^4.2.1 | Generate ID unik |
| `image_picker` | ^1.0.4 | Pilih foto profil |
| `permission_handler` | ^11.1.0 | Request izin kamera/galeri |
| `cupertino_icons` | ^1.0.2 | Icon iOS style |

### Konfigurasi Android
| Komponen | Versi |
|----------|-------|
| Android Gradle Plugin (AGP) | 8.9.1 |
| Gradle | 8.13 |
| Kotlin | 2.1.0 |
| compileSdk / targetSdk | 36 |
| minSdkVersion | 21 (Android 5.0+) |
| NDK | 28.2.13676358 |

## 🔑 Akun Demo

Dua akun sudah otomatis dibuat saat pertama kali aplikasi dijalankan:

| Email | Password | Keterangan |
|-------|----------|------------|
| `demo@boxana.id` | `demo123` | Akun utama untuk demo |
| `admin@boxana.id` | `admin123` | Akun admin dummy |

Atau buat akun baru sendiri via halaman **Register**.

---

## 🎟️ Kode Voucher

Gunakan kode berikut di halaman Keranjang Belanja:

| Kode Voucher | Jenis Diskon | Keterangan |
|--------------|-------------|------------|
| `BOXANA10` | 10% | Diskon 10% dari subtotal |
| `NEWUSER20` | Rp20.000 | Potongan langsung Rp20.000 |
| `ANIME15` | 15% | Diskon 15% dari subtotal |

---

## 🚚 Pilihan Kurir

| Kurir | Harga | Estimasi |
|-------|-------|----------|
| JNE Reguler | Rp15.000 | 3–5 hari |
| JNE YES | Rp25.000 | 1–2 hari |
| J&T Express | Rp12.000 | 3–4 hari |
| SiCepat Reguler | Rp13.000 | 3–4 hari |
| Anteraja Same Day | Rp35.000 | Hari ini |

---

## 🗄️ Skema Database SQLite

Database bernama `boxana.db` dengan 9 tabel:

```sql
-- Akun pengguna
users (id, name, email, password, phone, address, photo_path, created_at)

-- 30 produk Lightbox Anime 3D
products (id, name, description, category_id, price, discount_percent,
          image_url, image_urls, stock, rating, review_count,
          is_popular, is_featured, is_flash_sale, is_new,
          anime_name, material, dimension, led_color, created_at)

-- 6 kategori produk
categories (id, name, icon_name, image_url, product_count)

-- Produk favorit user
favorites (id, user_id, product_id, created_at)

-- Keranjang belanja
cart (id, user_id, product_id, quantity)

-- Header pesanan
orders (id, order_code, user_id, subtotal, shipping_cost, discount,
        grand_total, status, customer_name, customer_phone,
        shipping_address, courier, payment_method, voucher_code, created_at)

-- Rincian item per pesanan
order_details (id, order_id, product_id, product_name, product_image_url,
               quantity, price, discount_percent)

-- Ulasan produk
reviews (id, product_id, user_id, user_name, user_photo, rating,
         comment, created_at)

-- Wishlist (cadangan)
wishlist (id, user_id, product_id, note, created_at)
```

Data dummy di-seed otomatis saat pertama kali install:
- **30 produk** Lightbox Anime 3D (Naruto, One Piece, AOT, Demon Slayer, dll)
- **6 kategori** (Anime, Movie, Game, Custom Design, Limited Edition, Best Seller)
- **2 akun** pengguna demo
- **10 ulasan** produk

---

## 🔄 Arsitektur & Alur Data

```
┌──────────────────────────────────────────────────────┐
│                   UI LAYER (Pages)                    │
│  Splash → Onboarding → Login → Home → Detail → Cart  │
└────────────────────┬─────────────────────────────────┘
                     │ context.read<Cubit>().method()
┌────────────────────▼─────────────────────────────────┐
│              STATE LAYER (Cubit)                      │
│  AuthCubit · ProductsCubit · CartCubit · dll (8 total)│
└────────────────────┬─────────────────────────────────┘
                     │ repository.method()
┌────────────────────▼─────────────────────────────────┐
│           DATA LAYER (Repository)                     │
│  AuthRepo · ProductRepo · CartRepo · OrderRepo · dll  │
└────────────────────┬─────────────────────────────────┘
                     │ DatabaseHelper.query/insert/update
┌────────────────────▼─────────────────────────────────┐
│              DATABASE (SQLite)                        │
│              boxana.db · 9 tabel                      │
└──────────────────────────────────────────────────────┘
```

### Contoh Alur: Tambah ke Keranjang

1. User tap tombol di `product_detail_page.dart`
2. Memanggil `context.read<CartCubit>().addToCart(userId, productId)`
3. `CartCubit` memanggil `CartRepository.addToCart()`
4. `CartRepository` jalankan `INSERT` ke tabel `cart` di SQLite
5. `CartCubit` emit `CartLoaded` dengan data terbaru
6. Badge angka di ikon keranjang langsung update otomatis

---

## 📱 Alur Penggunaan Aplikasi

```
Buka App
  └─► Splash Screen (2 detik, seed database)
        ├─► [Pertama kali] Onboarding 3 Slide
        │       └─► Login / Register
        └─► [Sudah login] Langsung ke Beranda
                └─► Beranda
                      ├─► Banner Promo (auto-play)
                      ├─► Kategori → Daftar Produk Kategori
                      ├─► Flash Sale / Produk Unggulan
                      │       └─► Detail Produk
                      │             ├─► Tambah ke Keranjang
                      │             │       └─► Keranjang
                      │             │             ├─► Input Voucher
                      │             │             ├─► Pilih Kurir
                      │             │             └─► Checkout
                      │             │                   └─► Pesanan Berhasil!
                      │             └─► Favorit ♥
                      ├─► Pencarian (ketik nama anime)
                      └─► Bottom Navigation
                            ├─► Kategori
                            ├─► Favorit
                            ├─► Riwayat Pesanan
                            └─► Profil (dark mode, edit, logout)
```

---

## 🎨 Desain & Tema

### Palet Warna

| Warna | Hex | Penggunaan |
|-------|-----|------------|
| **Hitam** | `#0A0A0A` | Background utama, teks |
| **Emas** | `#D4AF37` | Aksen utama, tombol, icon aktif |
| **Emas Muda** | `#E8C84B` | Hover state, highlight |
| **Abu Gelap** | `#1A1A1A` | Surface dark mode |
| **Putih** | `#FFFFFF` | Background light mode |

### Sistem Animasi

- **Hero Animation** — gambar produk "terbang" saat buka detail
- **Fade + Scale** — muncul dengan efek masuk halus di setiap halaman
- **Slide Transition** — perpindahan halaman kiri-kanan
- **Auto-play Banner** — banner geser otomatis setiap 4 detik
- **Loading Shimmer** — skeleton loading saat data dimuat
- **Gold Button Glow** — efek cahaya emas pada tombol utama

### Komponen Reusable

| Widget | File | Kegunaan |
|--------|------|----------|
| `ProductCard` | `product_card.dart` | Kartu produk di semua listing |
| `GoldButton` | `common_widgets.dart` | Tombol utama gradasi emas |
| `OutlinedDarkButton` | `common_widgets.dart` | Tombol outline sekunder |
| `SectionHeader` | `common_widgets.dart` | Header seksi + "Lihat Semua" |
| `EmptyState` | `common_widgets.dart` | Tampilan data kosong |
| `LoadingShimmer` | `common_widgets.dart` | Skeleton loading |
| `RatingStars` | `common_widgets.dart` | Bintang rating produk |
| `GlassCard` | `common_widgets.dart` | Kartu efek kaca (glassmorphism) |


## 🔮 Saran Pengembangan Selanjutnya

1. **Backend API** — Hubungkan ke REST API / Firebase Firestore untuk data real
2. **Payment Gateway** — Integrasi Midtrans atau Xendit untuk pembayaran sungguhan
3. **Push Notification** — Firebase Cloud Messaging (FCM) untuk update status pesanan
4. **Upload Gambar** — Upload foto profil & referensi custom design ke server
5. **Live Chat** — Fitur chat antara pembeli dan admin toko
6. **Tracking Resi** — Integrasi API kurir untuk lacak paket real-time
7. **Unit Testing** — Coverage test untuk semua Cubit menggunakan `bloc_test`
8. **Wishlist Aktif** — Aktifkan tabel `wishlist` yang sudah disiapkan
9. **Multi-bahasa** — Tambahkan Bahasa Inggris dengan `flutter_localizations`
10. **Admin Panel Web** — Dashboard web untuk kelola produk, stok, dan pesanan

---

## 👨‍💻 Informasi Proyek

| Keterangan | Detail |
|------------|--------|
| **Nama Aplikasi** | Boxana.id |
| **Jenis Proyek** | Tugas Mata Kuliah Mobile Programming |
| **Platform** | Android (Flutter) |
| **Bahasa** | Dart |
| **Versi** | 1.0.0 |
| **Min Android** | API 21 (Android 5.0 Lollipop) |
| **Target Android** | API 36 (Android 16) |

---

## 📄 Lisensi

Proyek ini dibuat untuk keperluan **tugas akademik mata kuliah Mobile Programming**. Bebas digunakan dan dikembangkan lebih lanjut untuk keperluan pembelajaran dan portofolio pribadi.

---

<div align="center">

**Dibuat dengan ❤️ menggunakan Flutter**

*Boxana.id — Premium Lightbox Anime 3D*

</div>
