import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/constants/trade_enums.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/providers/subscription_provider.dart';
import 'package:wolf/presentation/providers/auth_provider.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/presentation/screens/paywall/paywall_screen.dart';
import 'package:wolf/presentation/screens/auth/login_screen.dart';
import 'package:wolf/presentation/screens/auth/signup_screen.dart';
import 'package:wolf/presentation/widgets/trade_image_uploader.dart';
import 'package:wolf/data/services/free_plan_limit_service.dart';
import 'package:wolf/data/services/currency_service.dart';
import 'package:wolf/data/services/currency_api_service.dart';

/// Modern step-based Add Trade screen with professional UI
class AddTradeScreen extends ConsumerStatefulWidget {
  const AddTradeScreen({super.key});

  @override
  ConsumerState<AddTradeScreen> createState() => _AddTradeScreenState();
}

class _AddTradeScreenState extends ConsumerState<AddTradeScreen> {
  final PageController _pageController = PageController();
  final ScrollController _step1ScrollController = ScrollController();
  int _currentStep = 0;
  final int _totalSteps = 5;

  // Form data
  TradeDirection? _direction;
  Market? _market;
  String _symbol = '';
  double? _quantity;
  double? _entryPrice;
  double? _exitPrice;
  double? _stopLoss;
  double? _target;
  int? _emotion;
  String _customEmotion = '';
  bool _isCustomEmotion = false;
  String _strategy = '';
  String _notes = '';
  String _otherMarketNotes = '';
  MistakeCategory? _selectedMistake;
  List<TradeImage> _tradeImages = [];
  String _tradeCurrency = 'USD'; // Currency for this trade's prices

  // Controllers
  final TextEditingController _symbolController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _leverageController = TextEditingController();
  final TextEditingController _entryController = TextEditingController();
  final TextEditingController _exitController = TextEditingController();
  final TextEditingController _customEmotionController =
      TextEditingController();
  final TextEditingController _slController = TextEditingController();
  final TextEditingController _tpController = TextEditingController();
  final TextEditingController _strategyController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _otherMarketController = TextEditingController();

