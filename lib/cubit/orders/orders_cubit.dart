import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/order_model.dart';
import '../../services/order_repository.dart';

part 'orders_state.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit() : super(OrdersInitial());

  final _repo = OrderRepository.instance;

  Future<void> loadOrders(int userId) async {
    emit(OrdersLoading());
    try {
      final orders = await _repo.getUserOrders(userId);
      emit(OrdersLoaded(orders));
    } catch (e) {
      emit(OrdersError('Gagal memuat pesanan: $e'));
    }
  }

  Future<void> loadOrderDetail(int orderId) async {
    try {
      final order = await _repo.getOrderById(orderId);
      if (order != null) emit(OrderDetailLoaded(order));
    } catch (e) {
      emit(OrdersError('Gagal memuat detail pesanan: $e'));
    }
  }
}
