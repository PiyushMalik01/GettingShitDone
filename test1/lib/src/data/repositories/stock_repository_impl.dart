import '../../domain/entities/stock.dart';
import '../../domain/repositories/stock_repository.dart';
import '../datasources/local_database.dart';

class StockRepositoryImpl implements StockRepository {
  final LocalDatabase _localDatabase;

  StockRepositoryImpl(this._localDatabase);

  @override
  Future<List<Stock>> getAllStock() async {
    return await _localDatabase.getAllStock();
  }

  @override
  Future<Stock> getStockById(String id) async {
    final stocks = await _localDatabase.getAllStock();
    return stocks.firstWhere((stock) => stock.id == id);
  }

  @override
  Future<void> updateStock(Stock stock) async {
    await _localDatabase.insertStock(stock);
  }

  @override
  Future<List<Stock>> getUnsyncedStock() async {
    final stocks = await getAllStock();
    return stocks.where((stock) => !stock.isSynced).toList();
  }

  @override
  Future<void> syncStock() async {
    // In a real app, this would sync with a remote server
    final unsyncedStock = await getUnsyncedStock();
    
    for (final stock in unsyncedStock) {
      // Simulate API call
      await Future.delayed(const Duration(milliseconds: 100));
      
      // Mark as synced
      await updateStock(stock.copyWith(isSynced: true));
    }
  }
}
