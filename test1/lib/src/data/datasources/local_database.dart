import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/stock.dart';

class LocalDatabase {
  static final LocalDatabase instance = LocalDatabase._init();
  static Database? _database;

  LocalDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('app_database.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        customerName TEXT NOT NULL,
        productName TEXT NOT NULL,
        quantity REAL NOT NULL,
        pricePerUnit REAL NOT NULL,
        orderDate TEXT NOT NULL,
        status TEXT NOT NULL,
        isSynced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        isSynced INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE stock (
        id TEXT PRIMARY KEY,
        productName TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        lastUpdated TEXT NOT NULL,
        isSynced INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // Orders CRUD
  Future<void> insertOrder(Order order) async {
    final db = await database;
    await db.insert(
      'orders',
      {
        'id': order.id,
        'customerName': order.customerName,
        'productName': order.productName,
        'quantity': order.quantity,
        'pricePerUnit': order.pricePerUnit,
        'orderDate': order.orderDate.toIso8601String(),
        'status': order.status,
        'isSynced': order.isSynced ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Order>> getAllOrders() async {
    final db = await database;
    final maps = await db.query('orders', orderBy: 'orderDate DESC');
    return maps.map((map) => Order(
      id: map['id'] as String,
      customerName: map['customerName'] as String,
      productName: map['productName'] as String,
      quantity: map['quantity'] as double,
      pricePerUnit: map['pricePerUnit'] as double,
      orderDate: DateTime.parse(map['orderDate'] as String),
      status: map['status'] as String,
      isSynced: (map['isSynced'] as int) == 1,
    )).toList();
  }

  Future<void> updateOrder(Order order) async {
    final db = await database;
    await db.update(
      'orders',
      {
        'customerName': order.customerName,
        'productName': order.productName,
        'quantity': order.quantity,
        'pricePerUnit': order.pricePerUnit,
        'orderDate': order.orderDate.toIso8601String(),
        'status': order.status,
        'isSynced': order.isSynced ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [order.id],
    );
  }

  Future<void> deleteOrder(String id) async {
    final db = await database;
    await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  // Expenses CRUD
  Future<void> insertExpense(Expense expense) async {
    final db = await database;
    await db.insert(
      'expenses',
      {
        'id': expense.id,
        'category': expense.category,
        'description': expense.description,
        'amount': expense.amount,
        'date': expense.date.toIso8601String(),
        'isSynced': expense.isSynced ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final maps = await db.query('expenses', orderBy: 'date DESC');
    return maps.map((map) => Expense(
      id: map['id'] as String,
      category: map['category'] as String,
      description: map['description'] as String,
      amount: map['amount'] as double,
      date: DateTime.parse(map['date'] as String),
      isSynced: (map['isSynced'] as int) == 1,
    )).toList();
  }

  Future<void> updateExpense(Expense expense) async {
    final db = await database;
    await db.update(
      'expenses',
      {
        'category': expense.category,
        'description': expense.description,
        'amount': expense.amount,
        'date': expense.date.toIso8601String(),
        'isSynced': expense.isSynced ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<void> deleteExpense(String id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // Stock CRUD
  Future<void> insertStock(Stock stock) async {
    final db = await database;
    await db.insert(
      'stock',
      {
        'id': stock.id,
        'productName': stock.productName,
        'quantity': stock.quantity,
        'unit': stock.unit,
        'lastUpdated': stock.lastUpdated.toIso8601String(),
        'isSynced': stock.isSynced ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Stock>> getAllStock() async {
    final db = await database;
    final maps = await db.query('stock', orderBy: 'productName');
    return maps.map((map) => Stock(
      id: map['id'] as String,
      productName: map['productName'] as String,
      quantity: map['quantity'] as double,
      unit: map['unit'] as String,
      lastUpdated: DateTime.parse(map['lastUpdated'] as String),
      isSynced: (map['isSynced'] as int) == 1,
    )).toList();
  }

  Future<void> updateStock(Stock stock) async {
    final db = await database;
    await db.update(
      'stock',
      {
        'productName': stock.productName,
        'quantity': stock.quantity,
        'unit': stock.unit,
        'lastUpdated': stock.lastUpdated.toIso8601String(),
        'isSynced': stock.isSynced ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [stock.id],
    );
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
