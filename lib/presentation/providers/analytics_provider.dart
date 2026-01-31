import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/domain/entities/trade_statistics.dart';
import 'package:wolf/presentation/providers/database_providers.dart';

/// Provider for trade statistics
final statisticsProvider = FutureProvider<TradeStatistics>((ref) async {
  final repository = ref.watch(tradeRepositoryProvider);
  return await repository.calculateStatistics();
});

/// Provider for statistics by date range
final statisticsByDateRangeProvider = FutureProvider.family<
    TradeStatistics,
    ({DateTime start, DateTime end})
>((ref, params) async {
  final repository = ref.watch(tradeRepositoryProvider);
  return await repository.calculateStatistics(
    startDate: params.start,
    endDate: params.end,
  );
});

/// Provider for statistics by strategy
final statisticsByStrategyProvider =
    FutureProvider.family<TradeStatistics, String>((ref, strategy) async {
  final repository = ref.watch(tradeRepositoryProvider);
  return await repository.calculateStatistics(strategy: strategy);
});
