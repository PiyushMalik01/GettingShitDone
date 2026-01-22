import '../entities/order.dart';

abstract class OrdersRepository {
  Future<List<Order>> getAllOrders();
  Future<Order> getOrderById(String id);
  Future<void> createOrder(Order order);
  Future<void> updateOrder(Order order);
  Future<void> deleteOrder(String id);
  Future<List<Order>> getUnsyncedOrders();
  Future<void> syncOrders();
}
