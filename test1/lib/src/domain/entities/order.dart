import 'package:equatable/equatable.dart';

class Order extends Equatable {
  final String id;
  final String customerName;
  final String productName;
  final double quantity;
  final double pricePerUnit;
  final DateTime orderDate;
  final String status;
  final bool isSynced;

  const Order({
    required this.id,
    required this.customerName,
    required this.productName,
    required this.quantity,
    required this.pricePerUnit,
    required this.orderDate,
    required this.status,
    this.isSynced = false,
  });

  double get totalPrice => quantity * pricePerUnit;

  @override
  List<Object?> get props => [
        id,
        customerName,
        productName,
        quantity,
        pricePerUnit,
        orderDate,
        status,
        isSynced,
      ];

  Order copyWith({
    String? id,
    String? customerName,
    String? productName,
    double? quantity,
    double? pricePerUnit,
    DateTime? orderDate,
    String? status,
    bool? isSynced,
  }) {
    return Order(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      orderDate: orderDate ?? this.orderDate,
      status: status ?? this.status,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
