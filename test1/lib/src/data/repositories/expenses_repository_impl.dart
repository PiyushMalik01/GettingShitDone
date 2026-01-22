import '../../domain/entities/expense.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../datasources/local_database.dart';

class ExpensesRepositoryImpl implements ExpensesRepository {
  final LocalDatabase _localDatabase;

  ExpensesRepositoryImpl(this._localDatabase);

  @override
  Future<List<Expense>> getAllExpenses() async {
    return await _localDatabase.getAllExpenses();
  }

  @override
  Future<Expense> getExpenseById(String id) async {
    final expenses = await _localDatabase.getAllExpenses();
    return expenses.firstWhere((expense) => expense.id == id);
  }

  @override
  Future<void> createExpense(Expense expense) async {
    await _localDatabase.insertExpense(expense);
  }

  @override
  Future<void> updateExpense(Expense expense) async {
    await _localDatabase.updateExpense(expense);
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _localDatabase.deleteExpense(id);
  }

  @override
  Future<List<Expense>> getUnsyncedExpenses() async {
    final expenses = await getAllExpenses();
    return expenses.where((expense) => !expense.isSynced).toList();
  }

  @override
  Future<void> syncExpenses() async {
    // In a real app, this would sync with a remote server
    final unsyncedExpenses = await getUnsyncedExpenses();
    
    for (final expense in unsyncedExpenses) {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Mark as synced
      await updateExpense(expense.copyWith(isSynced: true));
    }
  }
}
