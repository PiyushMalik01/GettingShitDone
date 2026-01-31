import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/core/utils/formatters.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/domain/services/analytics_service.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/providers/subscription_provider.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/presentation/screens/paywall/paywall_screen.dart';
import 'package:wolf/data/services/reports_service.dart';
import 'package:wolf/data/services/free_plan_limit_service.dart';
import 'package:wolf/data/services/currency_service.dart';

/// Professional Analytics Dashboard with Syncfusion Charts
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tradesAsync = ref.watch(tradesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPremium = ref.watch(isPremiumProvider);
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surface,
        title: const Text(
          'Analytics',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (!isPremium)
            Container(
              margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PaywallScreen(
                        context: PaywallContext.advancedAnalytics,
                        showCloseButton: true,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.workspace_premium, size: 16),
                label: const Text('Upgrade'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber.shade700,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: tradesAsync.when(
        data: (trades) {
          final tradeList = trades.cast<Trade>();
          if (tradeList.isEmpty) {
            return _buildEmptyState(context, isDark);
          }

          // Filter trades for free users (14-day limit)
          final filteredTrades = FreePlanLimitService.filterTradesForFreePlan(
            tradeList,
            isPremium,
          );

          return SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: screenWidth > 600 ? 600 : double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Show info banner for free users
                      if (!isPremium && filteredTrades.length < tradeList.length)
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Showing last 14 days only. Upgrade to view full history.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Performance Metrics Cards
                  _buildPerformanceMetrics(ref, filteredTrades, isDark),
                  const SizedBox(height: 24),

                  // Trading Reports (Premium Feature)
                  _buildTradingReports(
                    ref,
                    filteredTrades,
                    isDark,
                    isPremium,
                    context,
                  ),
                  const SizedBox(height: 24),

                  // Equity Curve (Syncfusion Area Chart)
                  _buildEquityCurve(ref, filteredTrades, isDark),
                  const SizedBox(height: 24),

                  // Win/Loss Distribution (Syncfusion Doughnut Chart)
                  _buildWinLossDistribution(ref, filteredTrades, isDark),
                  const SizedBox(height: 24),

                  // Performance by Day of Week (Syncfusion Column Chart)
                  _buildDayPerformance(ref, filteredTrades, isDark),
                  const SizedBox(height: 24),

                  // Emotion Performance
                  _buildEmotionAnalysis(ref, filteredTrades, isDark),
                  const SizedBox(height: 24),

                  // Best Performing Instruments
                  _buildTopInstruments(ref, filteredTrades, isDark),
                  const SizedBox(height: 24),

                      // Strategy Performance Comparison
                      _buildStrategyComparison(ref, filteredTrades, isDark),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                'Analyzing your trades...',
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ),
            ],
          ),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text(
                'Error loading analytics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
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
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.insights,
                size: 80,
                color: AppColors.primary.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'No Analytics Available',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start tracking trades to generate\npowerful performance insights',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceMetrics(
    WidgetRef ref,
    List<Trade> trades,
    bool isDark,
  ) {
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    final winRate = AnalyticsService.calculateWinRate(trades);
    final profitFactor = AnalyticsService.calculateProfitFactor(trades);
    final avgR = AnalyticsService.calculateAverageR(trades);
    // Calculate total P&L with currency conversion
    final totalPnL = trades.fold<double>(0, (sum, t) {
      final pnl = t.pnl ?? 0;
      if (t.currency == preferredCurrency) return sum + pnl;
      return sum +
          CurrencyService.convert(
            amount: pnl,
            from: t.currency,
            to: preferredCurrency,
          );
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMinimalMetricCard(
                title: 'Total P&L',
                value: NumberFormatters.formatCurrency(
                  totalPnL,
                  preferredCurrency: preferredCurrency,
                ),
                isPositive: totalPnL >= 0,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMinimalMetricCard(
                title: 'Win Rate',
                value: '${winRate.toStringAsFixed(1)}%',
                isPositive: winRate >= 50,
                isDark: isDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMinimalMetricCard(
                title: 'Profit Factor',
                value: profitFactor.isInfinite
                    ? '∞'
                    : profitFactor.toStringAsFixed(2),
                isPositive: profitFactor >= 1,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMinimalMetricCard(
                title: 'Avg R',
                value: '${avgR.toStringAsFixed(2)}R',
                isPositive: avgR >= 0,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMinimalMetricCard({
    required String title,
    required String value,
    required bool isPositive,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: isPositive
                  ? (isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A))
                  : (isDark
                        ? const Color(0xFFF87171)
                        : const Color(0xFFDC2626)),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required LinearGradient gradient,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient.colors.first.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white.withOpacity(0.9), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquityCurve(WidgetRef ref, List<Trade> trades, bool isDark) {
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    // Sort trades by date
    final sortedTrades = List<Trade>.from(trades)
      ..sort((a, b) => a.tradeDate.compareTo(b.tradeDate));

    // Calculate cumulative P&L
    double cumulative = 0;
    final chartData = <_EquityCurveData>[];

    for (var i = 0; i < sortedTrades.length; i++) {
      cumulative += sortedTrades[i].pnl ?? 0;
      chartData.add(
        _EquityCurveData(
          i.toDouble(),
          cumulative,
          sortedTrades[i].tradeDate,
          sortedTrades[i].instrument,
        ),
      );
    }

    if (chartData.isEmpty) return const SizedBox.shrink();

    final isProfit = cumulative >= 0;

    return _buildChartCard(
      title: 'Equity Curve',
      subtitle: 'Tap any point to see details',
      isDark: isDark,
      child: Container(
        height: 280,
        padding: const EdgeInsets.only(top: 16, right: 16, left: 8, bottom: 8),
        child: SfCartesianChart(
          plotAreaBorderWidth: 0,
          margin: const EdgeInsets.all(0),
          primaryXAxis: const NumericAxis(
            isVisible: false,
            majorGridLines: MajorGridLines(width: 0),
          ),
          primaryYAxis: NumericAxis(
            majorGridLines: MajorGridLines(
              width: 1,
              color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            ),
            axisLine: const AxisLine(width: 0),
            labelStyle: TextStyle(color: Colors.grey[600], fontSize: 11),
            numberFormat: NumberFormat.compact(),
            edgeLabelPlacement: EdgeLabelPlacement.shift,
          ),
          tooltipBehavior: TooltipBehavior(
            enable: true,
            color: isDark ? Colors.grey[900] : Colors.white,
            textStyle: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            borderColor: isDark ? Colors.green.shade700 : Colors.green.shade400,
            borderWidth: 2,
            elevation: 4,
            animationDuration: 300,
            builder:
                (
                  dynamic data,
                  dynamic point,
                  dynamic series,
                  int pointIndex,
                  int seriesIndex,
                ) {
                  final equityData = data as _EquityCurveData;
                  return Container(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          equityData.instrument,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat(
                            'MMM d, yyyy • h:mm a',
                          ).format(equityData.date),
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Equity: ${NumberFormatters.formatCurrency(equityData.y, preferredCurrency: preferredCurrency)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: equityData.y >= 0
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  );
                },
          ),
          trackballBehavior: TrackballBehavior(
            enable: true,
            activationMode: ActivationMode.singleTap,
            tooltipDisplayMode: TrackballDisplayMode.nearestPoint,
            lineColor: isDark ? Colors.grey[700] : Colors.grey[300],
            lineWidth: 1.5,
            lineDashArray: const [5, 5],
          ),
          series: <CartesianSeries<_EquityCurveData, double>>[
            SplineAreaSeries<_EquityCurveData, double>(
              dataSource: chartData,
              xValueMapper: (_EquityCurveData data, _) => data.x,
              yValueMapper: (_EquityCurveData data, _) => data.y,
              splineType: SplineType.natural,
              enableTooltip: true,
              gradient: LinearGradient(
                colors: isProfit
                    ? [
                        const Color(0xFF4ADE80).withOpacity(0.25),
                        const Color(0xFF4ADE80).withOpacity(0.02),
                      ]
                    : [
                        const Color(0xFFF87171).withOpacity(0.25),
                        const Color(0xFFF87171).withOpacity(0.02),
                      ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderColor: isProfit
                  ? const Color(0xFF4ADE80)
                  : const Color(0xFFF87171),
              borderWidth: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWinLossDistribution(
    WidgetRef ref,
    List<Trade> trades,
    bool isDark,
  ) {
    // Only count closed trades with P&L
    final closedTrades = trades.where((t) => t.pnl != null && !t.isOpen).toList();
    
    if (closedTrades.isEmpty) {
      return _buildChartCard(
        title: 'Win/Loss Distribution',
        subtitle: 'No closed trades yet',
        isDark: isDark,
        child: Container(
          height: 200,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.pie_chart_outline,
                size: 48,
                color: isDark ? Colors.white30 : Colors.black26,
              ),
              const SizedBox(height: 12),
              Text(
                'Close some trades to see distribution',
                style: TextStyle(
                  color: isDark ? Colors.white54 : Colors.black45,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    final winners = closedTrades.where((t) => (t.pnl ?? 0) > 0).length;
    final losers = closedTrades.where((t) => (t.pnl ?? 0) < 0).length;
    final breakeven = closedTrades.length - winners - losers;

    // Only include non-zero values in chart data
    final chartData = <_PieData>[
      if (winners > 0)
        _PieData('Wins', winners.toDouble(), const Color(0xFF4ADE80)),
      if (losers > 0)
        _PieData('Losses', losers.toDouble(), const Color(0xFFF87171)),
      if (breakeven > 0)
        _PieData('Breakeven', breakeven.toDouble(), Colors.grey.shade400),
    ];
    
    // Calculate total for percentage
    final total = closedTrades.length;

    return _buildChartCard(
      title: 'Win/Loss Distribution',
      subtitle:
          '$winners wins • $losers losses${breakeven > 0 ? ' • $breakeven breakeven' : ''}',
      isDark: isDark,
      child: Container(
        height: 320,
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: SfCircularChart(
          margin: EdgeInsets.zero,
          legend: Legend(
            isVisible: true,
            position: LegendPosition.bottom,
            overflowMode: LegendItemOverflowMode.wrap,
            textStyle: TextStyle(
              color: isDark ? Colors.white70 : Colors.black87,
              fontSize: 13,
            ),
          ),
          tooltipBehavior: TooltipBehavior(
            enable: true,
            format: 'point.x: point.y trades',
            color: isDark ? Colors.grey[900] : Colors.white,
            textStyle: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          series: <CircularSeries<_PieData, String>>[
            DoughnutSeries<_PieData, String>(
              dataSource: chartData,
              xValueMapper: (_PieData data, _) => data.category,
              yValueMapper: (_PieData data, _) => data.value,
              pointColorMapper: (_PieData data, _) => data.color,
              dataLabelMapper: (_PieData data, _) =>
                  '${((data.value / total) * 100).toStringAsFixed(1)}%',
              dataLabelSettings: DataLabelSettings(
                isVisible: true,
                labelPosition: ChartDataLabelPosition.inside,
                textStyle: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              innerRadius: '55%',
              radius: '80%',
              explode: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayPerformance(WidgetRef ref, List<Trade> trades, bool isDark) {
    final dayData = AnalyticsService.analyzeDayOfWeek(trades);
    if (dayData.isEmpty) return const SizedBox.shrink();

    final chartData = <_BarData>[];
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    for (var i = 1; i <= 7; i++) {
      final data = dayData[i];
      if (data != null) {
        final pnl = data['totalPnL'] as double;
        chartData.add(_BarData(days[i - 1], pnl));
      }
    }

    return _buildChartCard(
      title: 'Day Performance',
      subtitle: 'Best trading days',
      isDark: isDark,
      child: Container(
        height: 260,
        padding: const EdgeInsets.only(top: 16, right: 8),
        child: SfCartesianChart(
          plotAreaBorderWidth: 0,
          primaryXAxis: CategoryAxis(
            majorGridLines: const MajorGridLines(width: 0),
            axisLine: const AxisLine(width: 0),
            labelStyle: TextStyle(
              color: isDark ? Colors.white70 : Colors.black87,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          primaryYAxis: NumericAxis(
            majorGridLines: MajorGridLines(
              width: 1,
              color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            ),
            axisLine: const AxisLine(width: 0),
            labelStyle: TextStyle(color: Colors.grey[600], fontSize: 11),
            numberFormat: NumberFormat.compact(),
          ),
          tooltipBehavior: TooltipBehavior(
            enable: true,
            color: isDark ? Colors.grey[900] : Colors.white,
            textStyle: TextStyle(color: isDark ? Colors.white : Colors.black87),
          ),
          series: <CartesianSeries<_BarData, String>>[
            ColumnSeries<_BarData, String>(
              dataSource: chartData,
              xValueMapper: (_BarData data, _) => data.category,
              yValueMapper: (_BarData data, _) => data.value,
              pointColorMapper: (_BarData data, _) => data.value >= 0
                  ? const Color(0xFF4ADE80)
                  : const Color(0xFFF87171),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
              width: 0.6,
              spacing: 0.15,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmotionAnalysis(WidgetRef ref, List<Trade> trades, bool isDark) {
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    final emotionData = AnalyticsService.analyzeEmotionPerformance(trades);
    final emotions = emotionData['emotions'] as Map<int, Map<String, dynamic>>;
    final bestEmotion = emotionData['bestEmotion'] as int?;
    final worstEmotion = emotionData['worstEmotion'] as int?;

    if (emotions.isEmpty) {
      return _buildChartCard(
        title: 'Psychology',
        subtitle: 'Track emotions to see patterns',
        isDark: isDark,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          alignment: Alignment.center,
          child: Column(
            children: [
              Icon(
                Icons.psychology_outlined,
                size: 40,
                color: isDark ? Colors.white24 : Colors.black26,
              ),
              const SizedBox(height: 10),
              Text(
                'No emotion data yet',
                style: TextStyle(
                  color: isDark ? Colors.white54 : Colors.black54,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _buildChartCard(
      title: 'Psychology',
      subtitle: 'Performance by emotional state',
      isDark: isDark,
      child: Column(
        children: [
          if (bestEmotion != null && worstEmotion != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildEmotionInsightBox(
                    label: 'Optimal State',
                    emotion: AnalyticsService.getEmotionLabel(bestEmotion),
                    winRate: emotions[bestEmotion]!['winRate'],
                    icon: Icons.sentiment_satisfied_alt,
                    gradient: LinearGradient(
                      colors: [Colors.green.shade400, Colors.green.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildEmotionInsightBox(
                    label: 'High Risk State',
                    emotion: AnalyticsService.getEmotionLabel(worstEmotion),
                    winRate: emotions[worstEmotion]!['winRate'],
                    icon: Icons.sentiment_dissatisfied,
                    gradient: LinearGradient(
                      colors: [Colors.red.shade400, Colors.red.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmotionInsightBox({
    required String label,
    required String emotion,
    required double winRate,
    required IconData icon,
    required LinearGradient gradient,
    required bool isDark,
  }) {
    final isPositive = label == 'Optimal State';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isPositive
              ? (isDark
                    ? const Color(0xFF4ADE80).withOpacity(0.3)
                    : const Color(0xFF16A34A).withOpacity(0.3))
              : (isDark
                    ? const Color(0xFFF87171).withOpacity(0.3)
                    : const Color(0xFFDC2626).withOpacity(0.3)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            emotion,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${winRate.toStringAsFixed(1)}% win rate',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isPositive
                  ? (isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A))
                  : (isDark
                        ? const Color(0xFFF87171)
                        : const Color(0xFFDC2626)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopInstruments(WidgetRef ref, List<Trade> trades, bool isDark) {
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    final bestSymbols = AnalyticsService.getBestSymbols(trades, limit: 5);
    if (bestSymbols.isEmpty) return const SizedBox.shrink();

    return _buildChartCard(
      title: 'Top Instruments',
      subtitle: 'Most profitable trades by instrument',
      isDark: isDark,
      child: Column(
        children: [
          const SizedBox(height: 12),
          ...bestSymbols.asMap().entries.map((entry) {
            final index = entry.key;
            final symbol = entry.value;
            final totalPnL = symbol['totalPnL'] as double;
            final winRate = symbol['winRate'] as double;
            final total = symbol['total'] as int;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.03)
                    : Colors.black.withOpacity(0.02),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          symbol['symbol'] as String,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$total trades • ${winRate.toStringAsFixed(0)}% win',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    NumberFormatters.formatCurrency(
                      totalPnL,
                      preferredCurrency: preferredCurrency,
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: totalPnL >= 0
                          ? (isDark
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFF16A34A))
                          : (isDark
                                ? const Color(0xFFF87171)
                                : const Color(0xFFDC2626)),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStrategyComparison(
    WidgetRef ref,
    List<Trade> trades,
    bool isDark,
  ) {
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    final strategyData = AnalyticsService.analyzeStrategyPerformance(trades);
    if (strategyData.isEmpty) {
      return _buildChartCard(
        title: 'Strategies',
        subtitle: 'Add strategy tags to track',
        isDark: isDark,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          alignment: Alignment.center,
          child: Column(
            children: [
              Icon(
                Icons.track_changes_outlined,
                size: 40,
                color: isDark ? Colors.white24 : Colors.black26,
              ),
              const SizedBox(height: 10),
              Text(
                'No strategy data yet',
                style: TextStyle(
                  color: isDark ? Colors.white54 : Colors.black54,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final sortedStrategies = strategyData.entries.toList()
      ..sort(
        (a, b) => (b.value['totalPnL'] as double).compareTo(
          a.value['totalPnL'] as double,
        ),
      );

    return _buildChartCard(
      title: 'Strategies',
      subtitle: 'Performance by strategy',
      isDark: isDark,
      child: Column(
        children: [
          const SizedBox(height: 12),
          ...sortedStrategies.map((entry) {
            final strategy = entry.key;
            final stats = entry.value;
            final winRate = stats['winRate'] as double;
            final total = stats['total'] as int;
            final totalPnL = stats['totalPnL'] as double;
            final avgR = stats['avgR'] as double;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.03)
                    : Colors.black.withOpacity(0.02),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          strategy,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      Text(
                        NumberFormatters.formatCurrency(
                          totalPnL,
                          preferredCurrency: preferredCurrency,
                        ),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: totalPnL >= 0
                              ? (isDark
                                    ? const Color(0xFF4ADE80)
                                    : const Color(0xFF16A34A))
                              : (isDark
                                    ? const Color(0xFFF87171)
                                    : const Color(0xFFDC2626)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$total trades • ${winRate.toStringAsFixed(0)}% win • ${avgR.toStringAsFixed(2)}R avg',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard({
    required String title,
    required String subtitle,
    required bool isDark,
    Widget? child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.white54 : Colors.black54,
            ),
          ),
          if (child != null) child,
        ],
      ),
    );
  }

  /// Build trading reports section (Premium feature)
  Widget _buildTradingReports(
    WidgetRef ref,
    List<Trade> trades,
    bool isDark,
    bool isPremium,
    BuildContext context,
  ) {
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Reports',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
                letterSpacing: -0.3,
              ),
            ),
            if (!isPremium)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'PRO',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white54 : Colors.black54,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildReportCard(
                'Weekly Report',
                Icons.calendar_view_week,
                Colors.blue,
                isDark,
                isPremium,
                () => _showWeeklyReport(
                  trades,
                  isDark,
                  isPremium,
                  context,
                  preferredCurrency,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildReportCard(
                'Monthly Report',
                Icons.calendar_month,
                Colors.purple,
                isDark,
                isPremium,
                () => _showMonthlyReport(
                  trades,
                  isDark,
                  isPremium,
                  context,
                  preferredCurrency,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReportCard(
    String title,
    IconData icon,
    Color color,
    bool isDark,
    bool isPremium,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isDark ? Colors.white54 : Colors.black54,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: isDark ? Colors.white24 : Colors.black26,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showWeeklyReport(
    List<Trade> trades,
    bool isDark,
    bool isPremium,
    BuildContext context,
    String preferredCurrency,
  ) {
    if (!isPremium) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const PaywallScreen(
            context: PaywallContext.reports,
            showCloseButton: true,
          ),
        ),
      );
      return;
    }

    final report = ReportsService.generateCurrentWeekReport(trades.cast());
    _showReportDialog(report, isDark, context, preferredCurrency);
  }

  void _showMonthlyReport(
    List<Trade> trades,
    bool isDark,
    bool isPremium,
    BuildContext context,
    String preferredCurrency,
  ) {
    if (!isPremium) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const PaywallScreen(
            context: PaywallContext.reports,
            showCloseButton: true,
          ),
        ),
      );
      return;
    }

    final report = ReportsService.generateCurrentMonthReport(trades.cast());
    _showReportDialog(report, isDark, context, preferredCurrency);
  }

  void _showReportDialog(
    TradingReport report,
    bool isDark,
    BuildContext context,
    String preferredCurrency,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        report.period,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Key metrics
                _buildReportMetric(
                  'Total Trades',
                  '${report.totalTrades}',
                  Icons.assessment,
                ),
                _buildReportMetric(
                  'Win Rate',
                  '${report.winRate.toStringAsFixed(1)}%',
                  Icons.trending_up,
                ),
                _buildReportMetric(
                  'Net P&L',
                  NumberFormatters.formatCurrency(
                    report.netPnL,
                    preferredCurrency: preferredCurrency,
                  ),
                  Icons.account_balance_wallet,
                  valueColor: report.netPnL >= 0 ? Colors.green : Colors.red,
                ),
                if (report.profitFactor > 0)
                  _buildReportMetric(
                    'Profit Factor',
                    report.profitFactor.toStringAsFixed(2),
                    Icons.bar_chart,
                  ),
                if (report.bestDay.isNotEmpty)
                  _buildReportMetric('Best Day', report.bestDay, Icons.star),
                if (report.worstDay.isNotEmpty)
                  _buildReportMetric(
                    'Worst Day',
                    report.worstDay,
                    Icons.warning_amber,
                  ),

                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 16),

                // Insights
                Text(
                  'Performance Insights',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),

                ...report.insights.map(
                  (insight) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            insight,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportMetric(
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

// Data models for charts
class _ChartData {
  _ChartData(this.x, this.y);
  final double x;
  final double y;
}

/// Enhanced chart data for equity curve with date and instrument
class _EquityCurveData {
  _EquityCurveData(this.x, this.y, this.date, this.instrument);
  final double x;
  final double y;
  final DateTime date;
  final String instrument;
}

class _PieData {
  _PieData(this.category, this.value, this.color);
  final String category;
  final double value;
  final Color color;
}

class _BarData {
  _BarData(this.category, this.value);
  final String category;
  final double value;
}
