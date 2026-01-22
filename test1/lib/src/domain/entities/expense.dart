import 'package:equatable/equatable.dart';

class Expense extends Equatable {
  final String id;
  final String category;
  final String description;
  final double amount;
  final DateTime date;
  final bool isSynced;

  const Expense({
    required this.id,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    this.isSynced = false,
  });

  @override
  List<Object?> get props => [
        id,
        category,
        description,
        amount,
        date,
        isSynced,
      ];

  Expense copyWith({
    String? id,
    String? category,
    String? description,
    double? amount,
    DateTime? date,
    bool? isSynced,
  }) {
    return Expense(
      id: id ?? this.id,
      category: category ?? this.category,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
