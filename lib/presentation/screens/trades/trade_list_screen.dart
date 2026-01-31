import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/constants/app_constants.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/core/utils/formatters.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/screens/trades/add_trade_screen.dart';

/// Trade list screen showing all trades
class TradeListScreen extends ConsumerWidget {
  const TradeListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tradesAsync = ref.watch(tradesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trades'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Show filters
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Show search
            },
          ),
        ],
      ),
      body: tradesAsync.when(
        data: (trades) {
          if (trades.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No trades yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start logging your trades',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            itemCount: trades.length,
            itemBuilder: (context, index) {
              final trade = trades[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: trade.pnl != null && trade.pnl! >= 0
                        ? AppColors.profit.withOpacity(0.1)
                        : AppColors.loss.withOpacity(0.1),
                    child: Icon(
                      trade.direction.name == 'long'
                          ? Icons.arrow_upward
                          : Icons.arrow_downward,
                      color: trade.pnl != null && trade.pnl! >= 0
                          ? AppColors.profit
                          : AppColors.loss,
                    ),
                  ),
                  title: Text(
                    trade.instrument,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        '${trade.direction.displayName} • ${trade.market.displayName}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        DateFormatters.formatDate(trade.tradeDate),
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (trade.strategy != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          trade.strategy!,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primary.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (trade.pnl != null)
                        Text(
                          NumberFormatters.formatPnL(trade.pnl!),
                          style: TextStyle(
                            color: trade.pnl! >= 0
                                ? AppColors.profit
                                : AppColors.loss,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      if (trade.rMultiple != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          NumberFormatters.formatRMultiple(trade.rMultiple!),
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                  onTap: () {
                    // TODO: Navigate to trade detail screen
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const AddTradeScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
