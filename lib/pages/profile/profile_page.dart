import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/theme/theme_cubit.dart';
import '../../models/user_model.dart';
import '../../utils/app_theme.dart';
import '../../widgets/common_widgets.dart';

// ============================================================
// PROFILE PAGE
// User info, settings, dark mode toggle, logout
// ============================================================

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auth = context.watch<AuthCubit>().state;
    final user = auth is AuthAuthenticated ? auth.user : null;

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Profil Saya'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(
                        colors: [AppColors.darkGray, AppColors.black],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : const LinearGradient(
                        colors: [AppColors.white, AppColors.offWhite],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
              ),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.goldGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.4),
                          blurRadius: 20,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        user != null ? user.name[0].toUpperCase() : 'G',
                        style: const TextStyle(
                          color: AppColors.black,
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),

                  const SizedBox(height: 14),

                  Text(
                    user?.name ?? 'Guest',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 4),

                  Text(
                    user?.email ?? '-',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: AppColors.lightGray),
                  ).animate().fadeIn(delay: 300.ms),

                  if (user?.phone != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      user!.phone!,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: AppColors.lightGray),
                    ).animate().fadeIn(delay: 350.ms),
                  ],

                  const SizedBox(height: 20),

                  // Edit Profile button
                  OutlinedButton.icon(
                    onPressed: () =>
                        _showEditProfile(context, user),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit Profil'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.gold,
                      side: const BorderSide(color: AppColors.gold),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                    ),
                  ).animate().fadeIn(delay: 400.ms),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Menu Sections
            _MenuSection(
              title: 'Aktivitas',
              items: [
                _MenuItem(
                  icon: Icons.receipt_long_outlined,
                  label: 'Pesanan Saya',
                  onTap: () => Navigator.pushNamed(context, '/orders'),
                ),
                _MenuItem(
                  icon: Icons.favorite_outline,
                  label: 'Favorit Saya',
                  onTap: () => Navigator.pushNamed(context, '/favorites'),
                ),
              ],
            ),

            _MenuSection(
              title: 'Pengaturan',
              items: [
                _MenuItem(
                  icon: Icons.dark_mode_outlined,
                  label: 'Mode Gelap',
                  trailing: BlocBuilder<ThemeCubit, ThemeMode>(
                    builder: (_, mode) => Switch(
                      value: mode == ThemeMode.dark,
                      onChanged: (_) =>
                          context.read<ThemeCubit>().toggleTheme(),
                      activeColor: AppColors.gold,
                    ),
                  ),
                  onTap: () => context.read<ThemeCubit>().toggleTheme(),
                ),
                _MenuItem(
                  icon: Icons.notifications_outlined,
                  label: 'Notifikasi',
                  onTap: () => showSnackBar(context, 'Pengaturan notifikasi akan segera hadir'),
                ),
                _MenuItem(
                  icon: Icons.language_outlined,
                  label: 'Bahasa',
                  trailing: const Text('Indonesia',
                      style: TextStyle(
                          color: AppColors.lightGray, fontSize: 13)),
                  onTap: () => showSnackBar(context, 'Hanya tersedia dalam Bahasa Indonesia'),
                ),
              ],
            ),

            _MenuSection(
              title: 'Informasi',
              items: [
                _MenuItem(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Kebijakan Privasi',
                  onTap: () => _showInfoDialog(context, 'Kebijakan Privasi',
                      'Boxana.id berkomitmen menjaga privasi data pengguna. Data pribadi Anda hanya digunakan untuk keperluan transaksi dan tidak akan dibagikan kepada pihak ketiga tanpa persetujuan Anda.'),
                ),
                _MenuItem(
                  icon: Icons.description_outlined,
                  label: 'Syarat & Ketentuan',
                  onTap: () => _showInfoDialog(context, 'Syarat & Ketentuan',
                      'Dengan menggunakan aplikasi Boxana.id, Anda menyetujui syarat dan ketentuan yang berlaku. Boxana.id berhak mengubah syarat dan ketentuan sewaktu-waktu dengan pemberitahuan terlebih dahulu.'),
                ),
                _MenuItem(
                  icon: Icons.info_outline,
                  label: 'Tentang Aplikasi',
                  trailing: const Text('v1.0.0',
                      style: TextStyle(
                          color: AppColors.lightGray, fontSize: 13)),
                  onTap: () => _showInfoDialog(context, 'Boxana.id v1.0.0',
                      'Boxana.id adalah toko online premium untuk produk Lightbox Anime 3D. Dibuat dengan ❤️ menggunakan Flutter & Firebase.\n\nDikembangkan sebagai proyek Mobile Programming.'),
                ),
              ],
            ),

            // ── Logout Button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout_rounded, color: Colors.red),
                label: const Text('Keluar',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  side: BorderSide(color: Colors.red.withOpacity(0.5)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ).animate().fadeIn(delay: 400.ms),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar Akun',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text('Apakah kamu yakin ingin keluar dari Boxana.id?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthCubit>().logout();
              Navigator.pushNamedAndRemoveUntil(
                  context, '/login', (route) => false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(
      BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(content,
            style: const TextStyle(height: 1.6, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup',
                style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }

  void _showEditProfile(BuildContext context, UserModel? user) {
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone ?? '');
    final addressCtrl = TextEditingController(text: user.address ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<AuthCubit>(),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkGray
                : AppColors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
              24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.lightGray,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Edit Profil',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'Nama Lengkap',
                    prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Nomor HP',
                    prefixIcon: Icon(Icons.phone_outlined)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: 'Alamat',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    alignLabelWithHint: true),
              ),
              const SizedBox(height: 24),
              GoldButton(
                label: 'Simpan Perubahan',
                onPressed: () {
                  context.read<AuthCubit>().updateProfile(
                        user.copyWith(
                          name: nameCtrl.text.trim(),
                          phone: phoneCtrl.text.trim(),
                          address: addressCtrl.text.trim(),
                        ),
                      );
                  Navigator.pop(context);
                  showSnackBar(context, 'Profil berhasil diperbarui! ✅');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Menu Section
class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;

  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.lightGray, letterSpacing: 1)),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight),
          ),
          child: Column(
            children: items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast)
                    const Divider(height: 1, indent: 56),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ── Menu Item
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.gold.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.gold, size: 20),
      ),
      title: Text(label,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
      trailing: trailing ??
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.lightGray),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }
}
