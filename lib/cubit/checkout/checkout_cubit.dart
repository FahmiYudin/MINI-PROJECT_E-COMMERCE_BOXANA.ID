import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_model.dart';
import '../../services/order_repository.dart';
import '../../utils/app_constants.dart';

part 'checkout_state.dart';

// ============================================================
// CHECKOUT CUBIT
// Manages checkout form and order placement
// ============================================================

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit() : super(CheckoutInitial());

  final _repo = OrderRepository.instance;

  String _name = '';
  String _phone = '';
  String _address = '';
  String _courier = AppConstants.couriers.first['name'] as String;
  double _shippingCost =
      (AppConstants.couriers.first['price'] as int).toDouble();
  String _payment = AppConstants.paymentMethods.first;
  String? _voucherCode;
  double _voucherDiscount = 0;

  void setCustomerInfo(String name, String phone) {
    _name = name;
    _phone = phone;
  }

  void setAddress(String address) => _address = address;

  void setCourier(String name, double cost) {
    _courier = name;
    _shippingCost = cost;
  }

  void setPayment(String method) => _payment = method;

  void applyVoucher(String code, List<CartItemModel> items) {
    final subtotal = items.fold<double>(0, (s, i) => s + i.subtotal);
    for (final v in AppConstants.vouchers) {
      if (v['code'] == code) {
        _voucherCode = code;
        if (v['type'] == 'percent') {
          _voucherDiscount = subtotal * (v['discount'] as int) / 100;
        } else {
          _voucherDiscount = (v['discount'] as int).toDouble();
        }
        emit(VoucherApplied(code, _voucherDiscount));
        return;
      }
    }
    emit(VoucherError('Kode voucher tidak valid'));
  }

  void removeVoucher() {
    _voucherCode = null;
    _voucherDiscount = 0;
  }

  Future<void> placeOrder(int userId, List<CartItemModel> items) async {
    if (_name.isEmpty || _phone.isEmpty || _address.isEmpty) {
      emit(CheckoutError('Lengkapi data pengiriman terlebih dahulu'));
      return;
    }
    if (items.isEmpty) {
      emit(CheckoutError('Keranjang kosong'));
      return;
    }

    emit(CheckoutPlacing());
    try {
      final subtotal = items.fold<double>(0, (s, i) => s + i.subtotal);
      final grandTotal = subtotal + _shippingCost - _voucherDiscount;
      final orderCode = 'BX${DateTime.now().millisecondsSinceEpoch}';

      final details = items
          .map((i) => OrderDetailModel(
                orderId: 0,
                productId: i.productId,
                productName: i.product!.name,
                productImageUrl: i.product!.imageUrl,
                quantity: i.quantity,
                price: i.product!.price,
                discountPercent: i.product!.discountPercent,
              ))
          .toList();

      final order = OrderModel(
        orderCode: orderCode,
        userId: userId,
        subtotal: subtotal,
        shippingCost: _shippingCost,
        discount: _voucherDiscount,
        grandTotal: grandTotal,
        status: AppConstants.statusPending,
        customerName: _name,
        customerPhone: _phone,
        shippingAddress: _address,
        courier: _courier,
        paymentMethod: _payment,
        voucherCode: _voucherCode,
        createdAt: DateTime.now(),
        details: details,
      );

      final orderId = await _repo.createOrder(order);
      emit(CheckoutSuccess(orderCode, grandTotal));
    } catch (e) {
      emit(CheckoutError('Gagal membuat pesanan: $e'));
    }
  }

  void reset() => emit(CheckoutInitial());
}
