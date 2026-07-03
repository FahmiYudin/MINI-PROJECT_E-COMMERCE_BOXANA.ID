import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/cart/cart_cubit.dart';
import '../../models/cart_item_model.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common_widgets.dart';

// ============================================================
// CART PAGE
// Full shopping cart with quantity controls, voucher, totals
// ============================================================

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _voucherCtrl = TextEditingController();
  String? _appliedVoucher;
  double _voucherDiscount = 0;
  int _selectedCourierIndex = 0;

  double get _shippingCost =>
      (AppConstants.couriers[_selectedCourierIndex]['price'] as int).toDouble();

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  void _loadCart() {
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<CartCubit>().loadCart(auth.user.id!);
    }
  }

  void _applyVoucher(double subtotal) {
    final code = _voucherCtrl.text.trim().toUpperCase();
    for (final v in AppConstants.vouchers) {
      if (v['code'] == code) {
        setState(() {
          _appliedVoucher = code;
          if (v['type'] == 'percent') {
            _voucherDiscount = subtotal * (v['discount'] as int) / 100;
          } else {
            _voucherDiscount = (v['discount'] as int).toDouble();
          }
        });
        showSnackBar(context, 'Voucher berhasil diterapkan! 🎉');
        return;
      }
    }
    showSnackBar(context, 'Kode voucher tidak valid', isError: true);
  }

  void _removeVoucher() {
    setState(() {
      _appliedVoucher = null;
      _voucherDiscount = 0;
      _voucherCtrl.clear();
    });
  }

  @override
  void dispose() {
    _voucherCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (_, state) {
              if (state is CartLoaded && state.items.isNotEmpty) {
                return TextButton(
                  onPressed: () {
                    final auth = context.read<AuthCubit>().state;
                    if (auth is AuthAuthenticated) {
                      context.read<CartCubit>().clearCart(auth.user.id!);
                    }
                  },
                  child: const Text('Hapus Semua',
                      style: TextStyle(color: Colors.red, fontSize: 13)),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (_, state) {
          if (state is CartLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.gold));
          }

          if (state is CartLoaded && state.items.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Keranjang Kosong',
              message: 'Belum ada produk di keranjangmu.\nYuk, mulai belanja!',
              actionLabel: 'Mulai Belanja',
              onAction: () => Navigator.pop(context),
            );
          }

          if (state is CartLoaded) {
            final subtotal = state.total;
            final grandTotal =
                subtotal + _shippingCost - _voucherDiscount;

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Cart Items
                        ...state.items
                            .map((item) => _CartItemCard(
                                  item: item,
                                  onIncrease: () {
                                    final auth = context
                                        .read<AuthCubit>()
                                        .state;
                                    if (auth is AuthAuthenticated) {
                                      context.read<CartCubit>().increaseQuantity(
                                          auth.user.id!, item);
                                    }
                                  },
                                  onDecrease: () {
                                    final auth = context
                                        .read<AuthCubit>()
                                        .state;
                                    if (auth is AuthAuthenticated) {
                                      context.read<CartCubit>().decreaseQuantity(
                                          auth.user.id!, item);
                                    }
                                  },
                                  onRemove: () {
                                    final auth = context
                                        .read<AuthCubit>()
                                        .state;
                                    if (auth is AuthAuthenticated) {
                                      context
                                          .read<CartCubit>()
                                          .removeItem(auth.user.id!, item.id!);
                                    }
                                  },
                                ))
                            .toList(),

                        const SizedBox(height: 16),

                        // ── Courier Selection
                        _SectionCard(
                          title: 'Pilih Kurir',
                          child: Column(
                            children: List.generate(
                              AppConstants.couriers.length,
                              (i) {
                                final c = AppConstants.couriers[i];
                                return RadioListTile<int>(
                                  value: i,
                                  groupValue: _selectedCourierIndex,
                                  onChanged: (v) =>
                                      setState(() => _selectedCourierIndex = v!),
                                  activeColor: AppColors.gold,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(c['name'] as String,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w600)),
                                  subtitle: Text(c['estimate'] as String,
                                      style: theme.textTheme.bodySmall),
                                  secondary: Text(
                                    Formatters.currency(c['price'] as int),
                                    style: const TextStyle(
                                        color: AppColors.gold,
                                        fontWeight: FontWeight.w700),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ── Voucher
                        _SectionCard(
                          title: 'Voucher',
                          child: _appliedVoucher != null
                              ? Row(
                                  children: [
                                    const Icon(Icons.discount_outlined,
                                        color: AppColors.gold, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(_appliedVoucher!,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.gold)),
                                          Text(
                                              'Hemat ${Formatters.currency(_voucherDiscount)}',
                                              style: theme.textTheme.bodySmall),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                        onPressed: _removeVoucher,
                                        child: const Text('Hapus',
                                            style: TextStyle(
                                                color: Colors.red))),
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _voucherCtrl,
                                        textCapitalization:
                                            TextCapitalization.characters,
                                        decoration: const InputDecoration(
                                          hintText: 'Masukkan kode voucher',
                                          prefixIcon: Icon(
                                              Icons.discount_outlined,
                                              size: 18),
                                          contentPadding: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      onPressed: () =>
                                          _applyVoucher(subtotal),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.gold,
                                        foregroundColor: AppColors.black,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 14),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                      ),
                                      child: const Text('Pakai',
                                          style: TextStyle(
                                              fontWeight: FontWeight.w700)),
                                    ),
                                  ],
                                ),
                        ),

                        const SizedBox(height: 12),

                        // ── Voucher hints
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Wrap(
                            spacing: 8,
                            children: AppConstants.vouchers.map((v) {
                              return GestureDetector(
                                onTap: () {
                                  _voucherCtrl.text = v['code'] as String;
                                },
                                child: Chip(
                                  label: Text('${v['code']} • ${v['label']}',
                                      style: const TextStyle(fontSize: 11)),
                                  backgroundColor: AppColors.gold.withOpacity(0.1),
                                  side: BorderSide(
                                      color: AppColors.gold.withOpacity(0.4)),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ── Price Summary
                        _SectionCard(
                          title: 'Ringkasan Pembayaran',
                          child: Column(
                            children: [
                              _PriceRow('Subtotal (${state.itemCount} item)',
                                  Formatters.currency(subtotal), theme),
                              _PriceRow(
                                  'Ongkos Kirim',
                                  Formatters.currency(_shippingCost),
                                  theme),
                              if (_voucherDiscount > 0)
                                _PriceRow(
                                    'Diskon Voucher',
                                    '- ${Formatters.currency(_voucherDiscount)}',
                                    theme,
                                    isDiscount: true),
                              const Divider(height: 20),
                              _PriceRow(
                                  'Total Pembayaran',
                                  Formatters.currency(grandTotal),
                                  theme,
                                  isTotal: true),
                            ],
                          ),
                        ),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),

                // ── Checkout Button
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Total',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: AppColors.lightGray)),
                          Text(
                            Formatters.currency(grandTotal),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: isDark ? AppColors.gold : AppColors.black,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GoldButton(
                          label: 'Checkout',
                          icon: Icons.shopping_bag_outlined,
                          onPressed: () => Navigator.pushNamed(
                            context,
                            '/checkout',
                            arguments: {
                              'items': state.items,
                              'shippingCost': _shippingCost,
                              'courierIndex': _selectedCourierIndex,
                              'voucherCode': _appliedVoucher,
                              'voucherDiscount': _voucherDiscount,
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// ── Cart Item Card
class _CartItemCard extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final product = item.product!;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              product.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 80,
                height: 80,
                color: AppColors.mediumGray,
                child: const Icon(Icons.image_outlined,
                    color: AppColors.lightGray),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(
                  Formatters.currency(product.discountedPrice),
                  style: TextStyle(
                    color: isDark ? AppColors.gold : AppColors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Quantity Controls
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          _QtyButton(Icons.remove, onDecrease),
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('${item.quantity}',
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700)),
                          ),
                          _QtyButton(Icons.add, onIncrease),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.red, size: 20),
                      onPressed: onRemove,
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 16, color: AppColors.gold),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;
  final bool isTotal;
  final bool isDiscount;

  const _PriceRow(this.label, this.value, this.theme,
      {this.isTotal = false, this.isDiscount = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label,
              style: isTotal
                  ? theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700)
                  : theme.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.lightGray)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
              fontSize: isTotal ? 16 : 14,
              color: isDiscount
                  ? AppColors.success
                  : isTotal
                      ? AppColors.gold
                      : null,
            ),
          ),
        ],
      ),
    );
  }
}
