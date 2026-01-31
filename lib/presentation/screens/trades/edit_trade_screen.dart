import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/constants/trade_enums.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/data/services/currency_api_service.dart';

/// Edit existing trade screen
class EditTradeScreen extends ConsumerStatefulWidget {
  final Trade trade;

  const EditTradeScreen({super.key, required this.trade});

  @override
  ConsumerState<EditTradeScreen> createState() => _EditTradeScreenState();
}

class _EditTradeScreenState extends ConsumerState<EditTradeScreen> {
  late TextEditingController _symbolController;
  late TextEditingController _quantityController;
  late TextEditingController _entryPriceController;
  late TextEditingController _exitPriceController;
  late TextEditingController _stopLossController;
  late TextEditingController _targetController;
  late TextEditingController _notesController;
  late TextEditingController _strategyController;

  late TradeDirection _direction;
  late Market _market;
  late String _tradeCurrency;
  int? _emotion;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with trade data
    _symbolController = TextEditingController(text: widget.trade.instrument);
    _quantityController = TextEditingController(
      text: widget.trade.quantity.toString(),
    );
    _entryPriceController = TextEditingController(
      text: widget.trade.entryPrice.toString(),
    );
    _exitPriceController = TextEditingController(
      text: widget.trade.exitPrice?.toString() ?? '',
    );
    _stopLossController = TextEditingController(
      text: widget.trade.stopLoss?.toString() ?? '',
    );
    _targetController = TextEditingController(
      text: widget.trade.target?.toString() ?? '',
    );
    _notesController = TextEditingController(text: widget.trade.notes ?? '');
    _strategyController = TextEditingController(
      text: widget.trade.strategy ?? '',
    );

