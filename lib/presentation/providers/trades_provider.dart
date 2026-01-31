import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/domain/repositories/i_trade_repository.dart';
import 'package:wolf/presentation/providers/database_providers.dart';
import 'package:wolf/presentation/providers/notification_provider.dart';

/// Provider for watching all trades
final tradesProvider = StreamProvider<List<Trade>>((ref) {
  final repository = ref.watch(tradeRepositoryProvider);
  return repository.watchTrades();
});

/// Provider for open trades
final openTradesProvider = FutureProvider<List<Trade>>((ref) {
  final repository = ref.watch(tradeRepositoryProvider);
  return repository.getOpenTrades();
});

/// Provider for closed trades
final closedTradesProvider = FutureProvider<List<Trade>>((ref) {
  final repository = ref.watch(tradeRepositoryProvider);
  return repository.getClosedTrades();
});

/// Provider for a specific trade by ID
final tradeByIdProvider = FutureProvider.family<Trade?, int>((ref, id) {
  final repository = ref.watch(tradeRepositoryProvider);
  return repository.getTradeById(id);
});

/// Provider for trades count
final tradesCountProvider = Provider<int>((ref) {
  final tradesAsync = ref.watch(tradesProvider);
  return tradesAsync.when(
    data: (trades) => trades.length,
    loading: () => 0,
    error: (_, __) => 0,
  );
});

/// Provider for total P&L
final totalPnLProvider = Provider<double>((ref) {
  final tradesAsync = ref.watch(tradesProvider);
  return tradesAsync.when(
    data: (trades) {
      return trades.fold<double>(0, (sum, trade) => sum + (trade.pnl ?? 0));
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

/// Provider for win rate
final winRateProvider = Provider<double>((ref) {
  final tradesAsync = ref.watch(tradesProvider);
  return tradesAsync.when(
    data: (trades) {
      if (trades.isEmpty) return 0.0;
      final winners = trades.where((t) => t.isWinner).length;
      return winners / trades.length;
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

/// State notifier for trade form
class TradeFormNotifier extends StateNotifier<AsyncValue<void>> {
  final ITradeRepository _repository;
  final Ref _ref;

  // Prevent duplicate operations
  bool _isOperationInProgress = false;

  TradeFormNotifier(this._repository, this._ref)
    : super(const AsyncValue.data(null));

  Future<bool> addTrade(Trade trade) async {
    // Prevent duplicate add operations
    if (_isOperationInProgress) {
      print('Operation already in progress, ignoring duplicate call');
      return false;
    }
    _isOperationInProgress = true;

    state = const AsyncValue.loading();
    try {
      final id = await _repository.addTrade(trade);
      state = const AsyncValue.data(null);

      // Check open trades and schedule notification
      await _checkAndScheduleOpenTradeNotifications();

      return id > 0;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return false;
    } finally {
      _isOperationInProgress = false;
    }
  }

  Future<bool> updateTrade(Trade trade) async {
    if (_isOperationInProgress) {
      return false;
    }
    _isOperationInProgress = true;

    state = const AsyncValue.loading();
    try {
      final success = await _repository.updateTrade(trade);
      state = const AsyncValue.data(null);

      // Check open trades and schedule notification
      await _checkAndScheduleOpenTradeNotifications();

      return success;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return false;
    } finally {
      _isOperationInProgress = false;
    }
  }

  Future<bool> deleteTrade(String id) async {
    if (_isOperationInProgress) {
      return false;
    }
    _isOperationInProgress = true;

    state = const AsyncValue.loading();
    try {
      final success = await _repository.deleteTrade(int.parse(id));
      state = const AsyncValue.data(null);

      // Invalidate trades providers to force refresh
      _ref.invalidate(tradesProvider);
      _ref.invalidate(openTradesProvider);
      _ref.invalidate(closedTradesProvider);

      // Check open trades and schedule notification
      await _checkAndScheduleOpenTradeNotifications();

      return success;
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      return false;
    } finally {
      _isOperationInProgress = false;
    }
  }

  Future<void> _checkAndScheduleOpenTradeNotifications() async {
    try {
      final openTrades = await _repository.getOpenTrades();
      final notificationService = _ref.read(notificationServiceProvider);
      await notificationService.scheduleOpenTradeReminder(openTrades);
    } catch (e) {
      print('Error scheduling open trade notifications: $e');
    }
  }
}

final tradeFormProvider =
    StateNotifierProvider<TradeFormNotifier, AsyncValue<void>>((ref) {
      final repository = ref.watch(tradeRepositoryProvider);
      return TradeFormNotifier(repository, ref);
    });
