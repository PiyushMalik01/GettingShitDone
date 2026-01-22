import '../entities/stock.dart';

abstract class StockRepository {
  Future<List<Stock>> getAllStock();
  Future<Stock> getStockById(String id);
  Future<void> updateStock(Stock stock);
  Future<List<Stock>> getUnsyncedStock();
  Future<void> syncStock();
}
