part of 'checkout_cubit.dart';

abstract class CheckoutState {}

class CheckoutInitial extends CheckoutState {}

class CheckoutPlacing extends CheckoutState {}

class CheckoutSuccess extends CheckoutState {
  final String orderCode;
  final double grandTotal;
  CheckoutSuccess(this.orderCode, this.grandTotal);
}

class CheckoutError extends CheckoutState {
  final String message;
  CheckoutError(this.message);
}

class VoucherApplied extends CheckoutState {
  final String code;
  final double discount;
  VoucherApplied(this.code, this.discount);
}

class VoucherError extends CheckoutState {
  final String message;
  VoucherError(this.message);
}
