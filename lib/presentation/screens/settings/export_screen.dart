import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/presentation/providers/trades_provider.dart';
import 'package:wolf/presentation/providers/subscription_provider.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/data/services/export_service.dart';
import 'package:wolf/data/services/free_plan_limit_service.dart';
import 'package:wolf/presentation/screens/paywall/paywall_screen.dart';

/// Screen for exporting trade data
class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool _isExporting = false;
  String? _lastExportPath;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPremium = ref.watch(isPremiumProvider);
    final tradesAsync = ref.watch(tradesProvider);
    final currency = ref.watch(preferredCurrencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Export Data'),
        elevation: 0,
      ),
      body: tradesAsync.when(
        data: (trades) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium status banner
                if (!isPremium)
                  _buildPremiumBanner(context, isDark),
                
                const SizedBox(height: 24),
                
                // Export as CSV
                _buildExportCard(
                  context: context,
                  title: 'Export as CSV',
                  subtitle: 'Spreadsheet format with all trade details',
                  icon: Icons.table_chart_outlined,
                  iconColor: Colors.green,
                  isDark: isDark,
                  isPremium: isPremium,
                  onTap: () => _exportCSV(trades, currency, isPremium),
                ),
                
                const SizedBox(height: 16),
                
                // Export as PDF
                _buildExportCard(
                  context: context,
                  title: 'Export as PDF',
                  subtitle: 'Printable summary report',
                  icon: Icons.picture_as_pdf_outlined,
                  iconColor: Colors.red,
                  isDark: isDark,
                  isPremium: isPremium,
                  onTap: () => _exportPDF(trades, currency, isPremium),
                ),
                
                const SizedBox(height: 32),
                
                // Export info
                _buildInfoSection(trades.length, isDark),
                
                if (_lastExportPath != null) ...[
                  const SizedBox(height: 24),
                  _buildLastExport(isDark),
                ],
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildPremiumBanner(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade700, Colors.amber.shade600],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.workspace_premium, color: Colors.white, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Premium Feature',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Export requires Premium subscription',
                  style: TextStyle(fontSize: 13, color: Colors.white),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PaywallScreen(
                    context: PaywallContext.dataExport,
                    showCloseButton: true,
                  ),
                ),
              );
            },
            style: TextButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.amber.shade800,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }

  Widget _buildExportCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool isDark,
    required bool isPremium,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isDark ? AppColors.surfaceDark : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: _isExporting ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            border: Border.all(
              color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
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
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(int tradeCount, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.blue[900] : Colors.blue[50])?.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isDark ? Colors.blue[800] : Colors.blue[200])!,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: Colors.blue[700],
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Export includes $tradeCount trades',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Files are saved to your device and can be shared',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastExport(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (isDark ? Colors.green[900] : Colors.green[50])?.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isDark ? Colors.green[800] : Colors.green[200])!,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.green[700], size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Last export successful',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'File saved to: ${_lastExportPath}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportCSV(List trades, String currency, bool isPremium) async {
    if (!isPremium) {
      _showPaywall();
      return;
    }

    setState(() => _isExporting = true);

    try {
      final file = await ExportService.exportToCSV(
        trades.cast(),
        currency: currency,
      );

      setState(() {
        _lastExportPath = file.path;
        _isExporting = false;
      });

      if (mounted) {
        _showSuccess('CSV exported successfully');
        _offerShare(file);
      }
    } catch (e) {
      setState(() => _isExporting = false);
      if (mounted) {
        _showError('Export failed: ${e.toString()}');
      }
    }
  }

  Future<void> _exportPDF(List trades, String currency, bool isPremium) async {
    if (!isPremium) {
      _showPaywall();
      return;
    }

    setState(() => _isExporting = true);

    try {
      final file = await ExportService.exportToPDF(
        trades.cast(),
        currency: currency,
        userName: 'Trader',
      );

      setState(() {
        _lastExportPath = file.path;
        _isExporting = false;
      });

      if (mounted) {
        _showSuccess('PDF exported successfully');
        _offerShare(file);
      }
    } catch (e) {
      setState(() => _isExporting = false);
      if (mounted) {
        _showError('Export failed: ${e.toString()}');
      }
    }
  }

  void _showPaywall() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PaywallScreen(
          context: PaywallContext.dataExport,
          showCloseButton: true,
        ),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _offerShare(File file) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Complete'),
        content: const Text('Would you like to share the exported file?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not Now'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Share'),
          ),
        ],
      ),
    );

    if (result == true) {
      await Share.shareXFiles([XFile(file.path)]);
    }
  }
}
