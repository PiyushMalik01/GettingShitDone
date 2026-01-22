import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/local_database.dart';

class OrdersRepositoryImpl implements OrdersRepository {
  final LocalDatabase _localDatabase;

  OrdersRepositoryImpl(this._localDatabase);

  @override
  Future<List<Order>> getAllOrders() async {
    return await _localDatabase.getAllOrders();
  }

  @override
  Future<Order> getOrderById(String id) async {
    final orders = await _localDatabase.getAllOrders();
    return orders.firstWhere((order) => order.id == id);
  }

  @override
  Future<void> createOrder(Order order) async {
    await _localDatabase.insertOrder(order);
  }

  @override
  Future<void> updateOrder(Order order) async {
    await _localDatabase.updateOrder(order);
  }

  @override
  Future<void> deleteOrder(String id) async {
    await _localDatabase.deleteOrder(id);
  }

  @override
  Future<List<Order>> getUnsyncedOrders() async {
    final orders = await getAllOrders();
    return orders.where((order) => !order.isSynced).toList();
  }

  @override
  Future<void> syncOrders() async {
    // In a real app, this would sync with a remote server
    final unsyncedOrders = await getUnsyncedOrders();
    
    for (final order in unsyncedOrders) {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Mark as synced
      await updateOrder(order.copyWith(isSynced: true));
    }
  }
}
