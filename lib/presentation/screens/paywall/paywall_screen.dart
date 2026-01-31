import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../core/constants/subscription_plans.dart';
import '../../../data/services/free_plan_limit_service.dart';
import '../../../data/services/in_app_purchase_service.dart';
import '../../providers/subscription_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/responsive_container.dart';

/// Context for why the paywall is being shown
/// Now imported from free_plan_limit_service.dart

class PaywallScreen extends ConsumerStatefulWidget {
  final PaywallContext context;
  final bool showCloseButton;

  const PaywallScreen({
    super.key,
    this.context = PaywallContext.general,
    this.showCloseButton = true,
  });

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  SubscriptionPlan? _selectedPlan = SubscriptionPlan.yearly;
  bool _isProcessing = false;
  String _currencyMode = 'INR'; // 'INR' or 'USD'
  bool _isRestoring = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _setupPurchaseListener();
  }
  
  @override
  void dispose() {
    // Remove the purchase callback when disposing
    InAppPurchaseService.setPurchaseCallback(null);
    super.dispose();
  }
  
  void _setupPurchaseListener() {
    InAppPurchaseService.setPurchaseCallback((status, productId, error) {
      if (!mounted) return;
      
      switch (status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          // Update subscription in provider
          final plan = _getPlanFromProductId(productId);
          if (plan != null) {
            ref.read(subscriptionPlanProvider.notifier).upgradeToPlan(plan);
          }
          
          setState(() => _isProcessing = false);
          setState(() => _isRestoring = false);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                status == PurchaseStatus.restored 
                  ? '✅ Purchase restored successfully!'
                  : '🎉 Welcome to Premium! All features unlocked.',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          
          // Close paywall after successful purchase
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) Navigator.pop(context, true);
          });
          break;
          
        case PurchaseStatus.pending:
          // Show pending message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('⏳ Processing your purchase...'),
              backgroundColor: Colors.blue.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
          break;
          
        case PurchaseStatus.error:
          setState(() => _isProcessing = false);
          setState(() => _isRestoring = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ ${error ?? 'Purchase failed. Please try again.'}'),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
          break;
          
        case PurchaseStatus.canceled:
          setState(() => _isProcessing = false);
          setState(() => _isRestoring = false);
          break;
      }
    });
  }
  
  SubscriptionPlan? _getPlanFromProductId(String? productId) {
    if (productId == null) return null;
    if (productId == InAppPurchaseService.monthlySubscriptionId) return SubscriptionPlan.monthly;
    if (productId == InAppPurchaseService.yearlySubscriptionId) return SubscriptionPlan.yearly;
    if (productId == InAppPurchaseService.lifetimeSubscriptionId) return SubscriptionPlan.lifetime;
    return null;
  }

  Future<void> _loadProducts() async {
    // Load products in background
    // Products will be used when user clicks upgrade button
    await InAppPurchaseService.loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 380;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0A0A) : Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                // Header with optional close button
                if (widget.showCloseButton)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.close,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),

                // Scrollable content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 16 : 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        // Context-specific title
                        Text(
                          widget.context.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isDark ? Colors.white70 : Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Main headline
                        Text(
                          PremiumBenefits.headline,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: isDark ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen ? 26 : 32,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Subheadline
                        Text(
                          PremiumBenefits.subheadline,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: isDark ? Colors.white60 : Colors.black54,
                            fontSize: isSmallScreen ? 14 : 16,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Benefits list
                        ...PremiumBenefits.benefits.map(
                          (benefit) => _buildBenefitItem(benefit, isDark),
                        ),
                        const SizedBox(height: 40),

                        // Currency toggle
                        _buildCurrencyToggle(isDark),
                        const SizedBox(height: 24),

                        // Pricing options
                        ...SubscriptionPricing.all.map(
                          (pricing) => _buildPricingCard(pricing, isDark, isSmallScreen),
                        ),
                        const SizedBox(height: 32),

                        // Primary CTA button
                        _buildUpgradeButton(isDark),
                        const SizedBox(height: 16),

                        // Reassurance text
                        Center(
                          child: Text(
                            PremiumBenefits.reassurance,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark ? Colors.white60 : Colors.black54,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Secondary CTA - Continue with free
                        _buildFreePlanButton(isDark),
                        const SizedBox(height: 16),
                        
                        // Restore purchases
                        _buildRestorePurchasesButton(isDark),
                        const SizedBox(height: 32),
                      ],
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

  Widget _buildBenefitItem(String benefit, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.green.shade700.withOpacity(0.2)
                  : Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.check,
              size: 16,
              color: isDark ? Colors.green.shade400 : Colors.green.shade700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              benefit,
              style: TextStyle(
                fontSize: 16,
                color: isDark ? Colors.white : Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyToggle(bool isDark) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCurrencyButton('INR', '₹', isDark),
            _buildCurrencyButton('USD', '\$', isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrencyButton(String currency, String symbol, bool isDark) {
    final isSelected = _currencyMode == currency;
    return GestureDetector(
      onTap: () => setState(() => _currencyMode = currency),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? Colors.white : Colors.black87)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '$symbol $currency',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? (isDark ? Colors.black : Colors.white)
                : (isDark ? Colors.white60 : Colors.black54),
          ),
        ),
      ),
    );
  }

  Widget _buildPricingCard(SubscriptionPricing pricing, bool isDark, bool isSmallScreen) {
    final isSelected = _selectedPlan == pricing.plan;
    final priceText = _currencyMode == 'INR'
        ? '${pricing.inrDisplay}${pricing.periodDisplay}'
        : '${pricing.usdDisplay}${pricing.periodDisplay}';
    
    // Shorter display names for small screens
    String displayName;
    if (isSmallScreen) {
      switch (pricing.plan) {
        case SubscriptionPlan.monthly:
          displayName = 'Monthly';
          break;
        case SubscriptionPlan.yearly:
          displayName = 'Yearly';
          break;
        case SubscriptionPlan.lifetime:
          displayName = 'Lifetime';
          break;
        default:
          displayName = pricing.plan.displayName;
      }
    } else {
      displayName = pricing.plan.displayName;
    }

    return GestureDetector(
      onTap: () => setState(() => _selectedPlan = pricing.plan),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(isSmallScreen ? 14 : 20),
        decoration: BoxDecoration(
          color: isDark
              ? (isSelected ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.03))
              : (isSelected ? Colors.blue.shade50 : Colors.grey.shade50),
          border: Border.all(
            color: isSelected
                ? (isDark ? Colors.white : Colors.blue.shade700)
                : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Radio indicator
            Container(
              width: isSmallScreen ? 20 : 24,
              height: isSmallScreen ? 20 : 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? (isDark ? Colors.white : Colors.blue.shade700)
                      : (isDark ? Colors.white30 : Colors.grey.shade400),
                  width: 2,
                ),
                color: isSelected
                    ? (isDark ? Colors.white : Colors.blue.shade700)
                    : Colors.transparent,
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: isSmallScreen ? 8 : 10,
                        height: isSmallScreen ? 8 : 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? Colors.black : Colors.white,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: isSmallScreen ? 10 : 16),

            // Plan details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          displayName,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 15 : 18,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      if (pricing.recommended) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isSmallScreen ? 5 : 8,
                            vertical: isSmallScreen ? 2 : 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.green.shade700
                                : Colors.green.shade600,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isSmallScreen ? 'Best' : 'Best Value',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 9 : 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (pricing.savings != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      pricing.savings!,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 11 : 13,
                        color: isDark ? Colors.green.shade400 : Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Price
            Text(
              priceText,
              style: TextStyle(
                fontSize: isSmallScreen ? 15 : 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpgradeButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isProcessing ? null : _handleUpgrade,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark ? Colors.white : Colors.black87,
          foregroundColor: isDark ? Colors.black : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: _isProcessing
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(
                    isDark ? Colors.black : Colors.white,
                  ),
                ),
              )
            : Text(
                PremiumBenefits.primaryCTA,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  Widget _buildFreePlanButton(bool isDark) {
    return Center(
      child: TextButton(
        onPressed: () => Navigator.pop(context),
        style: TextButton.styleFrom(
          foregroundColor: isDark ? Colors.white70 : Colors.black54,
        ),
        child: Text(
          PremiumBenefits.secondaryCTA,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
  
  Widget _buildRestorePurchasesButton(bool isDark) {
    return Center(
      child: TextButton(
        onPressed: _isRestoring ? null : _handleRestorePurchases,
        style: TextButton.styleFrom(
          foregroundColor: isDark ? Colors.white60 : Colors.black45,
        ),
        child: _isRestoring
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(
                        isDark ? Colors.white60 : Colors.black45,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('Restoring...'),
                ],
              )
            : const Text(
                'Restore Purchases',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }
  
  Future<void> _handleRestorePurchases() async {
    setState(() => _isRestoring = true);
    
    try {
      await InAppPurchaseService.restorePurchases();
      // The purchase listener will handle the result
      
      // If no purchases restored after a delay, show message
      await Future.delayed(const Duration(seconds: 3));
      if (mounted && _isRestoring) {
        setState(() => _isRestoring = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No previous purchases found'),
            backgroundColor: Colors.grey.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isRestoring = false);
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

  Future<void> _handleUpgrade() async {
    if (_selectedPlan == null) return;

    setState(() => _isProcessing = true);

    try {
      // Get the corresponding product
      ProductDetails? product;
      switch (_selectedPlan) {
        case SubscriptionPlan.monthly:
          product = InAppPurchaseService.getProduct(InAppPurchaseService.monthlySubscriptionId);
          break;
        case SubscriptionPlan.yearly:
          product = InAppPurchaseService.getProduct(InAppPurchaseService.yearlySubscriptionId);
          break;
        case SubscriptionPlan.lifetime:
          product = InAppPurchaseService.getProduct(InAppPurchaseService.lifetimeSubscriptionId);
          break;
        default:
          break;
      }

      if (product != null) {
        // Initiate purchase through store
        final success = await InAppPurchaseService.purchaseSubscription(product);
        
        if (!success && mounted) {
          setState(() => _isProcessing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Unable to start purchase. Please try again.'),
              backgroundColor: Colors.red.shade600,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        // Purchase initiated - the callback will handle success/failure
      } else {
        // Products not loaded from store - use mock purchase for testing
        debugPrint('⚠️ Products not loaded from store. Using test mode.');
        await Future.delayed(const Duration(milliseconds: 800));
        
        await ref
            .read(subscriptionPlanProvider.notifier)
            .upgradeToPlan(_selectedPlan!);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                '🎉 Welcome to Premium! All features unlocked.',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.green.shade600,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );

          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: ${e.toString()}'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    }
  }
}
