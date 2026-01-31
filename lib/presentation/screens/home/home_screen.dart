import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/core/utils/formatters.dart';
import 'package:wolf/core/utils/extensions.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/providers/subscription_provider.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/presentation/screens/profile/profile_screen.dart';
import 'package:wolf/presentation/screens/trades/add_trade_screen.dart';
import 'package:wolf/presentation/screens/notifications/notifications_screen.dart';
import 'package:wolf/presentation/screens/paywall/paywall_screen.dart';
import 'package:wolf/core/constants/subscription_plans.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/data/services/free_plan_limit_service.dart';
import 'package:wolf/data/services/currency_service.dart';

/// Time period filter for insights
enum TimePeriod { weekly, monthly, yearly, lifetime }

/// Provider for selected time period
final selectedTimePeriodProvider = StateProvider<TimePeriod>(
  (ref) => TimePeriod.monthly,
);

/// Provider for selected month in calendar
final selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());

/// Home screen with profit calendar and insights
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tradesAsync = ref.watch(tradesProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Row(
          children: [
            Image.asset(
              Theme.of(context).brightness == Brightness.dark
                  ? 'assets/images/App logo (Dark Mode& default users homescreen logo ).png'
                  : 'assets/images/App logo (Light Mode).png',
              height: 32,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 8),
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Trading',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  TextSpan(
                    text: 'Tracker',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.textOnDark
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, size: 24),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, size: 24),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(tradesProvider);
        },
        child: tradesAsync.when(
          data: (trades) {
            if (trades.isEmpty) {
              return _EmptyState();
            }

            // Filter trades for free users (14-day limit)
            final isPremium = ref.watch(isPremiumProvider);
            final filteredTrades = FreePlanLimitService.filterTradesForFreePlan(
              trades.cast(),
              isPremium,
            );

            return CustomScrollView(
              slivers: [
                // Free Plan Info Banner (for non-premium users)
                SliverToBoxAdapter(child: _FreePlanBanner()),

                // Profit Calendar
                SliverToBoxAdapter(
                  child: _ProfitCalendar(trades: filteredTrades),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Insights Section
                SliverToBoxAdapter(
                  child: _InsightsSection(trades: filteredTrades),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
        ),
      ),
    );
  }
}

/// Empty state when no trades
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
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
              'Start logging your trades to track your performance',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => AddTradeScreen()));
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Your First Trade'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Profit Calendar Widget
class _ProfitCalendar extends ConsumerWidget {
  final List<Trade> trades;

