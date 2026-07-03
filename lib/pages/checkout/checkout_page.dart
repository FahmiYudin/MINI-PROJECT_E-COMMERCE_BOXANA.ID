import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/cart/cart_cubit.dart';
import '../../cubit/checkout/checkout_cubit.dart';
import '../../models/cart_item_model.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common_widgets.dart';

// ============================================================
// CHECKOUT PAGE
// Customer info, shipping, payment, order summary & success
// ============================================================

class CheckoutPage extends StatefulWidget {
  final List<CartItemModel> items;
  final double shippingCost;
  final int courierIndex;
  final String? voucherCode;
  final double voucherDiscount;

  const CheckoutPage({
    super.key,
    required this.items,
    required this.shippingCost,
    required this.courierIndex,
    this.voucherCode,
    this.voucherDiscount = 0,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  int _selectedCourierIndex = 0;
  int _selectedPaymentIndex = 0;
  late double _shippingCost;

  double get _subtotal =>
      widget.items.fold(0, (s, i) => s + i.subtotal);
  double get _grandTotal =>
      _subtotal + _shippingCost - widget.voucherDiscount;

  @override
  void initState() {
    super.initState();
    _selectedCourierIndex = widget.courierIndex;
    _shippingCost = widget.shippingCost;

    // Pre-fill from auth user
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      _nameCtrl.text = auth.user.name;
      _phoneCtrl.text = auth.user.phone ?? '';
      _addressCtrl.text = auth.user.address ?? '';
    }

    context.read<CheckoutCubit>().reset();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _placeOrder() {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;

    final cubit = context.read<CheckoutCubit>();
    cubit.setCustomerInfo(_nameCtrl.text.trim(), _phoneCtrl.text.trim());
    cubit.setAddress(_addressCtrl.text.trim());
    cubit.setCourier(
      AppConstants.couriers[_selectedCourierIndex]['name'] as String,
      _shippingCost,
    );
    cubit.setPayment(AppConstants.paymentMethods[_selectedPaymentIndex]);

    cubit.placeOrder(auth.user.id!, widget.items);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listener: (context, state) {
        if (state is CheckoutSuccess) {
          // Clear cart
          final auth = context.read<AuthCubit>().state;
          if (auth is AuthAuthenticated) {
            context.read<CartCubit>().clearCart(auth.user.id!);
          }
        }
        if (state is CheckoutError) {
          showSnackBar(context, state.message, isError: true);
        }
      },
      builder: (context, state) {
        if (state is CheckoutSuccess) {
          return _SuccessPage(
            orderCode: state.orderCode,
            grandTotal: state.grandTotal,
          );
        }

        final isLoading = state is CheckoutPlacing;

        return Scaffold(
          backgroundColor: isDark ? AppColors.black : AppColors.offWhite,
          appBar: AppBar(
            title: const Text('Checkout'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Customer Info
                  _SectionTitle('Informasi Penerima'),
                  _Card(
                    isDark: isDark,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Nama wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Nomor HP',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Nomor HP wajib diisi'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Alamat Lengkap',
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 40),
                              child: Icon(Icons.location_on_outlined),
                            ),
                            alignLabelWithHint: true,
                          ),
                          validator: (v) => v == null || v.isEmpty
                              ? 'Alamat wajib diisi'
                              : null,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Courier
                  _SectionTitle('Kurir Pengiriman'),
                  _Card(
                    isDark: isDark,
                    child: Column(
                      children: List.generate(
                        AppConstants.couriers.length,
                        (i) {
                          final c = AppConstants.couriers[i];
                          return RadioListTile<int>(
                            value: i,
                            groupValue: _selectedCourierIndex,
                            onChanged: (v) => setState(() {
                              _selectedCourierIndex = v!;
                              _shippingCost =
                                  (c['price'] as int).toDouble();
                            }),
                            activeColor: AppColors.gold,
                            contentPadding: EdgeInsets.zero,
                            title: Text(c['name'] as String,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                            subtitle: Text(
                              'Estimasi: ${c['estimate']}',
                              style: const TextStyle(
                                  color: AppColors.lightGray, fontSize: 12),
                            ),
                            secondary: Text(
                              Formatters.currency(c['price'] as int),
                              style: const TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Payment
                  _SectionTitle('Metode Pembayaran'),
                  _Card(
                    isDark: isDark,
                    child: Column(
                      children: List.generate(
                        AppConstants.paymentMethods.length,
                        (i) => RadioListTile<int>(
                          value: i,
                          groupValue: _selectedPaymentIndex,
                          onChanged: (v) =>
                              setState(() => _selectedPaymentIndex = v!),
                          activeColor: AppColors.gold,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            AppConstants.paymentMethods[i],
                            style: const TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 14),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ── Order Summary
                  _SectionTitle('Ringkasan Pesanan'),
                  _Card(
                    isDark: isDark,
                    child: Column(
                      children: [
                        ...widget.items.map((item) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      item.product!.imageUrl,
                                      width: 48,
                                      height: 48,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          Container(
                                        width: 48,
                                        height: 48,
                                        color: AppColors.mediumGray,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(item.product!.name,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        Text(
                                            '${item.quantity}x ${Formatters.currency(item.product!.discountedPrice)}',
                                            style: const TextStyle(
                                                color: AppColors.lightGray,
                                                fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    Formatters.currency(item.subtotal),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                            )),
                        const Divider(height: 20),
                        _Row('Subtotal', Formatters.currency(_subtotal)),
                        _Row('Ongkir', Formatters.currency(_shippingCost)),
                        if (widget.voucherDiscount > 0)
                          _Row('Diskon Voucher',
                              '- ${Formatters.currency(widget.voucherDiscount)}',
                              isGreen: true),
                        const Divider(height: 16),
                        _Row('Total', Formatters.currency(_grandTotal),
                            isBold: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  GoldButton(
                    label: 'Buat Pesanan',
                    icon: Icons.check_circle_outline,
                    isLoading: isLoading,
                    onPressed: isLoading ? null : _placeOrder,
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _Card({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: child,
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final bool isGreen;
  const _Row(this.label, this.value,
      {this.isBold = false, this.isGreen = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight:
                      isBold ? FontWeight.w700 : FontWeight.w400,
                  color: isBold ? null : AppColors.lightGray,
                  fontSize: isBold ? 15 : 13)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: isBold ? 16 : 13,
                  color: isGreen
                      ? AppColors.success
                      : isBold
                          ? AppColors.gold
                          : null)),
        ],
      ),
    );
  }
}

// ── Animated Success Page
class _SuccessPage extends StatelessWidget {
  final String orderCode;
  final double grandTotal;
  const _SuccessPage({required this.orderCode, required this.grandTotal});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success circle
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.goldGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.gold.withOpacity(0.5),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.check_rounded,
                      color: AppColors.black, size: 64),
                )
                    .animate()
                    .scale(
                        duration: 600.ms, curve: Curves.elasticOut)
                    .fadeIn(duration: 400.ms),

                const SizedBox(height: 32),

                const Text(
                  'Pesanan Berhasil! 🎉',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2),

                const SizedBox(height: 12),

                Text(
                  'Terima kasih telah berbelanja\ndi Boxana.id!',
                  style: TextStyle(
                    color: AppColors.lightGray,
                    fontSize: 15,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(delay: 500.ms),

                const SizedBox(height: 32),

                // Order code card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.darkGray,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.gold.withOpacity(0.4)),
                  ),
                  child: Column(
                    children: [
                      const Text('Kode Pesanan',
                          style: TextStyle(
                              color: AppColors.lightGray, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(orderCode,
                          style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2)),
                      const SizedBox(height: 12),
                      const Divider(color: AppColors.borderDark),
                      const SizedBox(height: 12),
                      const Text('Total Pembayaran',
                          style: TextStyle(
                              color: AppColors.lightGray, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(Formatters.currency(grandTotal),
                          style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ).animate().fadeIn(delay: 600.ms).scale(
                    begin: const Offset(0.9, 0.9),
                    duration: 400.ms),

                const SizedBox(height: 40),

                GoldButton(
                  label: 'Lihat Pesanan Saya',
                  icon: Icons.receipt_long_outlined,
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/home',
                      (route) => false,
                    );
                    Navigator.pushNamed(context, '/orders');
                  },
                ).animate().fadeIn(delay: 700.ms),

                const SizedBox(height: 12),

                OutlinedDarkButton(
                  label: 'Lanjut Belanja',
                  icon: Icons.shopping_bag_outlined,
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  ),
                ).animate().fadeIn(delay: 800.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
