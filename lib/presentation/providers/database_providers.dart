import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/data/database/app_database.dart';
import 'package:wolf/data/repositories/trade_repository.dart';
import 'package:wolf/data/repositories/hybrid_trades_repository.dart';
import 'package:wolf/domain/repositories/i_trade_repository.dart';
import 'package:wolf/presentation/providers/supabase_providers.dart';
import 'package:wolf/presentation/providers/auth_provider.dart';

/// Database provider
final databaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

/// Trade repository provider - uses hybrid sync when authenticated
final tradeRepositoryProvider = Provider<ITradeRepository>((ref) {
  final database = ref.watch(databaseProvider);
  final localRepository = TradeRepository(database);
  
  // Check if user is authenticated
  final authState = ref.watch(authProvider);
  final isAuthenticated = authState.user != null;
  
  // If authenticated, use hybrid repository with cloud sync
  if (isAuthenticated) {
    final cloudRepository = ref.watch(supabaseTradesRepositoryProvider);
    return HybridTradesRepository(
      localRepository,
      cloudRepository: cloudRepository,
    );
  }
  
  // If not authenticated, use local only
  return localRepository;
});
