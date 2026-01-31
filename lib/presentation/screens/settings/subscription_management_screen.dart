import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/subscription_plans.dart';
import '../../../data/services/subscription_service.dart';
import '../../../data/services/free_plan_limit_service.dart';
import '../../../data/services/in_app_purchase_service.dart';
import '../../providers/subscription_provider.dart';
import '../../providers/theme_provider.dart';
import '../paywall/paywall_screen.dart';

class SubscriptionManagementScreen extends ConsumerWidget {
  const SubscriptionManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final theme = Theme.of(context);
    final currentPlan = ref.watch(subscriptionPlanProvider);
    final subscriptionService = ref.watch(subscriptionServiceProvider);
    final statusText = ref.watch(subscriptionStatusProvider);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Subscription'),
        backgroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current plan card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey.shade200,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        currentPlan.isPremium
                            ? Icons.workspace_premium
                            : Icons.person_outline,
                        color: currentPlan.isPremium
                            ? (isDark ? Colors.amber.shade400 : Colors.amber.shade700)
                            : (isDark ? Colors.white70 : Colors.black54),
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Current Plan',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: isDark ? Colors.white60 : Colors.black54,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              statusText,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: isDark ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (currentPlan == SubscriptionPlan.free) ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 20),
                    Text(
                      'Free Plan Includes:',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: isDark ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...FreePlanLimits.allowedFeatures.map(
                      (feature) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: isDark
                                  ? Colors.green.shade400
                                  : Colors.green.shade700,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                feature,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white70 : Colors.black87,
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
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PaywallScreen(
                                context: PaywallContext.general,
                                showCloseButton: true,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? Colors.white : Colors.black87,
                          foregroundColor: isDark ? Colors.black : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Upgrade to Premium',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 20),
                    Text(
                      'Premium Benefits Active:',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: isDark ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...PremiumBenefits.benefits.take(5).map(
                      (benefit) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 18,
                              color: isDark
                                  ? Colors.green.shade400
                                  : Colors.green.shade700,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                benefit,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark ? Colors.white70 : Colors.black87,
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
            ),
            const SizedBox(height: 24),

            // Subscription expiry info (if applicable)
            if (currentPlan.isPremium && currentPlan != SubscriptionPlan.lifetime) ...[
              _buildInfoCard(
                context,
                isDark,
                icon: Icons.calendar_today,
                title: 'Renewal Date',
                subtitle: _getExpiryText(subscriptionService),
                iconColor: isDark ? Colors.blue.shade400 : Colors.blue.shade700,
              ),
              const SizedBox(height: 16),
            ],

            // Manage subscription actions
            if (currentPlan.isPremium) ...[
              Text(
                'Manage Subscription',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildActionButton(
                context,
                isDark,
                icon: Icons.receipt_long,
                label: 'View Billing History',
                onTap: () {
                  // TODO: Implement billing history
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Billing history coming soon'),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              if (currentPlan != SubscriptionPlan.lifetime)
                _buildActionButton(
                  context,
                  isDark,
                  icon: Icons.cancel_outlined,
                  label: 'Cancel Subscription',
                  onTap: () => _showCancelDialog(context, ref, isDark),
                  isDestructive: true,
                ),
              const SizedBox(height: 24),
            ],

            // Help & Support
            Text(
              'Help & Support',
              style: theme.textTheme.titleMedium?.copyWith(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildActionButton(
              context,
              isDark,
              icon: Icons.help_outline,
              label: 'FAQs & Pricing Info',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaywallScreen(
                      context: PaywallContext.general,
                      showCloseButton: true,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              context,
              isDark,
              icon: Icons.contact_support_outlined,
              label: 'Contact Support',
              onTap: () {
                // TODO: Implement contact support
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Email: support@tradingtracker.app'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildActionButton(
              context,
              isDark,
              icon: Icons.restore,
              label: 'Restore Purchases',
              onTap: () => _handleRestorePurchases(context, ref),
            ),
          ],
        ),
      ),
    );
  }
  
  void _handleRestorePurchases(BuildContext context, WidgetRef ref) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    
    try {
      await InAppPurchaseService.restorePurchases();
      
      // Wait a bit for the restore to complete
      await Future.delayed(const Duration(seconds: 2));
      
      if (context.mounted) {
        Navigator.pop(context); // Dismiss loading
        
        // Check if any purchases were restored
        if (InAppPurchaseService.hasPremiumSubscription()) {
          // Determine which plan was restored
          SubscriptionPlan restoredPlan = SubscriptionPlan.monthly;
          if (InAppPurchaseService.activePurchases.contains(InAppPurchaseService.lifetimeSubscriptionId)) {
            restoredPlan = SubscriptionPlan.lifetime;
          } else if (InAppPurchaseService.activePurchases.contains(InAppPurchaseService.yearlySubscriptionId)) {
            restoredPlan = SubscriptionPlan.yearly;
          }
          
          await ref.read(subscriptionPlanProvider.notifier).upgradeToPlan(restoredPlan);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('✅ Purchases restored successfully!'),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('No previous purchases found'),
              backgroundColor: Colors.grey.shade700,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to restore: ${e.toString()}'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Widget _buildInfoCard(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive
                  ? (isDark ? Colors.red.shade400 : Colors.red.shade700)
                  : (isDark ? Colors.white70 : Colors.black54),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDestructive
                      ? (isDark ? Colors.red.shade400 : Colors.red.shade700)
                      : (isDark ? Colors.white : Colors.black87),
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDark ? Colors.white30 : Colors.black26,
            ),
          ],
        ),
      ),
    );
  }

  String _getExpiryText(SubscriptionService service) {
    final expiry = service.getSubscriptionExpiry();
    if (expiry == null) return 'N/A';

    final daysRemaining = service.getDaysRemaining();
    if (daysRemaining == null) return 'N/A';

    final expiryStr = '${expiry.day}/${expiry.month}/${expiry.year}';

    if (daysRemaining == 0) {
      return 'Expired';
    } else if (daysRemaining <= 7) {
      return '$expiryStr ($daysRemaining days left)';
    } else {
      return expiryStr;
    }
  }

  void _showCancelDialog(BuildContext context, WidgetRef ref, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(
          'Cancel Subscription?',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        content: Text(
          'You will lose access to all premium features when your current billing period ends.',
          style: TextStyle(
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Keep Premium',
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(subscriptionPlanProvider.notifier).cancelSubscription();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Subscription cancelled'),
                    backgroundColor: Colors.orange.shade600,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
            child: Text(
              'Cancel Subscription',
              style: TextStyle(
                color: isDark ? Colors.red.shade400 : Colors.red.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
