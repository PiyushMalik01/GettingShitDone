import '../entities/expense.dart';

abstract class ExpensesRepository {
  Future<List<Expense>> getAllExpenses();
  Future<Expense> getExpenseById(String id);
  Future<void> createExpense(Expense expense);
  Future<void> updateExpense(Expense expense);
  Future<void> deleteExpense(String id);
  Future<List<Expense>> getUnsyncedExpenses();
  Future<void> syncExpenses();
}