  const _ProfitCalendar({required this.trades});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);

    // Group trades by date
    final tradesByDate = <DateTime, List<Trade>>{};
    for (final trade in trades) {
      final dateKey = trade.tradeDate.startOfDay;
      tradesByDate.putIfAbsent(dateKey, () => []).add(trade);
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Profit Calendar',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    iconSize: 20,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      ref.read(selectedMonthProvider.notifier).state = DateTime(
                        selectedMonth.year,
                        selectedMonth.month - 1,
                      );
                    },
                  ),
                  // Tappable month/year - opens picker
                  InkWell(
                    onTap: () =>
                        _showMonthYearPicker(context, ref, selectedMonth),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormatters.formatMonthYear(selectedMonth),
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.arrow_drop_down_rounded,
                            color: AppColors.textSecondary,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    iconSize: 20,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      ref.read(selectedMonthProvider.notifier).state = DateTime(
                        selectedMonth.year,
                        selectedMonth.month + 1,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Calendar grid
          _CalendarGrid(month: selectedMonth, tradesByDate: tradesByDate),
        ],
      ),
    );
  }

  void _showMonthYearPicker(
    BuildContext context,
    WidgetRef ref,
    DateTime selectedMonth,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();

    // Generate list of years (from 5 years ago to current year)
    final years = List.generate(6, (i) => now.year - 5 + i);
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    int tempYear = selectedMonth.year;
    int tempMonth = selectedMonth.month;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Select Month & Year',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Year selector
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButton<int>(
                        value: tempYear,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: years
                            .map(
                              (year) => DropdownMenuItem(
                                value: year,
                                child: Text(
                                  year.toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (year) {
                          if (year != null) {
                            setState(() => tempYear = year);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Month grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 2.5,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  final monthIndex = index + 1;
                  final isSelected = tempMonth == monthIndex;
                  return InkWell(
                    onTap: () {
                      setState(() => tempMonth = monthIndex);
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withOpacity(0.15)
                            : (isDark
                                  ? AppColors.surfaceDark
                                  : AppColors.surface),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        months[index].substring(0, 3),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                ref.read(selectedMonthProvider.notifier).state = DateTime(
                  tempYear,
                  tempMonth,
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Apply',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Calendar Grid
class _CalendarGrid extends StatelessWidget {
  final DateTime month;
  final Map<DateTime, List<Trade>> tradesByDate;

  const _CalendarGrid({required this.month, required this.tradesByDate});

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    final firstWeekday = firstDayOfMonth.weekday % 7; // 0 = Sunday

    return Column(
      children: [
        // Weekday headers
        Row(
          children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
              .map(
                (day) => Expanded(
                  child: Center(
                    child: Text(
                      day,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),

        // Calendar days
        ...List.generate((daysInMonth + firstWeekday + 6) ~/ 7, (weekIndex) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(7, (dayIndex) {
                final dayNumber = weekIndex * 7 + dayIndex - firstWeekday + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const Expanded(child: SizedBox());
                }

                final date = DateTime(
                  month.year,
                  month.month,
                  dayNumber,
                ).startOfDay;
                final dayTrades = tradesByDate[date] ?? [];
                final dayPnL = dayTrades.fold<double>(
                  0,
                  (sum, trade) => sum + (trade.pnl ?? 0),
                );

                return Expanded(
                  child: _CalendarDayCell(
                    day: dayNumber,
                    date: date,
                    trades: dayTrades,
                    pnl: dayPnL,
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }
}

/// Calendar Day Cell
class _CalendarDayCell extends ConsumerStatefulWidget {
  final int day;
  final DateTime date;
  final List<Trade> trades;
  final double pnl;

  const _CalendarDayCell({
    required this.day,
    required this.date,
    required this.trades,
    required this.pnl,
  });

  @override
  ConsumerState<_CalendarDayCell> createState() => _CalendarDayCellState();
}

class _CalendarDayCellState extends ConsumerState<_CalendarDayCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showDayDetails() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _DayDetailsSheet(
        date: widget.date,
        trades: widget.trades,
        pnl: widget.pnl,
      ),
    );
  }

  /// Convert P&L to preferred currency
  double _getConvertedPnL(String preferredCurrency) {
    return widget.trades.fold<double>(0, (sum, trade) {
      final pnl = trade.pnl ?? 0;
      if (trade.currency == preferredCurrency) return sum + pnl;
      return sum +
          CurrencyService.convert(
            amount: pnl,
            from: trade.currency,
            to: preferredCurrency,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    final hasTrades = widget.trades.isNotEmpty;
    final convertedPnL = _getConvertedPnL(preferredCurrency);
    final isProfit = convertedPnL > 0;
    final isLoss = convertedPnL < 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) {
        _animationController.reverse();
        _showDayDetails();
      },
      onTapCancel: () => _animationController.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          height: 70,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: hasTrades
                ? isProfit
                      ? AppColors.profit.withOpacity(isDark ? 0.25 : 0.15)
                      : isLoss
                      ? AppColors.loss.withOpacity(isDark ? 0.25 : 0.15)
                      : (isDark ? AppColors.borderDark : AppColors.border)
                : (isDark ? AppColors.surfaceDark : AppColors.surface),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.day.toString(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: hasTrades
                        ? (isDark
                              ? AppColors.textOnDark
                              : AppColors.textPrimary)
                        : AppColors.textSecondary,
                  ),
                ),
                if (hasTrades) ...[
                  const Spacer(),
                  Text(
                    NumberFormatters.formatCurrency(
                      convertedPnL.abs(),
                      preferredCurrency: preferredCurrency,
                    ),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isProfit ? AppColors.profit : AppColors.loss,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.trades.length} trade${widget.trades.length > 1 ? 's' : ''}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 9,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ] else if (!widget.date.isAfter(DateTime.now().startOfDay)) ...[
                  // Only show "No trades" for past dates and today
                  const Spacer(),
                  Text(
                    'No trades',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 9,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Day Details Bottom Sheet
class _DayDetailsSheet extends ConsumerWidget {
  final DateTime date;
  final List<Trade> trades;
  final double pnl;

  const _DayDetailsSheet({
    required this.date,
    required this.trades,
    required this.pnl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    final winners = trades.where((t) => (t.pnl ?? 0) > 0).length;
    final losers = trades.where((t) => (t.pnl ?? 0) < 0).length;

    // Calculate total P&L with currency conversion
    final convertedPnL = trades.fold<double>(0, (sum, trade) {
      final tradePnl = trade.pnl ?? 0;
      if (trade.currency == preferredCurrency) return sum + tradePnl;
      return sum +
          CurrencyService.convert(
            amount: tradePnl,
            from: trade.currency,
            to: preferredCurrency,
          );
    });

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textTertiary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Date header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormatters.formatDate(date),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 20),

          if (trades.isEmpty) ...[
            // No trades message
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 64,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No trades on this day',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap + to add a trade for this date',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => AddTradeScreen()),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Trade'),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            // Day statistics
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: convertedPnL >= 0
                          ? AppColors.profit.withOpacity(0.1)
                          : AppColors.loss.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total P&L',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          NumberFormatters.formatPnL(
                            convertedPnL,
                            preferredCurrency: preferredCurrency,
                          ),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: convertedPnL >= 0
                                    ? AppColors.profit
                                    : AppColors.loss,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.backgroundDark
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Win Rate',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          trades.isEmpty
                              ? '0%'
                              : '${((winners / trades.length) * 100).toStringAsFixed(0)}%',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '$winners W / $losers L',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontSize: 10,
                                color: AppColors.textTertiary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Trades list
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Trades (${trades.length})',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),

            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: trades.length,
                itemBuilder: (context, index) {
                  final trade = trades[index];
                  final tradePnl = trade.pnl ?? 0;
                  // Convert trade P&L to preferred currency
                  final convertedTradePnL = trade.currency == preferredCurrency
                      ? tradePnl
                      : CurrencyService.convert(
                          amount: tradePnl,
                          from: trade.currency,
                          to: preferredCurrency,
                        );
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.backgroundDark
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        // Direction indicator
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: trade.direction.name == 'long'
                                ? AppColors.profit.withOpacity(0.2)
                                : AppColors.loss.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            trade.direction.name == 'long'
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            size: 16,
                            color: trade.direction.name == 'long'
                                ? AppColors.profit
                                : AppColors.loss,
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Trade details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trade.instrument,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${trade.direction.displayName} • ${trade.quantity} @ ${NumberFormatters.formatPrice(trade.entryPrice)}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                    ),
                              ),
                            ],
                          ),
                        ),

                        // P&L
                        Text(
                          NumberFormatters.formatPnL(
                            convertedTradePnL,
                            preferredCurrency: preferredCurrency,
                          ),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: tradePnl >= 0
                                ? AppColors.profit
                                : AppColors.loss,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Insights Section with time period filter
class _InsightsSection extends ConsumerWidget {
  final List<Trade> trades;

  const _InsightsSection({required this.trades});

  /// Convert a trade's P&L to the preferred currency
  double _convertPnL(Trade trade, String preferredCurrency) {
    final pnl = trade.pnl ?? 0;
    if (trade.currency == preferredCurrency) return pnl;
    return CurrencyService.convert(
      amount: pnl,
      from: trade.currency,
      to: preferredCurrency,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPeriod = ref.watch(selectedTimePeriodProvider);
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter trades based on selected period
    final filteredTrades = _filterTradesByPeriod(trades, selectedPeriod);

    // Calculate insights with currency conversion
    final totalPnL = filteredTrades.fold<double>(
      0,
      (sum, t) => sum + _convertPnL(t, preferredCurrency),
    );
    final winners = filteredTrades.where((t) => (t.pnl ?? 0) > 0).length;
    final winRate = filteredTrades.isEmpty
        ? 0.0
        : winners / filteredTrades.length;
    final winningTrades = filteredTrades.where((t) => (t.pnl ?? 0) > 0);
    final avgWin = winners > 0
        ? winningTrades.fold<double>(
                0,
                (sum, t) => sum + _convertPnL(t, preferredCurrency),
              ) /
              winners
        : 0.0;
    final losingTrades = filteredTrades.where((t) => (t.pnl ?? 0) < 0);
    final avgLoss = losingTrades.isNotEmpty
        ? losingTrades
                  .fold<double>(
                    0,
                    (sum, t) => sum + _convertPnL(t, preferredCurrency),
                  )
                  .abs() /
              losingTrades.length
        : 0.0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Insights', style: Theme.of(context).textTheme.titleLarge),
              // Time period filter
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: TimePeriod.values.map((period) {
                    final isSelected = period == selectedPeriod;
                    return GestureDetector(
                      onTap: () {
                        ref.read(selectedTimePeriodProvider.notifier).state =
                            period;
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark
                                    ? AppColors.primaryLight
                                    : AppColors.primary)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _periodLabel(period),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? (isDark ? Colors.black : Colors.white)
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Stats cards
          Row(
            children: [
              Expanded(
                child: _InsightCard(
                  title: 'Total P&L',
                  value: NumberFormatters.formatPnL(
                    totalPnL,
                    preferredCurrency: preferredCurrency,
                  ),
                  valueColor: totalPnL >= 0 ? AppColors.profit : AppColors.loss,
                  subtitle: '${filteredTrades.length} trades',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InsightCard(
                  title: 'Win Rate',
                  value: NumberFormatters.formatWinRate(winRate),
                  valueColor: winRate >= 0.5
                      ? AppColors.profit
                      : AppColors.loss,
                  subtitle: '$winners / ${filteredTrades.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _InsightCard(
                  title: 'Avg Win',
                  value: NumberFormatters.formatCurrency(
                    avgWin,
                    preferredCurrency: preferredCurrency,
                  ),
                  valueColor: AppColors.profit,
                  subtitle: '$winners trades',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InsightCard(
                  title: 'Avg Loss',
                  value: NumberFormatters.formatCurrency(
                    avgLoss,
                    preferredCurrency: preferredCurrency,
                  ),
                  valueColor: AppColors.loss,
                  subtitle: '${losingTrades.length} trades',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Trade> _filterTradesByPeriod(List<Trade> trades, TimePeriod period) {
    final now = DateTime.now();

    switch (period) {
      case TimePeriod.weekly:
        final weekAgo = now.subtract(const Duration(days: 7));
        return trades.where((t) => t.tradeDate.isAfter(weekAgo)).toList();

      case TimePeriod.monthly:
        final monthStart = DateTime(now.year, now.month, 1);
        return trades.where((t) => t.tradeDate.isAfter(monthStart)).toList();

      case TimePeriod.yearly:
        final yearStart = DateTime(now.year, 1, 1);
        return trades.where((t) => t.tradeDate.isAfter(yearStart)).toList();

      case TimePeriod.lifetime:
        return trades;
    }
  }

  String _periodLabel(TimePeriod period) {
    switch (period) {
      case TimePeriod.weekly:
        return 'Week';
      case TimePeriod.monthly:
        return 'Month';
      case TimePeriod.yearly:
        return 'Year';
      case TimePeriod.lifetime:
        return 'All';
    }
  }
}

/// Insight Card Widget
class _InsightCard extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;
  final String subtitle;

  const _InsightCard({
    required this.title,
    required this.value,
    required this.valueColor,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: valueColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// Free Plan Info Banner (shown only for non-premium users)
class _FreePlanBanner extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPremium = ref.watch(isPremiumProvider);

    // Don't show banner for premium users
    if (isPremium) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PaywallScreen(
                context: PaywallContext.historyLimit,
                showCloseButton: true,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [
                      Colors.blue.shade900.withOpacity(0.5),
                      Colors.blue.shade800.withOpacity(0.5),
                    ]
                  : [Colors.blue.shade50, Colors.blue.shade100],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? Colors.blue.shade700.withOpacity(0.3)
                  : Colors.blue.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Free Plan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? Colors.blue.shade200
                            : Colors.blue.shade900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Showing last ${FreePlanLimits.historyDays} days • Tap to upgrade',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark
                            ? Colors.blue.shade300
                            : Colors.blue.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: isDark ? Colors.blue.shade300 : Colors.blue.shade700,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
