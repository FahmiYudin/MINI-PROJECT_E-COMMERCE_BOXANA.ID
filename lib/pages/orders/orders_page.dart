import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubit/auth/auth_cubit.dart';
import '../../cubit/orders/orders_cubit.dart';
import '../../models/order_model.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/common_widgets.dart';

// ============================================================
// ORDERS PAGE
// Tabbed order history: Pending, Proses, Dikirim, Selesai, Batal
// ============================================================

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _tabs = [
    'Semua',
    AppConstants.statusPending,
    AppConstants.statusProcessing,
    AppConstants.statusShipped,
    AppConstants.statusCompleted,
    AppConstants.statusCancelled,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _load();
  }

  void _load() {
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<OrdersCubit>().loadOrders(auth.user.id!);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.lightGray,
          indicatorColor: AppColors.gold,
          indicatorWeight: 2,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (_, state) {
          if (state is OrdersLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.gold));
          }

          if (state is OrdersLoaded) {
            return TabBarView(
              controller: _tabController,
              children: _tabs.map((tab) {
                final filtered = tab == 'Semua'
                    ? state.orders
                    : state.orders
                        .where((o) => o.status == tab)
                        .toList();

                if (filtered.isEmpty) {
                  return const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum Ada Pesanan',
                    message: 'Pesanan di kategori ini masih kosong.',
                  );
                }

                return RefreshIndicator(
                  color: AppColors.gold,
                  onRefresh: () async => _load(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _OrderCard(order: filtered[i]),
                  ),
                );
              }).toList(),
            );
          }

          if (state is OrdersError) {
            return Center(child: Text(state.message));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

// ── Order Card
class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  Color _statusColor(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return AppColors.warning;
      case AppConstants.statusProcessing:
        return AppColors.info;
      case AppConstants.statusShipped:
        return AppColors.gold;
      case AppConstants.statusCompleted:
        return AppColors.success;
      case AppConstants.statusCancelled:
        return AppColors.error;
      default:
        return AppColors.lightGray;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _statusColor(order.status);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/order-detail',
          arguments: order.id),
      child: Container(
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
            // Header row
            Row(
              children: [
                Text(order.orderCode,
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.5)),
                  ),
                  child: Text(order.status,
                      style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12)),
                ),
              ],
            ),

            const SizedBox(height: 4),
            Text(Formatters.dateTime(order.createdAt),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.lightGray)),

            const Divider(height: 16),

            // Products preview
            ...order.details.take(2).map((d) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          d.productImageUrl,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 44,
                            height: 44,
                            color: AppColors.mediumGray,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(d.productName,
                            style: theme.textTheme.bodyMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ),
                      Text('x${d.quantity}',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: AppColors.lightGray)),
                    ],
                  ),
                )),

            if (order.details.length > 2)
              Text('+${order.details.length - 2} produk lainnya',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.gold)),

            const Divider(height: 16),

            Row(
              children: [
                Text('Total Pembayaran',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: AppColors.lightGray)),
                const Spacer(),
                Text(Formatters.currency(order.grandTotal),
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: isDark ? AppColors.gold : AppColors.black)),
              ],
            ),
          ],
        ),
      ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0),
    );
  }
}

// ============================================================
// ORDER DETAIL PAGE
// ============================================================

class OrderDetailPage extends StatefulWidget {
  final int orderId;
  const OrderDetailPage({super.key, required this.orderId});

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().loadOrderDetail(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.offWhite,
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (_, state) {
          if (state is OrdersLoading) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.gold));
          }

          if (state is OrderDetailLoaded) {
            final o = state.order;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Card
                  _DetailCard(
                    isDark: isDark,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Kode Pesanan',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: AppColors.lightGray)),
                            Text(o.orderCode,
                                style: const TextStyle(
                                    color: AppColors.gold,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Tanggal',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: AppColors.lightGray)),
                            Text(Formatters.dateTime(o.createdAt),
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Status',
                                style: theme.textTheme.bodySmall
                                    ?.copyWith(color: AppColors.lightGray)),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.gold.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(o.status,
                                  style: const TextStyle(
                                      color: AppColors.gold,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Products
                  _SectionLabel('Produk Dipesan'),
                  _DetailCard(
                    isDark: isDark,
                    child: Column(
                      children: o.details
                          .map((d) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        d.productImageUrl,
                                        width: 60,
                                        height: 60,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 60,
                                          height: 60,
                                          color: AppColors.mediumGray,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(d.productName,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w600),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis),
                                          Text(
                                              '${d.quantity}x ${Formatters.currency(d.discountedPrice)}',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                      color:
                                                          AppColors.lightGray)),
                                        ],
                                      ),
                                    ),
                                    Text(Formatters.currency(d.subtotal),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Delivery Info
                  _SectionLabel('Info Pengiriman'),
                  _DetailCard(
                    isDark: isDark,
                    child: Column(
                      children: [
                        _InfoRow('Penerima', o.customerName),
                        _InfoRow('Nomor HP', o.customerPhone),
                        _InfoRow('Alamat', o.shippingAddress),
                        _InfoRow('Kurir', o.courier),
                        _InfoRow('Pembayaran', o.paymentMethod),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Payment Summary
                  _SectionLabel('Ringkasan Pembayaran'),
                  _DetailCard(
                    isDark: isDark,
                    child: Column(
                      children: [
                        _PriceRow('Subtotal', Formatters.currency(o.subtotal), theme),
                        _PriceRow('Ongkir', Formatters.currency(o.shippingCost), theme),
                        if (o.discount > 0)
                          _PriceRow('Diskon', '- ${Formatters.currency(o.discount)}', theme, isGreen: true),
                        if (o.voucherCode != null)
                          _PriceRow('Voucher', o.voucherCode!, theme),
                        const Divider(height: 16),
                        _PriceRow('Total', Formatters.currency(o.grandTotal), theme, isBold: true),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  const _DetailCard({required this.child, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 90,
              child: Text(label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: AppColors.lightGray))),
          const Text(': ',
              style: TextStyle(color: AppColors.lightGray, fontSize: 13)),
          Expanded(
              child: Text(value,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;
  final bool isBold;
  final bool isGreen;
  const _PriceRow(this.label, this.value, this.theme,
      {this.isBold = false, this.isGreen = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  color: isBold ? null : AppColors.lightGray,
                  fontWeight: isBold ? FontWeight.w700 : FontWeight.w400,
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