    _direction = widget.trade.direction;
    _market = widget.trade.market;
    _tradeCurrency = widget.trade.currency;
    _emotion = widget.trade.emotionBefore;
  }

  @override
  void dispose() {
    _symbolController.dispose();
    _quantityController.dispose();
    _entryPriceController.dispose();
    _exitPriceController.dispose();
    _stopLossController.dispose();
    _targetController.dispose();
    _notesController.dispose();
    _strategyController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() => _isSaving = true);

    try {
      final quantity = double.parse(_quantityController.text);
      final entryPrice = double.parse(_entryPriceController.text);
      final exitPrice = _exitPriceController.text.isEmpty
          ? null
          : double.tryParse(_exitPriceController.text);
      final stopLoss = _stopLossController.text.isEmpty
          ? null
          : double.tryParse(_stopLossController.text);
      final target = _targetController.text.isEmpty
          ? null
          : double.tryParse(_targetController.text);

      // Calculate P&L if trade is closed
      double? pnl;
      if (exitPrice != null) {
        if (_direction == TradeDirection.long) {
          pnl = (exitPrice - entryPrice) * quantity;
        } else {
          pnl = (entryPrice - exitPrice) * quantity;
        }
      }

      final updatedTrade = widget.trade.copyWith(
        instrument: _symbolController.text,
        market: _market,
        direction: _direction,
        entryPrice: entryPrice,
        exitPrice: exitPrice,
        stopLoss: stopLoss,
        target: target,
        quantity: quantity,
        pnl: pnl,
        currency: _tradeCurrency,
        strategy: _strategyController.text.isEmpty
            ? null
            : _strategyController.text,
        emotionBefore: _emotion,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        isOpen: exitPrice == null,
        updatedAt: DateTime.now(),
      );

      final success = await ref
          .read(tradeFormProvider.notifier)
          .updateTrade(updatedTrade);

      if (mounted && success) {
        HapticFeedback.mediumImpact();
        Navigator.pop(context, true); // Return true to indicate success

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('Trade updated successfully'),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update trade'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surface,
        title: const Text('Edit Trade'),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _saveChanges,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: const Text('SAVE'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: screenWidth > 600 ? 500 : double.infinity,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Instrument
                _buildSectionTitle('Instrument', isDark),
                const SizedBox(height: 8),
                TextField(
                  controller: _symbolController,
                  decoration: InputDecoration(
                    hintText: 'e.g., AAPL, EURUSD',
                    filled: true,
                    fillColor: isDark
                        ? AppColors.surfaceDark
                        : Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  textCapitalization: TextCapitalization.characters,
                ),

                const SizedBox(height: 24),

                // Direction
                _buildSectionTitle('Direction', isDark),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildDirectionButton(
                        TradeDirection.long,
                        'LONG',
                        Colors.green,
                        isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDirectionButton(
                        TradeDirection.short,
                        'SHORT',
                        Colors.red,
                        isDark,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Market
                _buildSectionTitle('Market', isDark),
                const SizedBox(height: 8),
                DropdownButtonFormField<Market>(
                  value: _market,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: isDark
                        ? AppColors.surfaceDark
                        : Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: Market.values.map((market) {
                    return DropdownMenuItem(
                      value: market,
                      child: Text(market.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _market = value);
                    }
                  },
                ),

                const SizedBox(height: 24),

                // Currency Selector
                _buildSectionTitle('Trade Currency', isDark),
                const SizedBox(height: 8),
                _buildCurrencySelector(isDark),

                const SizedBox(height: 24),

                // Entry Price and Quantity
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Entry Price', isDark),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _entryPriceController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.surfaceDark
                                  : Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Quantity', isDark),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _quantityController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.surfaceDark
                                  : Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Exit Price (optional)
                _buildSectionTitle('Exit Price (Optional)', isDark),
                const SizedBox(height: 8),
                TextField(
                  controller: _exitPriceController,
                  decoration: InputDecoration(
                    hintText: 'Leave empty if trade is still open',
                    filled: true,
                    fillColor: isDark
                        ? AppColors.surfaceDark
                        : Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),

                const SizedBox(height: 24),

                // Stop Loss and Target
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Stop Loss', isDark),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _stopLossController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.surfaceDark
                                  : Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Target', isDark),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _targetController,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: isDark
                                  ? AppColors.surfaceDark
                                  : Colors.grey[100],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Emotion
                _buildSectionTitle('Mindset Before Trade', isDark),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildEmotionChip(
                      10,
                      'CONFIDENT',
                      Colors.green[700]!,
                      isDark,
                    ),
                    _buildEmotionChip(7, 'POSITIVE', Colors.blue[700]!, isDark),
                    _buildEmotionChip(5, 'NEUTRAL', Colors.grey[700]!, isDark),
                    _buildEmotionChip(
                      3,
                      'ANXIOUS',
                      Colors.orange[700]!,
                      isDark,
                    ),
                    _buildEmotionChip(1, 'FEARFUL', Colors.red[700]!, isDark),
                  ],
                ),

                const SizedBox(height: 24),

                // Strategy
                _buildSectionTitle('Strategy', isDark),
                const SizedBox(height: 8),
                TextField(
                  controller: _strategyController,
                  decoration: InputDecoration(
                    hintText: 'e.g., Breakout, Pullback, Mean Reversion...',
                    filled: true,
                    fillColor: isDark
                        ? AppColors.surfaceDark
                        : Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Notes
                _buildSectionTitle('Notes', isDark),
                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    hintText:
                        'Add your thoughts, observations, or lessons learned...',
                    filled: true,
                    fillColor: isDark
                        ? AppColors.surfaceDark
                        : Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  maxLines: 6,
                  minLines: 4,
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.grey[300] : Colors.grey[700],
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildDirectionButton(
    TradeDirection direction,
    String label,
    Color color,
    bool isDark,
  ) {
    final isSelected = _direction == direction;
    return GestureDetector(
      onTap: () => setState(() => _direction = direction),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.15)
              : (isDark ? AppColors.surfaceDark : Colors.grey[100]),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? color
                  : (isDark ? Colors.grey[400] : Colors.grey[600]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmotionChip(int value, String label, Color color, bool isDark) {
    final isSelected = _emotion == value;
    return GestureDetector(
      onTap: () => setState(() => _emotion = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.15)
              : (isDark ? AppColors.surfaceDark : Colors.grey[100]),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? color
                : (isDark ? Colors.grey[400] : Colors.grey[600]),
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencySelector(bool isDark) {
    const supportedCurrencies = ['USD', 'EUR', 'INR'];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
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
                  color: isSelected ? AppColors.accent : Colors.transparent,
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
    );
  }
}
