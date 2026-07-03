// ============================================================
// ORDER MODEL
// ============================================================

class OrderModel {
  final int? id;
  final String orderCode;
  final int userId;
  final double subtotal;
  final double shippingCost;
  final double discount;
  final double grandTotal;
  final String status;
  final String customerName;
  final String customerPhone;
  final String shippingAddress;
  final String courier;
  final String paymentMethod;
  final String? voucherCode;
  final DateTime createdAt;
  final List<OrderDetailModel> details;

  const OrderModel({
    this.id,
    required this.orderCode,
    required this.userId,
    required this.subtotal,
    required this.shippingCost,
    required this.discount,
    required this.grandTotal,
    required this.status,
    required this.customerName,
    required this.customerPhone,
    required this.shippingAddress,
    required this.courier,
    required this.paymentMethod,
    this.voucherCode,
    required this.createdAt,
    this.details = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'order_code': orderCode,
        'user_id': userId,
        'subtotal': subtotal,
        'shipping_cost': shippingCost,
        'discount': discount,
        'grand_total': grandTotal,
        'status': status,
        'customer_name': customerName,
        'customer_phone': customerPhone,
        'shipping_address': shippingAddress,
        'courier': courier,
        'payment_method': paymentMethod,
        'voucher_code': voucherCode,
        'created_at': createdAt.toIso8601String(),
      };

  factory OrderModel.fromMap(Map<String, dynamic> map,
      {List<OrderDetailModel> details = const []}) =>
      OrderModel(
        id: map['id'] as int?,
        orderCode: map['order_code'] as String,
        userId: map['user_id'] as int,
        subtotal: (map['subtotal'] as num).toDouble(),
        shippingCost: (map['shipping_cost'] as num).toDouble(),
        discount: (map['discount'] as num).toDouble(),
        grandTotal: (map['grand_total'] as num).toDouble(),
        status: map['status'] as String,
        customerName: map['customer_name'] as String,
        customerPhone: map['customer_phone'] as String,
        shippingAddress: map['shipping_address'] as String,
        courier: map['courier'] as String,
        paymentMethod: map['payment_method'] as String,
        voucherCode: map['voucher_code'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        details: details,
      );
}

// ============================================================
// ORDER DETAIL MODEL
// ============================================================

class OrderDetailModel {
  final int? id;
  final int orderId;
  final int productId;
  final String productName;
  final String productImageUrl;
  final int quantity;
  final double price;
  final int discountPercent;

  const OrderDetailModel({
    this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.productImageUrl,
    required this.quantity,
    required this.price,
    this.discountPercent = 0,
  });

  double get discountedPrice => price - (price * discountPercent / 100);
  double get subtotal => discountedPrice * quantity;

  Map<String, dynamic> toMap() => {
        'id': id,
        'order_id': orderId,
        'product_id': productId,
        'product_name': productName,
        'product_image_url': productImageUrl,
        'quantity': quantity,
        'price': price,
        'discount_percent': discountPercent,
      };

  factory OrderDetailModel.fromMap(Map<String, dynamic> map) =>
      OrderDetailModel(
        id: map['id'] as int?,
        orderId: map['order_id'] as int,
        productId: map['product_id'] as int,
        productName: map['product_name'] as String,
        productImageUrl: map['product_image_url'] as String,
        quantity: map['quantity'] as int,
        price: (map['price'] as num).toDouble(),
        discountPercent: map['discount_percent'] as int? ?? 0,
      );
}
