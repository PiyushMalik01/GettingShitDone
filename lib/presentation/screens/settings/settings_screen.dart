import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/core/constants/app_constants.dart';
import 'package:wolf/core/theme/app_colors.dart';
import 'package:wolf/core/constants/trade_enums.dart';
import 'package:wolf/data/services/currency_service.dart';
import 'package:wolf/presentation/providers/theme_provider.dart';
import 'package:wolf/presentation/providers/currency_provider.dart';
import 'package:wolf/presentation/providers/auth_provider.dart';
import 'package:wolf/presentation/providers/subscription_provider.dart';
import 'package:wolf/presentation/providers/tutorial_provider.dart';
import 'package:wolf/presentation/screens/auth/login_screen.dart';
import 'package:wolf/presentation/screens/settings/subscription_management_screen.dart';
import 'package:wolf/presentation/screens/settings/export_screen.dart';
import 'package:wolf/presentation/screens/settings/backup_restore_screen.dart';

/// Settings screen with progressive disclosure
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Section expansion states
  bool _appExpanded = false;
  bool _accountExpanded = false;

  Widget _buildSubscriptionCard(bool isDark) {
    final subscriptionStatus = ref.watch(subscriptionStatusProvider);
    final isPremium = ref.watch(isPremiumProvider);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const SubscriptionManagementScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isPremium
                ? (isDark
                      ? [Colors.amber.shade900, Colors.amber.shade700]
                      : [Colors.amber.shade700, Colors.amber.shade500])
                : (isDark
                      ? [Colors.blue.shade900, Colors.blue.shade700]
                      : [Colors.blue.shade700, Colors.blue.shade500]),
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              isPremium ? Icons.workspace_premium : Icons.card_giftcard,
              color: Colors.white,
              size: 32,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPremium ? 'Premium Active' : 'Upgrade to Premium',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isPremium
                        ? subscriptionStatus
                        : 'Unlock advanced insights & unlimited history',
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final preferredCurrency = ref.watch(preferredCurrencyProvider);
    final isDarkMode =
        themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.of(context).platformBrightness == Brightness.dark);
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDarkMode
          ? AppColors.backgroundDark
          : AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDarkMode ? AppColors.surfaceDark : AppColors.surface,
        title: const Text('Settings'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: screenWidth > 600 ? 500 : double.infinity,
          ),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // App Preferences
              _buildSection(
                title: 'App Preferences',
                subtitle: 'Display and format options',
                icon: Icons.palette_outlined,
                isExpanded: _appExpanded,
                onToggle: () => setState(() => _appExpanded = !_appExpanded),
                isDark: isDarkMode,
                children: [
                  _buildThemeSelector(
                    themeMode: themeMode,
                    onChanged: (newMode) {
                      // Defer theme change until after the frame completes
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        ref.read(themeModeProvider.notifier).setThemeMode(newMode);
                      });
                    },
                    isDark: isDarkMode,
                  ),
                  const SizedBox(height: 16),

                  _buildDropdown(
                    label: 'Currency',
                    value: preferredCurrency,
                    items: const ['USD', 'EUR', 'INR'], // Only supported currencies
                    onChanged: (v) async {
                      if (v != null) {
                        await ref
                            .read(preferredCurrencyProvider.notifier)
                            .setCurrency(v);
                      }
                    },
                    isDark: isDarkMode,
                  ),
                  const SizedBox(height: 16),
                  _buildActionTile(
                    label: 'Export Trades',
                    subtitle: 'Download your trading history',
                    icon: Icons.download_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ExportScreen()),
                      );
                    },
                    isDark: isDarkMode,
                  ),
                  const SizedBox(height: 12),
                  _buildActionTile(
                    label: 'Restart Tutorial',
                    subtitle: 'View the app walkthrough again',
                    icon: Icons.help_outline,
                    iconColor: AppColors.primary,
                    onTap: () => _restartTutorial(context),
                    isDark: isDarkMode,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Subscription & Premium
              _buildSubscriptionCard(isDarkMode),

              const SizedBox(height: 16),

              // Account & Safety
              _buildSection(
                title: 'Account & Safety',
                subtitle: 'Manage account and data',
                icon: Icons.security_outlined,
                isExpanded: _accountExpanded,
                onToggle: () =>
                    setState(() => _accountExpanded = !_accountExpanded),
                isDark: isDarkMode,
                children: [
                  _buildActionTile(
                    label: 'Backup & Restore',
                    subtitle: 'Manage your trading data backups',
                    icon: Icons.backup_outlined,
                    iconColor: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const BackupRestoreScreen(),
                        ),
                      );
                    },
                    isDark: isDarkMode,
                  ),
                  const SizedBox(height: 12),
                  _buildActionTile(
                    label: 'Export All Data',
                    subtitle: 'Complete backup download',
                    icon: Icons.cloud_download_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ExportScreen()),
                      );
                    },
                    isDark: isDarkMode,
                  ),
                  const SizedBox(height: 12),
                  // Conditional login/logout button
                  Builder(
                    builder: (context) {
                      final authState = ref.watch(authProvider);
                      if (authState.isAuthenticated) {
                        return _buildActionTile(
                          label: 'Logout',
                          subtitle: 'Sign out of your account',
                          icon: Icons.logout,
                          iconColor: Colors.red,
                          onTap: () => _handleLogout(context),
                          isDark: isDarkMode,
                        );
                      } else {
                        return _buildActionTile(
                          label: 'Login / Sign Up',
                          subtitle: 'Access your account and sync data',
                          icon: Icons.login,
                          iconColor: AppColors.primary,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
                          isDark: isDarkMode,
                        );
                      }
                    },
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // App Version
              Center(
                child: Column(
                  children: [
                    Text(
                      'Trading Tracker',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Version ${AppConstants.appVersion}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onToggle,
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: AppColors.primary, size: 22),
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
                        const SizedBox(height: 2),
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
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: children),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String suffix,
    required ValueChanged<double> onChanged,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            Text(
              '${value.toStringAsFixed(value < 10 ? 1 : 0)}$suffix',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSwitch({
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
            ),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            items: items.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
            }).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required String label,
    required String subtitle,
    required IconData icon,
    Color? iconColor,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? Colors.grey[600], size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _restartTutorial(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart Tutorial'),
        content: const Text(
          'Would you like to view the app walkthrough again? You can skip it at any time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Start Tutorial'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(tutorialProvider.notifier).resetTutorial();
      ref.read(tutorialProvider.notifier).startTutorial();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Tutorial started')));
      }
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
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

    if (confirmed == true && mounted) {
      await ref.read(authProvider.notifier).signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  Widget _buildThemeSelector({
    required ThemeMode themeMode,
    required Function(ThemeMode) onChanged,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.brightness_6_outlined,
              size: 18,
              color: Colors.grey[600],
            ),
            const SizedBox(width: 8),
            Text(
              'Theme',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[850] : Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildThemeOption(
                  icon: Icons.light_mode,
                  label: 'Light',
                  isSelected: themeMode == ThemeMode.light,
                  onTap: () => onChanged(ThemeMode.light),
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: _buildThemeOption(
                  icon: Icons.dark_mode,
                  label: 'Dark',
                  isSelected: themeMode == ThemeMode.dark,
                  onTap: () => onChanged(ThemeMode.dark),
                  isDark: isDark,
                ),
              ),
              Expanded(
                child: _buildThemeOption(
                  icon: Icons.phone_android,
                  label: 'Auto',
                  isSelected: themeMode == ThemeMode.system,
                  onTap: () => onChanged(ThemeMode.system),
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildThemeOption({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primary : AppColors.primary)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white54 : Colors.black54),
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
