import 'package:equatable/equatable.dart';

class Stock extends Equatable {
  final String id;
  final String productName;
  final double quantity;
  final String unit;
  final DateTime lastUpdated;
  final bool isSynced;

  const Stock({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.lastUpdated,
    this.isSynced = false,
  });

  @override
  List<Object?> get props => [
        id,
        productName,
        quantity,
        unit,
        lastUpdated,
        isSynced,
      ];

  Stock copyWith({
    String? id,
    String? productName,
    double? quantity,
    String? unit,
    DateTime? lastUpdated,
    bool? isSynced,
  }) {
    return Stock(
      id: id ?? this.id,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
