import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:wolf/core/constants/trade_enums.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/core/utils/formatters.dart' as formatters;
import 'package:wolf/domain/entities/trade.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/screens/trades/edit_trade_screen.dart';

/// Trade detail screen - calm, reflective view of a single trade
class TradeDetailScreen extends ConsumerWidget {
  final Trade trade;

  const TradeDetailScreen({super.key, required this.trade});

  void _editTrade(BuildContext context, WidgetRef ref) async {
    // Navigate to edit screen
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTradeScreen(trade: trade),
      ),
    );

    // If edit was successful, the detail screen will automatically refresh via provider
    if (result == true && context.mounted) {
      // Optional: Show a subtle indicator that the screen refreshed
    }
  }

  void _closeTrade(BuildContext context, WidgetRef ref) async {
    final exitPriceController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Close Trade'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Enter exit price for ${trade.instrument}:'),
              const SizedBox(height: 16),
              TextField(
                controller: exitPriceController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Exit Price',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (exitPriceController.text.isNotEmpty) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Close Trade'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      try {
        final exitPrice = double.parse(exitPriceController.text);
        
        // Calculate P&L
        double pnl;
        if (trade.direction == TradeDirection.long) {
          pnl = (exitPrice - trade.entryPrice) * trade.quantity;
        } else {
          pnl = (trade.entryPrice - exitPrice) * trade.quantity;
        }

        final updatedTrade = trade.copyWith(
          exitPrice: exitPrice,
          pnl: pnl,
          isOpen: false,
          updatedAt: DateTime.now(),
        );

        final success = await ref.read(tradeFormProvider.notifier).updateTrade(updatedTrade);

        if (context.mounted && success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Text('Trade closed with P&L: ${formatters.NumberFormatters.formatCurrency(pnl, preferredCurrency: ref.read(preferredCurrencyProvider))}'),
                ],
              ),
              backgroundColor: pnl > 0 ? Colors.green : Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error closing trade: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  void _deleteTrade(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Trade'),
          content: Text('Are you sure you want to delete this trade for ${trade.instrument}? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(tradeFormProvider.notifier).deleteTrade(trade.id.toString());
        if (context.mounted) {
          Navigator.of(context).pop(); // Go back to previous screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Trade deleted successfully'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting trade: $e'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pnl = trade.pnl ?? 0;
    final isWin = pnl > 0;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surface,
        title: Text(trade.instrument),
        actions: [
          // Show "Close Trade" button if trade is open
          if (trade.isOpen)
            TextButton.icon(
              onPressed: () => _closeTrade(context, ref),
              icon: const Icon(Icons.close, size: 18),
              label: const Text('CLOSE'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.orange[700],
              ),
            ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editTrade(context, ref),
            tooltip: 'Edit Trade',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _deleteTrade(context, ref),
            tooltip: 'Delete Trade',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header card with key metrics
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        trade.instrument,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: trade.direction.name == 'long'
                              ? Colors.blue.withOpacity(0.1)
                              : Colors.purple.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          trade.direction.name == 'long' ? 'LONG' : 'SHORT',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: trade.direction.name == 'long' ? Colors.blue : Colors.purple,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricTile(
                          'Entry',
                          formatters.NumberFormatters.formatPrice(trade.entryPrice),
                          isDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildMetricTile(
                          'Exit',
                          trade.exitPrice != null ? formatters.NumberFormatters.formatPrice(trade.exitPrice!) : 'Open',
                          isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isWin
                          ? Colors.green.withOpacity(0.1)
                          : pnl < 0
                              ? Colors.orange.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'P&L: ',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          formatters.NumberFormatters.formatCurrency(
                            pnl,
                            preferredCurrency: ref.watch(preferredCurrencyProvider),
                            originalCurrency: trade.currency,
                          ),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isWin ? Colors.green : pnl < 0 ? Colors.orange[700] : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Date and time
            _buildSection(
              'Trade Details',
              [
                _buildDetailRow('Date', DateFormat('EEEE, MMM d, yyyy').format(trade.tradeDate), isDark),
                _buildDetailRow('Time', DateFormat('h:mm a').format(trade.tradeDate), isDark),
                _buildDetailRow('Market', trade.market.name.toUpperCase(), isDark),
                if (trade.strategy != null && trade.strategy!.isNotEmpty)
                  _buildDetailRow('Strategy', trade.strategy!, isDark),
                _buildDetailRow('Quantity', trade.quantity.toStringAsFixed(2), isDark),
              ],
              isDark,
            ),

            // Risk management
            if (trade.stopLoss != null || trade.target != null) ...[
              const SizedBox(height: 20),
              _buildSection(
                'Risk Management',
                [
                  if (trade.stopLoss != null)
                    _buildDetailRow('Stop Loss', formatters.NumberFormatters.formatPrice(trade.stopLoss!), isDark),
                  if (trade.target != null)
                    _buildDetailRow('Target', formatters.NumberFormatters.formatPrice(trade.target!), isDark),
                  if (trade.rMultiple != null)
                    _buildDetailRow('R-Multiple', '${trade.rMultiple!.toStringAsFixed(2)}R', isDark),
                ],
                isDark,
              ),
            ],

            // Emotions & Psychology
            if (trade.emotionBefore != null || trade.emotionAfter != null || trade.confidence != null) ...[
              const SizedBox(height: 20),
              _buildSection(
                'Psychology',
                [
                  if (trade.emotionBefore != null)
                    _buildDetailRow('Emotion Before', _getEmotionLabel(trade.emotionBefore!), isDark),
                  if (trade.emotionAfter != null)
                    _buildDetailRow('Emotion After', _getEmotionLabel(trade.emotionAfter!), isDark),
                  if (trade.confidence != null)
                    _buildDetailRow('Confidence', '${trade.confidence!}/10', isDark),
                ],
                isDark,
              ),
            ],

            // Notes
            if (trade.notes != null && trade.notes!.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildSection(
                'Notes',
                [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[850] : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      trade.notes!,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: isDark ? Colors.grey[300] : Colors.grey[800],
                      ),
                    ),
                  ),
                ],
                isDark,
              ),
            ],

            // Mistakes (if any)
            if (trade.mistakes != null && trade.mistakes!.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildSection(
                'Lessons Learned',
                [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.orange.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: Colors.orange[700],
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            trade.mistakes!,
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color: isDark ? Colors.orange[300] : Colors.orange[900],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                isDark,
              ),
            ],

            // Chart Screenshots
            if (trade.screenshots.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Chart Screenshots',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              ...trade.screenshots.map((path) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.file(
                    File(path),
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[850] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image,
                              size: 48,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Image not found',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              )),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            ),
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey[850] : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  String _getEmotionLabel(int emotion) {
    if (emotion >= 8) return '😊 Confident';
    if (emotion >= 6) return '🙂 Good';
    if (emotion >= 4) return '😐 Neutral';
    if (emotion >= 2) return '😟 Anxious';
    return '😰 Fearful';
  }
}
