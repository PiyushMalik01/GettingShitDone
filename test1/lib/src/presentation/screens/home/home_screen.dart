import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/theme_provider.dart';
import '../menu/utilities_screen.dart';
import '../menu/billing_screen.dart';
import '../menu/freight_calculator_screen.dart';
import '../menu/commission_screen.dart';
import '../menu/enhanced_settings_screen.dart';

enum ActivityType { sales, purchase, production }

class Activity {
  final String id;
  final ActivityType type;
  final String description;
  final double amount;
  final DateTime date;

  Activity({
    required this.id,
    required this.type,
    required this.description,
    required this.amount,
    required this.date,
  });
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  final TextEditingController _searchController = TextEditingController();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  final Map<DateTime, List<Activity>> _activities = {};

  @override
  void initState() {
    super.initState();
    _generateMockActivities();
  }

  void _generateMockActivities() {
    final now = DateTime.now();
    for (int i = 0; i < 30; i++) {
      final date = DateTime(now.year, now.month, now.day - i);
      _activities[date] = [
        if (i % 2 == 0)
          Activity(
            id: 'S${i}01',
            type: ActivityType.sales,
            description: 'ERW Pipe 2" - 500 Pcs',
            amount: 125000 + (i * 1000),
            date: date,
          ),
        if (i % 3 == 0)
          Activity(
            id: 'P${i}01',
            type: ActivityType.purchase,
            description: 'HR Coil - 10 MT',
            amount: 450000 + (i * 5000),
            date: date,
          ),
        if (i % 2 == 1)
          Activity(
            id: 'PR${i}01',
            type: ActivityType.production,
            description: 'Produced 800 Pcs',
            amount: 800,
            date: date,
          ),
      ];
    }
  }

  List<Activity> _getActivitiesForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _activities[key] ?? [];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch(String query) {
    if (query.isEmpty) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Business Query'),
        content: Text('Searching for: "$query"\n\nThis feature is coming soon.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('OrderTrack'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              ref.read(themeModeProvider.notifier).state =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Business Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Ask your business...',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onSubmitted: _handleSearch,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Quick Action Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickActionChip(
                label: 'Today\'s Sales',
                icon: Icons.trending_up,
                color: const Color(0xFFBEC5A4),
                onTap: () {},
              ),
              _QuickActionChip(
                label: 'Weekly Purchase',
                icon: Icons.shopping_cart,
                color: const Color(0xFFD5C7AD),
                onTap: () {},
              ),
              _QuickActionChip(
                label: 'Low Stock',
                icon: Icons.warning_amber,
                color: const Color(0xFFF1EAD8),
                onTap: () {},
              ),
              _QuickActionChip(
                label: 'Production Today',
                icon: Icons.precision_manufacturing,
                color: const Color(0xFF8A8E75),
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Calendar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TableCalendar(
                firstDay: DateTime.utc(2024, 1, 1),
                lastDay: DateTime.utc(2026, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  markerDecoration: const BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                ),
                eventLoader: _getActivitiesForDay,
                calendarBuilders: CalendarBuilders(
                  markerBuilder: (context, date, events) {
                    if (events.isEmpty) return null;
                    
                    final activities = events.cast<Activity>();
                    final hasSales = activities.any((a) => a.type == ActivityType.sales);
                    final hasPurchase = activities.any((a) => a.type == ActivityType.purchase);
                    final hasProduction = activities.any((a) => a.type == ActivityType.production);

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (hasSales)
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                          ),
                        if (hasPurchase)
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: const BoxDecoration(
                              color: Color(0xFF3B82F6),
                              shape: BoxShape.circle,
                            ),
                          ),
                        if (hasProduction)
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: const BoxDecoration(
                              color: Color(0xFF7C3AED),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Selected Day Activities
          if (_getActivitiesForDay(_selectedDay).isNotEmpty) ...[
            Text(
              'Activities on ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ..._getActivitiesForDay(_selectedDay).map((activity) {
              return _ActivityCard(activity: activity);
            }).toList(),
          ] else ...[
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_busy,
                      size: 48,
                      color: theme.colorScheme.onSurface.withOpacity(0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No activities on this day',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Daily Summary Section
          Text(
            'Daily Summary',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _SummaryGrid(),
          const SizedBox(height: 24),

          // Currently in Production & Currently in Use
          Row(
            children: [
              Expanded(
                child: _InfoCard(
                  icon: Icons.precision_manufacturing,
                  title: 'Currently in Production',
                  subtitle: 'ERW Pipe – 2 inch',
                  color: const Color(0xFF8A8E75),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoCard(
                  icon: Icons.layers,
                  title: 'Currently in Use',
                  subtitle: 'HR Coil – 3mm',
                  color: const Color(0xFFD5C7AD),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final theme = Theme.of(context);

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.factory_outlined,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'OrderTrack',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'ERW Pipe Manufacturing',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.build_outlined),
            title: const Text('Utilities'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UtilitiesScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_outlined),
            title: const Text('Billing'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BillingScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_shipping_outlined),
            title: const Text('Freight Calculator'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FreightCalculatorScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.percent_outlined),
            title: const Text('Commission'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CommissionScreen(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EnhancedSettingsScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & About'),
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Help & About'),
                  content: const Text(
                    'OrderTrack v1.0.0\n\n'
                    'ERW Pipe Manufacturing Plant Operations Management\n\n'
                    'For support, contact your system administrator.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFF8A8E75),
            size: 24,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              color: const Color(0xFF68604D),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: const Color(0xFF68604D),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: const Color(0xFF8A8E75)),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: const Color(0xFF68604D),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final Activity activity;

  const _ActivityCard({required this.activity});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color getColor() {
      switch (activity.type) {
        case ActivityType.sales:
          return const Color(0xFF10B981);
        case ActivityType.purchase:
          return const Color(0xFF3B82F6);
        case ActivityType.production:
          return const Color(0xFF7C3AED);
      }
    }

    IconData getIcon() {
      switch (activity.type) {
        case ActivityType.sales:
          return Icons.trending_up;
        case ActivityType.purchase:
          return Icons.shopping_cart;
        case ActivityType.production:
          return Icons.precision_manufacturing;
      }
    }

    String getTypeLabel() {
      switch (activity.type) {
        case ActivityType.sales:
          return 'Sales';
        case ActivityType.purchase:
          return 'Purchase';
        case ActivityType.production:
          return 'Production';
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: getColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(getIcon(), color: getColor(), size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    getTypeLabel(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: getColor(),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    activity.description,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (activity.type != ActivityType.production)
              Text(
                '₹${activity.amount.toStringAsFixed(0)}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: getColor(),
                ),
              )
            else
              Text(
                '${activity.amount.toInt()} Pcs',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: getColor(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _SummaryCard(
          label: 'Total Sales',
          value: '₹2,45,000',
          icon: Icons.currency_rupee,
          color: const Color(0xFF10B981),
        ),
        _SummaryCard(
          label: 'Total Purchases',
          value: '₹4,50,000',
          icon: Icons.shopping_cart,
          color: const Color(0xFF3B82F6),
        ),
        _SummaryCard(
          label: 'Production',
          value: '1,200 Pcs',
          icon: Icons.precision_manufacturing,
          color: const Color(0xFF7C3AED),
        ),
        _SummaryCard(
          label: 'Net Stock',
          value: '+400 Pcs',
          icon: Icons.inventory_2,
          color: const Color(0xFFF59E0B),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}