  bool _showLeverage = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _pageController.dispose();
    _step1ScrollController.dispose();
    _symbolController.dispose();
    _quantityController.dispose();
    _leverageController.dispose();
    _entryController.dispose();
    _exitController.dispose();
    _slController.dispose();
    _tpController.dispose();
    _strategyController.dispose();
    _notesController.dispose();
    _otherMarketController.dispose();
    _customEmotionController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      HapticFeedback.lightImpact();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _saveTrade();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _direction != null && _market != null;
      case 1:
        return _symbol.isNotEmpty && _quantity != null && _quantity! > 0;
      case 2:
        return _entryPrice != null && _entryPrice! > 0;
      case 3:
        return _emotion != null ||
            (_isCustomEmotion && _customEmotion.isNotEmpty);
      case 4:
        return true;
      default:
        return false;
    }
  }

  Future<void> _saveTrade() async {
    if (_isSaving) return;

    // Check free plan limits
    final isPremium = ref.read(isPremiumProvider);
    final tradesAsync = ref.read(tradesProvider);

    final allTrades = tradesAsync.value ?? [];
    final canAdd = await FreePlanLimitService.canAddTradeToday(
      allTrades,
      isPremium,
    );

    if (!canAdd) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    color: AppColors.warning,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Daily Limit Reached',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You\'ve logged 3 trades today.',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Upgrade to Premium for unlimited daily trades and full analytics access.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Maybe Later',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PaywallScreen(
                        context: PaywallContext.dailyTradeLimit,
                        showCloseButton: true,
                      ),
                    ),
                  );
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
                  'Upgrade Now',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        );
      }
      return;
    }

    setState(() => _isSaving = true);

    try {
      final now = DateTime.now();
      final isOpen = _exitPrice == null;

      double? pnl;
      if (!isOpen && _exitPrice != null) {
        final multiplier = _direction == TradeDirection.long ? 1 : -1;
        pnl = (_exitPrice! - _entryPrice!) * _quantity! * multiplier;
      }

      // Store local file paths only (no cloud upload)
      final List<String> imagePaths = [];
      for (final image in _tradeImages) {
        if (image.file != null) {
          imagePaths.add(image.file!.path);
        }
      }

      // Combine notes with other market notes and custom emotion if applicable
      String finalNotes = _notes;
      if (_market == Market.other && _otherMarketNotes.isNotEmpty) {
        finalNotes = 'Market: $_otherMarketNotes\n\n$_notes';
      }
      if (_isCustomEmotion && _customEmotion.isNotEmpty) {
        final emotionNote = 'Emotion: $_customEmotion';
        finalNotes = finalNotes.isEmpty
            ? emotionNote
            : '$emotionNote\n\n$finalNotes';
      }

      final trade = Trade(
        tradeDate: now,
        instrument: _symbol,
        market: _market!,
        direction: _direction!,
        entryPrice: _entryPrice!,
        exitPrice: _exitPrice,
        stopLoss: _stopLoss,
        target: _target,
        quantity: _quantity!,
        pnl: pnl,
        currency: _tradeCurrency, // Use the selected trade currency
        strategy: _strategy.isEmpty ? null : _strategy,
        emotionBefore: _isCustomEmotion ? null : _emotion,
        notes: finalNotes.isEmpty ? null : finalNotes,
        mistakes: _selectedMistake?.displayName,
        screenshots: imagePaths,
        isOpen: isOpen,
        createdAt: now,
        updatedAt: now,
      );

      final success = await ref
          .read(tradeFormProvider.notifier)
          .addTrade(trade);

      if (mounted && success) {
        HapticFeedback.mediumImpact();
        Navigator.pop(context);

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  isOpen
                      ? 'Open trade logged successfully'
                      : 'Trade saved successfully',
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.profit,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        // Soft login prompt for first trade (if not authenticated)
        final authState = ref.read(authProvider);
        if (!authState.isAuthenticated && allTrades.isEmpty) {
          // This is the first trade and user is not logged in
          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted) {
              _showSoftLoginPrompt(context);
            }
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  double? get _calculatedPnL {
    if (_entryPrice == null || _exitPrice == null || _quantity == null) {
      return null;
    }
    final multiplier = _direction == TradeDirection.long ? 1 : -1;
    return (_exitPrice! - _entryPrice!) * _quantity! * multiplier;
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0:
        return 'Direction & Market';
      case 1:
        return 'Position Details';
      case 2:
        return 'Price Levels';
      case 3:
        return 'Mindset';
      case 4:
        return 'Review & Notes';
      default:
        return '';
    }
  }

  IconData _getMarketIcon(Market market) {
    switch (market) {
      case Market.stocks:
        return Icons.candlestick_chart_rounded;
      case Market.forex:
        return Icons.currency_exchange_rounded;
      case Market.crypto:
        return Icons.currency_bitcoin_rounded;
      case Market.options:
        return Icons.account_tree_rounded;
      case Market.futures:
        return Icons.timeline_rounded;
      case Market.commodities:
        return Icons.inventory_2_rounded;
      case Market.other:
        return Icons.more_horiz_rounded;
    }
  }

  void _showHelpDialog(String title, String description, List<String> tips) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            if (tips.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Tips:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              ...tips.map(
                (tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: AppColors.profit,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tip,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _showSoftLoginPrompt(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.7),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.cloud_done_outlined,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Secure Your Data',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Great start! Create an account to:',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
            _buildBenefit(
              Icons.backup_rounded,
              'Never lose your trades',
              isDark,
            ),
            const SizedBox(height: 10),
            _buildBenefit(Icons.sync_rounded, 'Sync across devices', isDark),
            const SizedBox(height: 10),
            _buildBenefit(
              Icons.analytics_outlined,
              'Advanced analytics & reports',
              isDark,
            ),
            const SizedBox(height: 10),
            _buildBenefit(
              Icons.insights_rounded,
              'AI-powered insights',
              isDark,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Maybe Later',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SignupScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text(
              'Sign Up Free',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefit(IconData icon, String text, bool isDark) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: screenWidth > 600 ? 500 : double.infinity,
            ),
            child: Column(
              children: [
                _buildCompactHeader(isDark),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (index) =>
                        setState(() => _currentStep = index),
                    children: [
                      _buildStep1(),
                      _buildStep2(),
                      _buildStep3(),
                      _buildStep4(),
                      _buildStep5(),
                    ],
                  ),
                ),
                _buildBottomBar(isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border.withOpacity(0.1)),
        ),
      ),
      child: Column(
        children: [
          // Top row with close and title
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.border.withOpacity(0.2),
                    ),
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New Trade',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getStepTitle(),
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentStep + 1} / $_totalSteps',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / _totalSteps,
              backgroundColor: AppColors.border.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep1() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      controller: _step1ScrollController,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Trade Direction'),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _DirectionCard(
                  label: 'Long',
                  subtitle: 'Buy / Bullish',
                  icon: Icons.trending_up_rounded,
                  color: AppColors.profit,
                  isSelected: _direction == TradeDirection.long,
                  onTap: () {
                    setState(() => _direction = TradeDirection.long);
                    HapticFeedback.mediumImpact();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DirectionCard(
                  label: 'Short',
                  subtitle: 'Sell / Bearish',
                  icon: Icons.trending_down_rounded,
                  color: AppColors.loss,
                  isSelected: _direction == TradeDirection.short,
                  onTap: () {
                    setState(() => _direction = TradeDirection.short);
                    HapticFeedback.mediumImpact();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildSectionTitle('Market'),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.1,
            children: Market.values.map((market) {
              return _MarketCard(
                label: market.displayName,
                icon: _getMarketIcon(market),
                isSelected: _market == market,
                onTap: () {
                  setState(() => _market = market);
                  HapticFeedback.lightImpact();

                  // Auto-scroll when "Other" is selected
                  if (market == Market.other) {
                    Future.delayed(const Duration(milliseconds: 100), () {
                      if (_step1ScrollController.hasClients) {
                        _step1ScrollController.animateTo(
                          _step1ScrollController.position.maxScrollExtent,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    });
                  }
                },
              );
            }).toList(),
          ),
          // Show notes field when "Other" is selected
          if (_market == Market.other) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDark.withOpacity(0.5)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.edit_note_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Describe your market',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _otherMarketController,
                    maxLines: 2,
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'e.g., Real Estate, Bonds, NFTs...',
                      hintStyle: TextStyle(
                        color: AppColors.textSecondary.withOpacity(0.5),
                      ),
                      filled: true,
                      fillColor: isDark
                          ? AppColors.backgroundDark
                          : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.all(14),
                    ),
                    onChanged: (v) => setState(() => _otherMarketNotes = v),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Trading Instrument'),
          const SizedBox(height: 4),
          Text(
            'Enter the symbol or ticker',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _symbolController,
            hint: 'e.g., AAPL, BTC/USD, EUR/USD',
            icon: Icons.search_rounded,
            uppercase: true,
            onChanged: (v) => setState(() => _symbol = v.toUpperCase()),
          ),
          const SizedBox(height: 28),
          _buildSectionTitle('Position Size'),
          const SizedBox(height: 4),
          Text(
            'Number of shares, lots, or contracts',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _quantityController,
            hint: '0.00',
            icon: Icons.numbers_rounded,
            keyboardType: TextInputType.number,
            suffix: 'units',
            onChanged: (v) => setState(() => _quantity = double.tryParse(v)),
          ),
          const SizedBox(height: 16),
          _buildLeverageButton(),
          if (_showLeverage) ...[
            const SizedBox(height: 12),
            _buildTextField(
              controller: _leverageController,
              hint: '1.0',
              icon: Icons.sync_alt_rounded,
              keyboardType: TextInputType.number,
              suffix: 'x',
              onChanged: (_) {},
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStep3() {
    final supportedCurrencies = ['USD', 'EUR', 'INR'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Currency Selector
          Row(
            children: [
              Icon(
                Icons.currency_exchange_rounded,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Trade Currency',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _showHelpDialog(
                  'Trade Currency',
                  'Select the currency in which you entered this trade. Your profit/loss will be automatically converted to your preferred currency.',
                  [
                    'Choose the currency of your trading account',
                    'P&L will show in your preferred currency',
                    'Live exchange rates are used for conversion',
                  ],
                ),
                child: Icon(
                  Icons.help_outline_rounded,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: supportedCurrencies.map((currency) {
                final isSelected = _tradeCurrency == currency;
                final symbol = CurrencyApiService.getSymbol(currency);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _tradeCurrency = currency),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.accent
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Column(
                        children: [
                          Text(
                            symbol,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            currency,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white.withOpacity(0.8)
                                  : AppColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Entry Price'),
          const SizedBox(height: 12),
          _PriceFieldWithHelp(
            controller: _entryController,
            label: 'Entry Price',
            icon: Icons.login_rounded,
            currencySymbol: CurrencyApiService.getSymbol(_tradeCurrency),
            onChanged: (v) => setState(() => _entryPrice = double.tryParse(v)),
            onHelpTap: () => _showHelpDialog(
              'Entry Price',
              'The price at which you opened your position. This is the buying price for long trades or selling price for short trades.',
              [
                'Always log your actual entry, not your planned entry',
                'Include any slippage in the final price',
              ],
            ),
          ),
          const SizedBox(height: 16),
          _PriceFieldWithHelp(
            controller: _exitController,
            label: 'Exit Price (optional)',
            icon: Icons.logout_rounded,
            currencySymbol: CurrencyApiService.getSymbol(_tradeCurrency),
            onChanged: (v) => setState(() => _exitPrice = double.tryParse(v)),
            onHelpTap: () => _showHelpDialog(
              'Exit Price',
              'The price at which you closed your position. Leave empty if the trade is still open.',
              [
                'Update this later when you close the trade',
                'For partial exits, log as separate trades',
              ],
            ),
          ),
          if (_calculatedPnL != null) ...[
            const SizedBox(height: 16),
            _buildPnLCard(),
          ],
          // Open trade info
          if (_exitPrice == null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.info.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: AppColors.info,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No exit price? This will be saved as an open trade. You can update it later from your trade history.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.info,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 28),
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                size: 18,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Text(
                'Risk Management',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Optional',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _PriceFieldWithHelp(
            controller: _slController,
            label: 'Stop Loss',
            icon: Icons.remove_circle_outline_rounded,
            currencySymbol: CurrencyApiService.getSymbol(_tradeCurrency),
            onChanged: (v) => setState(() => _stopLoss = double.tryParse(v)),
            onHelpTap: () => _showHelpDialog(
              'Stop Loss',
              'A predetermined price level where you\'ll exit to limit your losses. It\'s your safety net to protect your capital.',
              [
                'Set before entering the trade',
                'Common: 1-3% of account per trade',
                'Never move it further from entry',
              ],
            ),
          ),
          const SizedBox(height: 12),
          _PriceFieldWithHelp(
            controller: _tpController,
            label: 'Take Profit',
            icon: Icons.flag_rounded,
            currencySymbol: CurrencyApiService.getSymbol(_tradeCurrency),
            onChanged: (v) => setState(() => _target = double.tryParse(v)),
            onHelpTap: () => _showHelpDialog(
              'Take Profit',
              'Your target price to exit with profits. Having a clear target helps maintain discipline and avoid greed.',
              [
                'Aim for 2:1 or 3:1 risk-reward ratio',
                'Consider partial profit-taking',
                'Base on technical levels',
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep4() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Trading Mindset'),
          const SizedBox(height: 4),
          Text(
            'How confident did you feel taking this trade?',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ...List.generate(5, (index) {
            final value = (index + 1) * 2;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MindsetOption(
                value: value,
                isSelected: !_isCustomEmotion && _emotion == value,
                onTap: () {
                  setState(() {
                    _emotion = value;
                    _isCustomEmotion = false;
                  });
                  HapticFeedback.mediumImpact();
                },
              ),
            );
          }),
          // "Other" option for custom emotion
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () {
                setState(() => _isCustomEmotion = true);
                HapticFeedback.mediumImpact();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _isCustomEmotion
                      ? AppColors.primary.withOpacity(0.1)
                      : (isDark ? AppColors.surfaceDark : AppColors.surface),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isCustomEmotion
                        ? AppColors.primary
                        : AppColors.border,
                    width: _isCustomEmotion ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _isCustomEmotion
                            ? AppColors.primary.withOpacity(0.15)
                            : AppColors.textSecondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        color: _isCustomEmotion
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Other',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: _isCustomEmotion
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: _isCustomEmotion
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Describe your own feeling',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_isCustomEmotion)
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                  ],
                ),
              ),
            ),
          ),
          // Custom emotion input field
          if (_isCustomEmotion) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDark.withOpacity(0.5)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: TextField(
                controller: _customEmotionController,
                autofocus: true,
                maxLines: 2,
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  hintText:
                      'e.g., Nervous but excited, Cautiously optimistic...',
                  hintStyle: TextStyle(
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                onChanged: (v) => setState(() => _customEmotion = v),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.psychology_outlined,
                  size: 22,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Tracking your emotional state helps identify patterns between mindset and trading performance.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep5() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Strategy field
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.track_changes, size: 20, color: Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Strategy',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Name your trading strategy for analytics',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceDark.withOpacity(0.5)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.blue.withOpacity(0.2)),
            ),
            child: TextField(
              controller: _strategyController,
              style: const TextStyle(fontSize: 15),
              decoration: InputDecoration(
                hintText: 'e.g., Breakout, Support Bounce, Trend Following',
                hintStyle: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.4),
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
              onChanged: (v) => setState(() => _strategy = v),
            ),
          ),
          const SizedBox(height: 24),

          // Prominent notes section with icon
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.note_alt_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trade Notes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Record your analysis, strategy, or lessons',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.surfaceDark.withOpacity(0.5)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            ),
            child: TextField(
              controller: _notesController,
              maxLines: 5,
              style: const TextStyle(fontSize: 15, height: 1.5),
              decoration: InputDecoration(
                hintText:
                    'What was your reasoning for this trade?\nWhat could you improve?\n\nTip: Include entry reasons, risk management, and exit plan.',
                hintStyle: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.4),
                ),
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
              onChanged: (v) => setState(() => _notes = v),
            ),
          ),
          const SizedBox(height: 24),

          // Chart Screenshots
          _buildSectionTitle('Screenshots'),
          const SizedBox(height: 4),
          Text(
            'Attach chart images for future reference',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          TradeImageUploader(
            images: _tradeImages,
            onImagesChanged: (images) {
              setState(() => _tradeImages = images);
            },
          ),
          const SizedBox(height: 24),

          // Mistake Tags
          _buildSectionTitle('Mistake Category'),
          const SizedBox(height: 4),
          Text(
            'Select if this trade had any issues',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MistakeCategory.values.map((mistake) {
              final isSelected = _selectedMistake == mistake;
              return GestureDetector(
                onTap: () {
                  setState(
                    () => _selectedMistake = isSelected ? null : mistake,
                  );
                  HapticFeedback.lightImpact();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.loss.withOpacity(0.1)
                        : (isDark ? AppColors.surfaceDark : AppColors.surface),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.loss.withOpacity(0.5)
                          : AppColors.border.withOpacity(0.2),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    mistake.displayName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.loss
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool uppercase = false,
    TextInputType keyboardType = TextInputType.text,
    String? suffix,
    required Function(String) onChanged,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextField(
      controller: controller,
      textCapitalization: uppercase
          ? TextCapitalization.characters
          : TextCapitalization.none,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary.withOpacity(0.5),
        ),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 22),
        suffix: suffix != null
            ? Text(
                suffix,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              )
            : null,
        filled: true,
        fillColor: isDark
            ? AppColors.surfaceDark.withOpacity(0.5)
            : AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      onChanged: onChanged,
    );
  }

  Widget _buildLeverageButton() {
    return GestureDetector(
      onTap: () => setState(() => _showLeverage = !_showLeverage),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: _showLeverage
              ? AppColors.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _showLeverage
                ? AppColors.primary.withOpacity(0.3)
                : AppColors.border.withOpacity(0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _showLeverage ? Icons.remove_rounded : Icons.add_rounded,
              size: 18,
              color: _showLeverage
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              _showLeverage ? 'Remove Leverage' : 'Add Leverage',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _showLeverage
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPnLCard() {
    final isProfit = _calculatedPnL! >= 0;
    final preferredCurrency = ref.watch(preferredCurrencyProvider);

    // Get the P&L in trade currency
    final pnlInTradeCurrency = _calculatedPnL!;
    final tradeCurrencySymbol = CurrencyApiService.getSymbol(
      _tradeCurrency,
    );

    // Convert to preferred currency if different
    final bool needsConversion = _tradeCurrency != preferredCurrency;
    double? pnlInPreferredCurrency;
    String? preferredSymbol;

    if (needsConversion) {
      pnlInPreferredCurrency = CurrencyApiService.convert(
        amount: pnlInTradeCurrency,
        from: _tradeCurrency,
        to: preferredCurrency,
      );
      preferredSymbol = CurrencyApiService.getSymbol(preferredCurrency);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (isProfit ? AppColors.profit : AppColors.loss).withOpacity(0.1),
            (isProfit ? AppColors.profit : AppColors.loss).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: (isProfit ? AppColors.profit : AppColors.loss).withOpacity(
            0.3,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isProfit ? AppColors.profit : AppColors.loss).withOpacity(
                0.15,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isProfit
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: isProfit ? AppColors.profit : AppColors.loss,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated P&L',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${isProfit ? '+' : ''}$tradeCurrencySymbol${pnlInTradeCurrency.abs().toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 22,
                    color: isProfit ? AppColors.profit : AppColors.loss,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (needsConversion && pnlInPreferredCurrency != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '≈ ${isProfit ? '+' : ''}$preferredSymbol${pnlInPreferredCurrency.abs().toStringAsFixed(2)} $preferredCurrency',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(bool isDark) {
    final canProceed = _canProceed();
    final isLastStep = _currentStep == _totalSteps - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.border.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          if (_currentStep > 0)
            GestureDetector(
              onTap: _previousStep,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border.withOpacity(0.2)),
                ),
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          if (_currentStep > 0) const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: canProceed && !_isSaving ? _nextStep : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  gradient: canProceed
                      ? LinearGradient(
                          colors: [
                            isLastStep ? AppColors.profit : AppColors.primary,
                            (isLastStep ? AppColors.profit : AppColors.primary)
                                .withOpacity(0.8),
                          ],
                        )
                      : null,
                  color: !canProceed ? AppColors.border.withOpacity(0.3) : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: canProceed
                      ? [
                          BoxShadow(
                            color:
                                (isLastStep
                                        ? AppColors.profit
                                        : AppColors.primary)
                                    .withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: _isSaving
                    ? const Center(
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isLastStep ? 'Save Trade' : 'Continue',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: canProceed
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isLastStep
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            size: 18,
                            color: canProceed
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Direction Card Widget
class _DirectionCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _DirectionCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.1)
              : (isDark ? AppColors.surfaceDark : AppColors.surface),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : AppColors.border.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withOpacity(0.15)
                    : AppColors.border.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 28,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isSelected ? color : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

// Market Card Widget
class _MarketCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _MarketCard({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.1)
              : (isDark ? AppColors.surfaceDark : AppColors.surface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.border.withOpacity(0.2),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Price Field with Help Button
class _PriceFieldWithHelp extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final ValueChanged<String> onChanged;
  final VoidCallback onHelpTap;
  final String currencySymbol;

  const _PriceFieldWithHelp({
    required this.controller,
    required this.label,
    required this.icon,
    required this.onChanged,
    required this.onHelpTap,
    this.currencySymbol = '\$',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
        floatingLabelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 22),
        prefix: Text(
          '$currencySymbol ',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        suffixIcon: GestureDetector(
          onTap: onHelpTap,
          child: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.help_outline_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        filled: true,
        fillColor: isDark
            ? AppColors.surfaceDark.withOpacity(0.5)
            : AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      onChanged: onChanged,
    );
  }
}

// Mindset Option Widget (replaces emoji-based emotion chip)
class _MindsetOption extends StatelessWidget {
  final int value;
  final bool isSelected;
  final VoidCallback onTap;

  const _MindsetOption({
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = EmotionScale.getLabel(value);
    final icon = EmotionScale.getIcon(value);
    final color = EmotionScale.getColor(value);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.1)
              : (isDark ? AppColors.surfaceDark : AppColors.surface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : AppColors.border.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withOpacity(0.15)
                    : AppColors.border.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 24,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? color : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    _getDescription(value),
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle_rounded, color: color, size: 22),
          ],
        ),
      ),
    );
  }

  String _getDescription(int value) {
    if (value <= 2) return 'Feeling stressed or worried';
    if (value <= 4) return 'Some uncertainty present';
    if (value <= 6) return 'Neither confident nor worried';
    if (value <= 8) return 'Feeling good about the trade';
    return 'Very sure about this decision';
  }
}
