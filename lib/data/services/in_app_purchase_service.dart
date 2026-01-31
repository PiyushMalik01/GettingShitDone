import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Callback type for purchase status updates
typedef PurchaseCallback = void Function(PurchaseStatus status, String? productId, String? error);

/// Service for handling in-app purchases
/// 
/// Usage:
/// 1. Call init() when app starts
/// 2. Call loadProducts() to fetch available subscriptions
/// 3. Call purchaseSubscription() to initiate purchase
/// 4. Listen to purchaseStream for updates
/// 5. Call restorePurchases() to restore previous purchases
class InAppPurchaseService {
  static final InAppPurchase _iap = InAppPurchase.instance;
  
  // Product IDs (these should match your Play Store/App Store configuration)
  // Configure these in Google Play Console and App Store Connect
  static const String monthlySubscriptionId = 'premium_monthly';
  static const String yearlySubscriptionId = 'premium_yearly';
  static const String lifetimeSubscriptionId = 'premium_lifetime';

  static final Set<String> _productIds = {
    monthlySubscriptionId,
    yearlySubscriptionId,
    lifetimeSubscriptionId,
  };

  // Stream of purchase updates
  static StreamSubscription<List<PurchaseDetails>>? _subscription;
  
  // Available products
  static List<ProductDetails> availableProducts = [];
  
  // Active purchases
  static Set<String> activePurchases = {};
  
  // Purchase callback for UI updates
  static PurchaseCallback? _purchaseCallback;
  
  // SharedPreferences for persisting purchase state
  static SharedPreferences? _prefs;
  
  static const String _activePurchasesKey = 'active_purchases';

  /// Set callback for purchase updates
  static void setPurchaseCallback(PurchaseCallback? callback) {
    _purchaseCallback = callback;
  }

  /// Initialize the in-app purchase service
  static Future<void> init() async {
    // Load SharedPreferences
    _prefs = await SharedPreferences.getInstance();
    
    // Load persisted active purchases
    final savedPurchases = _prefs?.getStringList(_activePurchasesKey);
    if (savedPurchases != null) {
      activePurchases = savedPurchases.toSet();
    }
    
    if (Platform.isAndroid) {
      // Android 12+ handles pending purchases automatically
      // No additional configuration needed
    }
    
    // Check if in-app purchase is available
    final available = await _iap.isAvailable();
    if (!available) {
      debugPrint('InAppPurchase not available on this device');
      return;
    }

    // Listen to purchase updates
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdate,
      onDone: () => _subscription?.cancel(),
      onError: (error) {
        debugPrint('Purchase stream error: $error');
        _purchaseCallback?.call(PurchaseStatus.error, null, error.toString());
      },
    );
  }

  /// Load available products from store
  static Future<List<ProductDetails>> loadProducts() async {
    try {
      final ProductDetailsResponse response = await _iap.queryProductDetails(_productIds);
      
      if (response.error != null) {
        debugPrint('Error loading products: ${response.error}');
        return [];
      }

      if (response.notFoundIDs.isNotEmpty) {
        debugPrint('Products not found: ${response.notFoundIDs}');
      }

      availableProducts = response.productDetails;
      return availableProducts;
    } catch (e) {
      debugPrint('Error loading products: $e');
      return [];
    }
  }

  /// Purchase a subscription
  static Future<bool> purchaseSubscription(ProductDetails product) async {
    try {
      final PurchaseParam purchaseParam = PurchaseParam(productDetails: product);
      
      // For subscriptions, use buyNonConsumable (subscriptions are non-consumable)
      final success = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
      
      return success;
    } catch (e) {
      debugPrint('Error purchasing subscription: $e');
      return false;
    }
  }

  /// Restore previous purchases
  static Future<void> restorePurchases() async {
    try {
      await _iap.restorePurchases();
    } catch (e) {
      debugPrint('Error restoring purchases: $e');
    }
  }

  /// Handle purchase updates
  static Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchaseDetailsList) async {
    for (final PurchaseDetails purchaseDetails in purchaseDetailsList) {
      switch (purchaseDetails.status) {
        case PurchaseStatus.pending:
          _showPendingUI();
          _purchaseCallback?.call(PurchaseStatus.pending, purchaseDetails.productID, null);
          break;
          
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          // Verify purchase (in production, verify with your backend)
          final valid = await _verifyPurchase(purchaseDetails);
          if (valid) {
            await _deliverProduct(purchaseDetails);
            _purchaseCallback?.call(purchaseDetails.status, purchaseDetails.productID, null);
          }
          
          // Complete the purchase
          if (purchaseDetails.pendingCompletePurchase) {
            await _iap.completePurchase(purchaseDetails);
          }
          break;
          
        case PurchaseStatus.error:
          _handleError(purchaseDetails.error);
          _purchaseCallback?.call(PurchaseStatus.error, purchaseDetails.productID, purchaseDetails.error?.message);
          break;
          
        case PurchaseStatus.canceled:
          debugPrint('Purchase canceled by user');
          _purchaseCallback?.call(PurchaseStatus.canceled, purchaseDetails.productID, null);
          break;
      }
    }
  }

  /// Verify purchase (implement server-side verification in production)
  static Future<bool> _verifyPurchase(PurchaseDetails purchaseDetails) async {
    // TODO: In production, verify the purchase with your backend server
    // Send purchaseDetails.verificationData to your server for validation
    
    // For now, accept all purchases (DEVELOPMENT ONLY)
    return true;
  }

  /// Deliver the purchased product to the user
  static Future<void> _deliverProduct(PurchaseDetails purchaseDetails) async {
    // Add to active purchases
    activePurchases.add(purchaseDetails.productID);
    
    // Persist active purchases
    await _prefs?.setStringList(_activePurchasesKey, activePurchases.toList());
    
    // Update subscription status in your app
    debugPrint('Product delivered: ${purchaseDetails.productID}');
  }
    
    // TODO: Update your subscription state management
    // Example: ref.read(subscriptionProvider.notifier).updatePremiumStatus(true);
  }

  /// Check if user has active premium subscription
  static bool hasPremiumSubscription() {
    return activePurchases.contains(monthlySubscriptionId) ||
           activePurchases.contains(yearlySubscriptionId) ||
           activePurchases.contains(lifetimeSubscriptionId);
  }

  /// Get product by ID
  static ProductDetails? getProduct(String productId) {
    try {
      return availableProducts.firstWhere((product) => product.id == productId);
    } catch (e) {
      return null;
    }
  }

  /// Show pending purchase UI
  static void _showPendingUI() {
    debugPrint('Purchase pending...');
  }

  /// Handle purchase errors
  static void _handleError(IAPError? error) {
    if (error != null) {
      debugPrint('Purchase error: ${error.message}');
    }
  }

  /// Dispose the service
  static void dispose() {
    _subscription?.cancel();
  }
}

/// Extension to format product prices
extension ProductDetailsExtension on ProductDetails {
  /// Get formatted price string (e.g., "₹129/month")
  String get formattedPrice {
    if (Platform.isAndroid && this is GooglePlayProductDetails) {
      final androidProduct = this as GooglePlayProductDetails;
      return androidProduct.productDetails.oneTimePurchaseOfferDetails?.formattedPrice ?? price;
    } else if (Platform.isIOS && this is AppStoreProductDetails) {
      return price;
    }
    return price;
  }
  
  /// Get subscription period (e.g., "monthly", "yearly")
  String get period {
    if (id.contains('monthly')) return 'monthly';
    if (id.contains('yearly')) return 'yearly';
    if (id.contains('lifetime')) return 'lifetime';
    return '';
  }
}
