import '../models/order_model.dart';
import 'database_helper.dart';

// ============================================================
// ORDER REPOSITORY
// Handles order creation and retrieval
// ============================================================

class OrderRepository {
  OrderRepository._();
  static final OrderRepository instance = OrderRepository._();

  final _db = DatabaseHelper.instance;

  Future<int> createOrder(OrderModel order) async {
    final orderId = await _db.insert('orders', order.toMap());

    for (final detail in order.details) {
      await _db.insert(
        'order_details',
        detail.copyWith(orderId: orderId).toMap(),
      );
    }

    return orderId;
  }

  Future<List<OrderModel>> getUserOrders(int userId) async {
    final orderRows = await _db.query(
      'orders',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    final orders = <OrderModel>[];
    for (final row in orderRows) {
      final orderId = row['id'] as int;
      final details = await _getOrderDetails(orderId);
      orders.add(OrderModel.fromMap(row, details: details));
    }
    return orders;
  }

  Future<OrderModel?> getOrderById(int orderId) async {
    final rows =
        await _db.query('orders', where: 'id = ?', whereArgs: [orderId]);
    if (rows.isEmpty) return null;
    final details = await _getOrderDetails(orderId);
    return OrderModel.fromMap(rows.first, details: details);
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    await _db.update('orders', {'status': status}, 'id = ?', [orderId]);
  }

  Future<List<OrderDetailModel>> _getOrderDetails(int orderId) async {
    final rows = await _db.query(
      'order_details',
      where: 'order_id = ?',
      whereArgs: [orderId],
    );
    return rows.map(OrderDetailModel.fromMap).toList();
  }
}

// Extension to add copyWith to OrderDetailModel
extension OrderDetailCopyWith on OrderDetailModel {
  OrderDetailModel copyWith({int? orderId}) => OrderDetailModel(
        id: id,
        orderId: orderId ?? this.orderId,
        productId: productId,
        productName: productName,
        productImageUrl: productImageUrl,
        quantity: quantity,
        price: price,
        discountPercent: discountPercent,
      );
}
