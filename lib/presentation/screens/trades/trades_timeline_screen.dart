import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/core/utils/formatters.dart' as formatters;
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/presentation/screens/trades/trade_detail_screen.dart';
import 'package:wolf/presentation/screens/trades/add_trade_screen.dart';
import 'package:wolf/presentation/screens/trades/edit_trade_screen.dart';
import 'package:wolf/data/services/currency_service.dart';

/// Modern, timeline-style trades screen optimized for reflection
class TradesTimelineScreen extends ConsumerStatefulWidget {
  const TradesTimelineScreen({super.key});

  @override
  ConsumerState<TradesTimelineScreen> createState() =>
      _TradesTimelineScreenState();
}

class _TradesTimelineScreenState extends ConsumerState<TradesTimelineScreen> {
  bool _showFilters = false;
  String? _filterSymbol;
  String? _filterOutcome; // 'win', 'loss', 'breakeven'
  int? _filterEmotion;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;

  @override
  Widget build(BuildContext context) {
    final tradesAsync = ref.watch(tradesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surface,
        title: const Text(
          'Trade Journal',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showHelpDialog(context, isDark);
            },
            tooltip: 'Help',
          ),
          IconButton(
            icon: Icon(
              _showFilters ? Icons.filter_alt : Icons.filter_alt_outlined,
              color: _showFilters ? AppColors.primary : null,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              setState(() => _showFilters = !_showFilters);
            },
            tooltip: 'Filters',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: tradesAsync.when(
        data: (trades) {
          if (trades.isEmpty) {
            return _buildEmptyState(context, isDark);
          }

          // Apply filters
          var filteredTrades = trades;
          if (_filterSymbol != null) {
            filteredTrades = filteredTrades
                .where(
                  (t) => t.instrument.toLowerCase().contains(
                    _filterSymbol!.toLowerCase(),
                  ),
                )
                .toList();
          }
          if (_filterOutcome != null) {
            filteredTrades = filteredTrades.where((t) {
              final pnl = t.pnl ?? 0;
              if (_filterOutcome == 'win') return pnl > 0;
              if (_filterOutcome == 'loss') return pnl < 0;
              if (_filterOutcome == 'breakeven') return pnl == 0;
              return true;
            }).toList();
          }
          if (_filterEmotion != null) {
            filteredTrades = filteredTrades
                .where((t) => t.emotionBefore == _filterEmotion)
                .toList();
          }
          if (_filterStartDate != null && _filterEndDate != null) {
            filteredTrades = filteredTrades.where((t) {
              return t.tradeDate.isAfter(_filterStartDate!) &&
                  t.tradeDate.isBefore(
                    _filterEndDate!.add(const Duration(days: 1)),
                  );
            }).toList();
          }

          // Group trades by day
          final groupedTrades = _groupTradesByDay(filteredTrades);

          return Column(
            children: [
              if (_showFilters) _buildFiltersSection(isDark),
              Expanded(
                child: filteredTrades.isEmpty
                    ? _buildNoResultsState(context, isDark)
                    : _buildTimeline(context, groupedTrades, isDark),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(
            'Error loading trades',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.book_outlined,
              size: 80,
              color: isDark ? Colors.grey[700] : Colors.grey[300],
            ),
            const SizedBox(height: 24),
            Text(
              'No trades yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Your journal starts with the first decision.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.grey[500] : Colors.grey[600],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsState(BuildContext context, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 64,
              color: isDark ? Colors.grey[700] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No matching trades',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your filters',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[600] : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersSection(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filters',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildFilterChip(
                'Win',
                _filterOutcome == 'win',
                () => setState(
                  () => _filterOutcome = _filterOutcome == 'win' ? null : 'win',
                ),
                isDark,
              ),
              _buildFilterChip(
                'Loss',
                _filterOutcome == 'loss',
                () => setState(
                  () =>
                      _filterOutcome = _filterOutcome == 'loss' ? null : 'loss',
                ),
                isDark,
              ),
              _buildFilterChip(
                'Breakeven',
                _filterOutcome == 'breakeven',
                () => setState(
                  () => _filterOutcome = _filterOutcome == 'breakeven'
                      ? null
                      : 'breakeven',
                ),
                isDark,
              ),
              if (_filterSymbol != null || _filterOutcome != null)
                _buildFilterChip(
                  'Clear All',
                  false,
                  () => setState(() {
                    _filterSymbol = null;
                    _filterOutcome = null;
                    _filterEmotion = null;
                    _filterStartDate = null;
                    _filterEndDate = null;
                  }),
                  isDark,
                  color: AppColors.error,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    bool selected,
    VoidCallback onTap,
    bool isDark, {
    Color? color,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? (color ?? AppColors.primary).withOpacity(0.15)
              : (isDark ? Colors.grey[800] : Colors.grey[200]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? (color ?? AppColors.primary) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? (color ?? AppColors.primary)
                : (isDark ? Colors.grey[300] : Colors.grey[700]),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeline(
    BuildContext context,
    Map<String, List<Trade>> groupedTrades,
    bool isDark,
  ) {
    final dates = groupedTrades.keys.toList()
      ..sort((a, b) => b.compareTo(a)); // Most recent first
    final screenWidth = MediaQuery.of(context).size.width;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: screenWidth > 600 ? 600 : double.infinity,
        ),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 16),
          itemCount: dates.length,
          itemBuilder: (context, index) {
            final date = dates[index];
            final trades = groupedTrades[date]!;
            final parsedDate = DateTime.parse(date);

            return _buildDaySection(context, parsedDate, trades, isDark);
          },
        ),
      ),
    );
  }

  Widget _buildDaySection(
    BuildContext context,
    DateTime date,
    List<Trade> trades,
    bool isDark,
  ) {
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    // Calculate P&L with currency conversion
    final dayPnL = trades.fold<double>(0, (sum, trade) {
      final pnl = trade.pnl ?? 0;
      if (trade.currency == preferredCurrency) return sum + pnl;
      return sum +
          CurrencyService.convert(
            amount: pnl,
            from: trade.currency,
            to: preferredCurrency,
          );
    });
    final isToday =
        DateFormat('yyyy-MM-dd').format(date) ==
        DateFormat('yyyy-MM-dd').format(DateTime.now());
    final isYesterday =
        DateFormat('yyyy-MM-dd').format(date) ==
        DateFormat(
          'yyyy-MM-dd',
        ).format(DateTime.now().subtract(const Duration(days: 1)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date separator with subtle day summary
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isToday
                          ? 'Today'
                          : isYesterday
                          ? 'Yesterday'
                          : DateFormat('EEEE, MMM d').format(date),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.grey[300] : Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${trades.length} ${trades.length == 1 ? 'trade' : 'trades'}',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Day PnL with calm styling
              if (dayPnL != 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: dayPnL > 0
                        ? Colors.green.withOpacity(0.1)
                        : Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    formatters.NumberFormatters.formatCurrency(
                      dayPnL,
                      preferredCurrency: preferredCurrency,
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: dayPnL > 0 ? Colors.green : Colors.orange[700],
                    ),
                  ),
                ),
            ],
          ),
        ),

        // Trade cards
        ...trades.map((trade) => _buildTradeCard(context, trade, isDark)),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildTradeCard(BuildContext context, Trade trade, bool isDark) {
    final pnl = trade.pnl ?? 0;
    final isWin = pnl > 0;
    final isLoss = pnl < 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Dismissible(
        key: Key(trade.id.toString()),
        confirmDismiss: (direction) async {
          HapticFeedback.mediumImpact();
          if (direction == DismissDirection.startToEnd) {
            // Swipe right → Edit
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => EditTradeScreen(trade: trade)),
            );
            return false;
          } else {
            // Swipe left → Delete with confirmation
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete Trade?'),
                content: Text(
                  'Are you sure you want to delete this ${trade.instrument} trade? This action cannot be undone.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );

            if (confirmed == true) {
              try {
                await ref
                    .read(tradeFormProvider.notifier)
                    .deleteTrade(trade.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Trade deleted'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      backgroundColor: Colors.green,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
                return true;
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error deleting trade: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }
                return false;
              }
            }
            return false;
          }
        },
        background: _buildSwipeBackground(
          Icons.edit,
          'Edit',
          isDark,
          Alignment.centerLeft,
        ),
        secondaryBackground: _buildSwipeBackground(
          Icons.delete_outline,
          'Delete',
          isDark,
          Alignment.centerRight,
          isDelete: true,
        ),
        child: GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => TradeDetailScreen(trade: trade),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Outcome indicator (subtle dot)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: isWin
                        ? Colors.green.withOpacity(0.6)
                        : isLoss
                        ? Colors.orange.withOpacity(0.6)
                        : Colors.grey.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),

                // Main content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          // Symbol (primary)
                          Text(
                            trade.instrument,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Direction indicator
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: trade.direction.name == 'long'
                                  ? Colors.blue.withOpacity(0.1)
                                  : Colors.purple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  trade.direction.name == 'long'
                                      ? Icons.arrow_upward
                                      : Icons.arrow_downward,
                                  size: 12,
                                  color: trade.direction.name == 'long'
                                      ? Colors.blue
                                      : Colors.purple,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  trade.direction.name == 'long'
                                      ? 'Long'
                                      : 'Short',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: trade.direction.name == 'long'
                                        ? Colors.blue
                                        : Colors.purple,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Open/Closed status badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: trade.isOpen
                                  ? Colors.orange.withOpacity(0.15)
                                  : Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: trade.isOpen
                                    ? Colors.orange.withOpacity(0.5)
                                    : Colors.transparent,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              trade.isOpen ? 'OPEN' : 'CLOSED',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: trade.isOpen
                                    ? Colors.orange[800]
                                    : (isDark
                                          ? Colors.grey[500]
                                          : Colors.grey[600]),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const Spacer(),

                          // Time
                          Text(
                            DateFormat('h:mm a').format(trade.tradeDate),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Secondary info row
                      Row(
                        children: [
                          // Emotion indicator
                          if (trade.emotionBefore != null) ...[
                            _buildEmotionIndicator(
                              trade.emotionBefore!,
                              isDark,
                            ),
                            const SizedBox(width: 12),
                          ],

                          // Strategy
                          if (trade.strategy != null &&
                              trade.strategy!.isNotEmpty) ...[
                            Text(
                              trade.strategy!,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                          ] else
                            const Spacer(),

                          // PnL (secondary emphasis)
                          if (pnl != 0)
                            Text(
                              formatters.NumberFormatters.formatCurrency(
                                pnl,
                                preferredCurrency: ref.watch(
                                  preferredCurrencyProvider,
                                ),
                                originalCurrency: trade.currency,
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: isWin
                                    ? Colors.green
                                    : Colors.orange[700],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                // Chevron
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: isDark ? Colors.grey[600] : Colors.grey[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmotionIndicator(int emotion, bool isDark) {
    final emotionData = _getEmotionData(emotion);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: emotionData['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        emotionData['label'],
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: emotionData['color'],
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Map<String, dynamic> _getEmotionData(int emotion) {
    if (emotion >= 8) {
      return {'label': 'CONFIDENT', 'color': Colors.green[700]};
    } else if (emotion >= 6) {
      return {'label': 'POSITIVE', 'color': Colors.blue[700]};
    } else if (emotion >= 4) {
      return {'label': 'NEUTRAL', 'color': Colors.grey[700]};
    } else if (emotion >= 2) {
      return {'label': 'ANXIOUS', 'color': Colors.orange[700]};
    } else {
      return {'label': 'FEARFUL', 'color': Colors.red[700]};
    }
  }

  Widget _buildSwipeBackground(
    IconData icon,
    String label,
    bool isDark,
    Alignment alignment, {
    bool isDelete = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: alignment,
      decoration: BoxDecoration(
        color: isDelete
            ? Colors.red.withOpacity(0.1)
            : AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (alignment == Alignment.centerRight) ...[
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDelete ? Colors.red : AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Icon(
            icon,
            color: isDelete ? Colors.red : AppColors.primary,
            size: 20,
          ),
          if (alignment == Alignment.centerLeft) ...[
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDelete ? Colors.red : AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Map<String, List<Trade>> _groupTradesByDay(List<Trade> trades) {
    final Map<String, List<Trade>> grouped = {};

    for (final trade in trades) {
      final dateKey = DateFormat('yyyy-MM-dd').format(trade.tradeDate);
      grouped.putIfAbsent(dateKey, () => []);
      grouped[dateKey]!.add(trade);
    }

    // Sort trades within each day by time (most recent first)
    for (final key in grouped.keys) {
      grouped[key]!.sort((a, b) => b.tradeDate.compareTo(a.tradeDate));
    }

    return grouped;
  }

  void _showHelpDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.help_outline, color: AppColors.primary),
            const SizedBox(width: 12),
            const Text('How to Use'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHelpItem(
                icon: Icons.touch_app,
                title: 'Tap to View',
                description: 'Tap any trade card to see full details',
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              _buildHelpItem(
                icon: Icons.arrow_forward,
                title: 'Swipe Right to Edit',
                description: 'Swipe a trade card to the right to edit it',
                color: AppColors.primary,
              ),
              const SizedBox(height: 16),
              _buildHelpItem(
                icon: Icons.arrow_back,
                title: 'Swipe Left to Delete',
                description: 'Swipe a trade card to the left to delete it',
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              _buildHelpItem(
                icon: Icons.filter_alt,
                title: 'Filter Trades',
                description:
                    'Use the filter icon to sort by outcome, symbol, or emotion',
                color: AppColors.primary,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
