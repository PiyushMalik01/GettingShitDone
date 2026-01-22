import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/local_database.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/orders_repository_impl.dart';
import '../../data/repositories/expenses_repository_impl.dart';
import '../../data/repositories/stock_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/orders_repository.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../../domain/repositories/stock_repository.dart';
import '../../presentation/common/theme_controller.dart';

final getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // External Dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  // Theme Controller
  getIt.registerSingleton<ThemeController>(ThemeController());

  // Data Sources
  getIt.registerLazySingleton<LocalDatabase>(() => LocalDatabase.instance);

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<SharedPreferences>()),
  );

  getIt.registerLazySingleton<OrdersRepository>(
    () => OrdersRepositoryImpl(getIt<LocalDatabase>()),
  );

  getIt.registerLazySingleton<ExpensesRepository>(
    () => ExpensesRepositoryImpl(getIt<LocalDatabase>()),
  );

  getIt.registerLazySingleton<StockRepository>(
    () => StockRepositoryImpl(getIt<LocalDatabase>()),
  );
}
