import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/presentation/providers/auth_provider.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/presentation/providers/theme_provider.dart';
import 'package:wolf/presentation/providers/onboarding_provider.dart';
import 'package:wolf/presentation/screens/auth/login_screen.dart';
import 'package:wolf/presentation/screens/auth/signup_screen.dart';
import 'package:wolf/core/constants/trade_enums.dart';

/// Modern profile page - trading identity and self-awareness hub
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditingProfile = false;
  final _nameController = TextEditingController();
  final _taglineController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  void _showLoginOptions(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              'Track Your Journey',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to sync your trades and unlock insights',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
            ),
            const SizedBox(height: 32),
            _buildAuthButton(
              context,
              label: 'Sign In',
              isPrimary: true,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildAuthButton(
              context,
              label: 'Create Account',
              isPrimary: false,
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SignupScreen()),
                );
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthButton(
    BuildContext context, {
    required String label,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: isPrimary ? AppColors.primary : Colors.transparent,
          foregroundColor: isPrimary ? Colors.white : AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: isPrimary
                ? BorderSide.none
                : BorderSide(color: AppColors.primary, width: 2),
          ),
          elevation: isPrimary ? 4 : 0,
          shadowColor: isPrimary ? AppColors.primary.withOpacity(0.4) : null,
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!authState.isAuthenticated) {
      return _buildUnauthenticatedView(context, isDark);
    }

    return _buildAuthenticatedView(context, isDark, authState);
  }

  Widget _buildUnauthenticatedView(BuildContext context, bool isDark) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(title: const Text('Profile'), centerTitle: false),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: screenWidth > 600 ? 400 : double.infinity,
          ),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_outline,
                    size: 64,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Your Trading Identity',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Sign in to track your journey, understand your patterns, and become a better trader',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showLoginOptions(context),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                      shadowColor: AppColors.primary.withOpacity(0.4),
                    ),
                    child: const Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthenticatedView(
    BuildContext context,
    bool isDark,
    AuthState authState,
  ) {
    final tradesAsync = ref.watch(tradesProvider);
    final user = authState.user!;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              setState(() {
                _isEditingProfile = !_isEditingProfile;
                if (_isEditingProfile) {
                  _nameController.text = user.name;
                  _taglineController.text = user.tagline ?? '';
                }
              });
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: screenWidth > 600 ? 500 : double.infinity,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, user, isDark),
                const SizedBox(height: 32),
                  tradesAsync.when(
                  data: (trades) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCoreSnapshot(context, trades, isDark),
                      const SizedBox(height: 32),
                      _buildPreferences(context, isDark),
                      const SizedBox(height: 32),
                      _buildAccountSection(context, isDark),
                      const SizedBox(height: 24),
                    ],
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, __) => const SizedBox(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, user, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.15),
            AppColors.primary.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          if (_isEditingProfile) ...[
            TextField(
              controller: _nameController,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                labelText: 'Name',
                filled: true,
                fillColor: isDark
                    ? AppColors.surfaceDark.withOpacity(0.5)
                    : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _taglineController,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                labelText: 'Tagline (optional)',
                hintText: 'e.g., Momentum day trader',
                filled: true,
                fillColor: isDark
                    ? AppColors.surfaceDark.withOpacity(0.5)
                    : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() => _isEditingProfile = false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await ref
                          .read(authProvider.notifier)
                          .updateProfile(
                            name: _nameController.text,
                            tagline: _taglineController.text.isEmpty
                                ? null
                                : _taglineController.text,
                          );
                      setState(() => _isEditingProfile = false);
                      HapticFeedback.lightImpact();
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ] else ...[
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.4),
                  width: 3,
                ),
              ),
              child: Center(
                child: Text(
                  user.initials,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            if (user.tagline != null) ...[
              const SizedBox(height: 4),
              Text(
                user.tagline!,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDark.withOpacity(0.5)
                    : Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Member since ${user.memberSince}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCoreSnapshot(BuildContext context, List trades, bool isDark) {
    final totalTrades = trades.length;
    final closedTrades = trades.where((t) => !t.isOpen).toList();
    final winningTrades = closedTrades.where((t) => (t.pnl ?? 0) > 0).length;
    final winRate = closedTrades.isEmpty
        ? 0.0
        : (winningTrades / closedTrades.length) * 100;

    final totalProfit = closedTrades
        .where((t) => (t.pnl ?? 0) > 0)
        .fold<double>(0, (sum, t) => sum + (t.pnl ?? 0));
    final totalLoss = closedTrades
        .where((t) => (t.pnl ?? 0) < 0)
        .fold<double>(0, (sum, t) => sum + (t.pnl ?? 0).abs());
    final avgRR = totalLoss == 0 ? 0.0 : totalProfit / totalLoss;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Core Snapshot',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.show_chart,
                label: 'Total Trades',
                value: totalTrades.toString(),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.trending_up,
                label: 'Win Rate',
                value: '${winRate.toStringAsFixed(0)}%',
                isDark: isDark,
                color: winRate >= 50 ? AppColors.profit : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.insights,
                label: 'Avg R:R',
                value: avgRR.toStringAsFixed(2),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.psychology_outlined,
                label: 'Discipline',
                value: '${_calculateDisciplineScore(trades)}%',
                isDark: isDark,
                color: AppColors.primary,
                highlighted: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  int _calculateDisciplineScore(List trades) {
    if (trades.isEmpty) return 0;

    int score = 100;

    // Deduct points for emotional trades
    final emotionalTrades = trades
        .where(
          (t) =>
              t.emotionBefore != null &&
              (t.emotionBefore! <= 4 || t.emotionBefore! >= 8),
        )
        .length;
    score -= (emotionalTrades / trades.length * 30).round();

    // Deduct points for trades with mistakes
    final tradesWithMistakes = trades.where((t) => t.mistakes != null).length;
    score -= (tradesWithMistakes / trades.length * 20).round();

    return score.clamp(0, 100);
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required bool isDark,
    Color? color,
    bool highlighted = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted
            ? (color ?? AppColors.primary).withOpacity(0.1)
            : (isDark ? AppColors.surfaceDark : AppColors.surface),
        borderRadius: BorderRadius.circular(16),
        border: highlighted
            ? Border.all(
                color: (color ?? AppColors.primary).withOpacity(0.3),
                width: 1.5,
              )
            : Border.all(color: AppColors.border.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color ?? AppColors.textSecondary),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color ?? AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBehavioralSummary(
    BuildContext context,
    List trades,
    bool isDark,
  ) {
    final insights = _generateInsights(trades);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Trading Behavior',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        ...insights.map(
          (insight) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildInsightRow(insight['icon'], insight['text'], isDark),
          ),
        ),
      ],
    );
  }

  List<Map<String, dynamic>> _generateInsights(List trades) {
    final insights = <Map<String, dynamic>>[];

    if (trades.isEmpty) {
      insights.add({
        'icon': Icons.lightbulb_outline,
        'text': 'Start logging trades to see patterns',
      });
      return insights;
    }

    // Most profitable market
    final marketPnL = <Market, double>{};
    for (final trade in trades) {
      if (!trade.isOpen && trade.pnl != null) {
        marketPnL[trade.market] = (marketPnL[trade.market] ?? 0) + trade.pnl!;
      }
    }
    if (marketPnL.isNotEmpty) {
      final bestMarket = marketPnL.entries
          .reduce((a, b) => a.value > b.value ? a : b)
          .key;
      insights.add({
        'icon': Icons.star_outline,
        'text': 'You perform best in ${bestMarket.displayName}',
      });
    }

    // Emotional pattern
    final emotionalTrades = trades
        .where((t) => t.emotionBefore != null && t.emotionBefore! <= 4)
        .toList();
    if (emotionalTrades.isNotEmpty) {
      final emotionalLosses = emotionalTrades
          .where((t) => !t.isOpen && (t.pnl ?? 0) < 0)
          .length;
      if (emotionalLosses > emotionalTrades.length * 0.6) {
        insights.add({
          'icon': Icons.warning_amber_outlined,
          'text': 'Most losses follow emotional trades',
        });
      }
    }

    // Trading frequency
    if (trades.length >= 10) {
      insights.add({
        'icon': Icons.check_circle_outline,
        'text': 'You maintain consistent journaling',
      });
    }

    return insights;
  }

  Widget _buildInsightRow(IconData icon, String text, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTradingRules(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Trading Rules & Style',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            TextButton.icon(
              onPressed: () {
                // TODO: Edit rules
              },
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildRuleItem('Max trades per day', '3', Icons.bar_chart, isDark),
        const SizedBox(height: 8),
        _buildRuleItem('Risk per trade', '1-2%', Icons.shield_outlined, isDark),
        const SizedBox(height: 8),
        _buildRuleItem(
          'Preferred sessions',
          'Morning',
          Icons.wb_sunny_outlined,
          isDark,
        ),
      ],
    );
  }

  Widget _buildRuleItem(
    String label,
    String value,
    IconData icon,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferences(BuildContext context, bool isDark) {
    final currency = ref.watch(preferredCurrencyProvider);
    final tradingPrefs = ref.watch(userTradingPreferencesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trading Profile',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        _buildPreferenceItem(
          context,
          'Primary Market',
          tradingPrefs.primaryMarket ?? 'Not set',
          Icons.candlestick_chart_outlined,
          isDark,
          onTap: () => _showMarketSelector(context, isDark),
        ),
        const SizedBox(height: 8),
        _buildPreferenceItem(
          context,
          'Trading Frequency',
          tradingPrefs.tradingFrequency ?? 'Not set',
          Icons.schedule_outlined,
          isDark,
          onTap: () => _showFrequencySelector(context, isDark),
        ),
        const SizedBox(height: 8),
        _buildPreferenceItem(
          context,
          'Experience Level',
          tradingPrefs.experienceLevel ?? 'Not set',
          Icons.trending_up_outlined,
          isDark,
          onTap: () => _showExperienceSelector(context, isDark),
        ),
        const SizedBox(height: 24),
        Text(
          'App Settings',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        _buildPreferenceItem(
          context,
          'Default Currency',
          _getCurrencyDisplayName(currency),
          _getCurrencyIcon(currency),
          isDark,
          onTap: () => _showCurrencySelector(context, isDark),
        ),
        const SizedBox(height: 8),
        _buildPreferenceItem(
          context,
          'Theme',
          isDark ? 'Dark' : 'Light',
          Icons.brightness_6_outlined,
          isDark,
          onTap: () => _showThemeSelector(context, isDark),
        ),
      ],
    );
  }

  String _getCurrencyDisplayName(String currency) {
    switch (currency) {
      case 'USD':
        return 'USD (\$)';
      case 'INR':
        return 'INR (₹)';
      case 'EUR':
        return 'EUR (€)';
      case 'GBP':
        return 'GBP (£)';
      case 'JPY':
        return 'JPY (¥)';
      default:
        return currency;
    }
  }

  IconData _getCurrencyIcon(String currency) {
    switch (currency) {
      case 'USD':
        return Icons.attach_money;
      case 'INR':
        return Icons.currency_rupee;
      case 'EUR':
        return Icons.euro;
      case 'GBP':
        return Icons.currency_pound;
      case 'JPY':
        return Icons.currency_yen;
      default:
        return Icons.monetization_on_outlined;
    }
  }

  void _showMarketSelector(BuildContext context, bool isDark) {
    final markets = ['Stocks', 'Options', 'Futures', 'Forex', 'Crypto'];
    final currentMarket = ref
        .read(userTradingPreferencesProvider)
        .primaryMarket;

    _showOptionSelector(
      context,
      isDark,
      title: 'Select Primary Market',
      options: markets,
      currentValue: currentMarket,
      onSelect: (value) {
        ref
            .read(userTradingPreferencesProvider.notifier)
            .setPrimaryMarket(value);
      },
    );
  }

  void _showFrequencySelector(BuildContext context, bool isDark) {
    final frequencies = ['Daily', 'Few times a week', 'Weekly', 'Monthly'];
    final currentFrequency = ref
        .read(userTradingPreferencesProvider)
        .tradingFrequency;

    _showOptionSelector(
      context,
      isDark,
      title: 'Trading Frequency',
      options: frequencies,
      currentValue: currentFrequency,
      onSelect: (value) {
        ref
            .read(userTradingPreferencesProvider.notifier)
            .setTradingFrequency(value);
      },
    );
  }

  void _showExperienceSelector(BuildContext context, bool isDark) {
    final levels = ['Beginner', 'Intermediate', 'Advanced', 'Professional'];
    final currentLevel = ref
        .read(userTradingPreferencesProvider)
        .experienceLevel;

    _showOptionSelector(
      context,
      isDark,
      title: 'Experience Level',
      options: levels,
      currentValue: currentLevel,
      onSelect: (value) {
        ref
            .read(userTradingPreferencesProvider.notifier)
            .setExperienceLevel(value);
      },
    );
  }

  void _showCurrencySelector(BuildContext context, bool isDark) {
    // Only support USD, EUR, INR per our API limitation
    final currencies = ['USD', 'EUR', 'INR'];
    final currentCurrency = ref.read(preferredCurrencyProvider);

    _showOptionSelector(
      context,
      isDark,
      title: 'Select Currency',
      options: currencies,
      currentValue: currentCurrency,
      displayBuilder: (currency) => _getCurrencyDisplayName(currency),
      onSelect: (value) {
        ref.read(preferredCurrencyProvider.notifier).setCurrency(value);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Currency changed to ${_getCurrencyDisplayName(value)}'),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      },
    );
  }

  void _showThemeSelector(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Select Theme',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            _buildThemeOption(
              context,
              'Light',
              ThemeMode.light,
              Icons.wb_sunny_outlined,
              isDark,
            ),
            const SizedBox(height: 8),
            _buildThemeOption(
              context,
              'Dark',
              ThemeMode.dark,
              Icons.nightlight_outlined,
              isDark,
            ),
            const SizedBox(height: 8),
            _buildThemeOption(
              context,
              'System',
              ThemeMode.system,
              Icons.settings_suggest_outlined,
              isDark,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    String label,
    ThemeMode mode,
    IconData icon,
    bool isDark,
  ) {
    final currentMode = ref.watch(themeModeProvider);
    final isSelected = currentMode == mode;

    return InkWell(
      onTap: () {
        // Pop first to avoid context issues during theme rebuild
        Navigator.pop(context);
        HapticFeedback.selectionClick();
        // Defer theme change until after the frame completes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(themeModeProvider.notifier).setThemeMode(mode);
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : (isDark ? AppColors.surfaceDark : AppColors.surface),
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? AppColors.primary : null,
                ),
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: AppColors.primary, size: 24),
          ],
        ),
      ),
    );
  }

  void _showOptionSelector(
    BuildContext context,
    bool isDark, {
    required String title,
    required List<String> options,
    required String? currentValue,
    required ValueChanged<String> onSelect,
    String Function(String)? displayBuilder,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            ...options.map((option) {
              final isSelected = option == currentValue;
              final displayText = displayBuilder?.call(option) ?? option;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () {
                    onSelect(option);
                    Navigator.pop(context);
                    HapticFeedback.selectionClick();
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.1)
                          : (isDark
                                ? Colors.white.withOpacity(0.05)
                                : AppColors.surface),
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected
                          ? Border.all(color: AppColors.primary, width: 2)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayText,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: isSelected ? AppColors.primary : null,
                            ),
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                            size: 24,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferenceItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    bool isDark, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, size: 20, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountSection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account & Safety',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 16),
        _buildActionButton(
          context,
          'Export Data',
          Icons.download_outlined,
          isDark,
          onTap: () {
            // TODO: Export data
          },
        ),
        const SizedBox(height: 8),
        _buildActionButton(
          context,
          'Backup & Sync',
          Icons.cloud_upload_outlined,
          isDark,
          onTap: () {
            // TODO: Backup
          },
        ),
        const SizedBox(height: 8),
        _buildActionButton(
          context,
          'Logout',
          Icons.logout,
          isDark,
          isDestructive: true,
          onTap: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Logout'),
                content: const Text(
                  'Are you sure you want to logout? Your data will remain safely stored.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Logout'),
                  ),
                ],
              ),
            );
            if (confirmed == true && context.mounted) {
              await ref.read(authProvider.notifier).signOut();
              HapticFeedback.lightImpact();
            }
          },
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    bool isDark, {
    bool isDestructive = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDestructive
              ? AppColors.error.withOpacity(0.1)
              : (isDark ? AppColors.surfaceDark : AppColors.surface),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDestructive ? AppColors.error : AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDestructive
                      ? AppColors.error
                      : AppColors.textPrimary,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: isDestructive ? AppColors.error : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
