import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../../common/widgets/stat_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Performance Metrics Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              StatCard(
                title: 'Total Revenue',
                value: '\$48,250',
                icon: Icons.trending_up,
                color: const Color(0xFF10B981),
                subtitle: '+15.3% this month',
              ),
              StatCard(
                title: 'Avg. Order Value',
                value: '\$156.42',
                icon: Icons.receipt_long,
                color: const Color(0xFF7C3AED),
                subtitle: '+2.1% this month',
              ),
              StatCard(
                title: 'Conversion Rate',
                value: '68%',
                icon: Icons.percent,
                color: const Color(0xFF3B82F6),
                subtitle: '+5% this month',
              ),
              StatCard(
                title: 'Active Customers',
                value: '342',
                icon: Icons.people,
                color: const Color(0xFFF59E0B),
                subtitle: '+28 this month',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Revenue Trend Chart
          Text(
            'Revenue Trend',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 250,
                child: SfCartesianChart(
                  primaryXAxis: const CategoryAxis(),
                  series: <CartesianSeries>[
                    SplineAreaSeries<_ChartData, String>(
                      dataSource: _getRevenueData(),
                      xValueMapper: (_ChartData data, _) => data.x,
                      yValueMapper: (_ChartData data, _) => data.y,
                      color: const Color(0xFF7FA785).withOpacity(0.3),
                      borderColor: const Color(0xFF7FA785),
                      borderWidth: 3,
                      markerSettings: const MarkerSettings(
                        isVisible: true,
                        color: Color(0xFF7FA785),
                        borderColor: Colors.white,
                        borderWidth: 2,
                      ),
                    ),
                  ],
                  tooltipBehavior: TooltipBehavior(enable: true),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Order Status Distribution
          Text(
            'Order Status Distribution',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 250,
                child: SfCircularChart(
                  legend: const Legend(
                    isVisible: true,
                    position: LegendPosition.bottom,
                    overflowMode: LegendItemOverflowMode.wrap,
                  ),
                  series: <CircularSeries>[
                    DoughnutSeries<_StatusData, String>(
                      dataSource: _getStatusData(),
                      xValueMapper: (_StatusData data, _) => data.status,
                      yValueMapper: (_StatusData data, _) => data.count,
                      pointColorMapper: (_StatusData data, _) => data.color,
                      dataLabelSettings: const DataLabelSettings(
                        isVisible: true,
                        labelPosition: ChartDataLabelPosition.outside,
                      ),
                      dataLabelMapper: (_StatusData data, _) => '${data.count}',
                      innerRadius: '60%',
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Performance by Day
          Text(
            'Orders by Day of Week',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 250,
                child: SfCartesianChart(
                  primaryXAxis: const CategoryAxis(),
                  primaryYAxis: const NumericAxis(),
                  series: <CartesianSeries>[
                    ColumnSeries<_DayData, String>(
                      dataSource: _getDayData(),
                      xValueMapper: (_DayData data, _) => data.day,
                      yValueMapper: (_DayData data, _) => data.orders,
                      color: const Color(0xFF7C3AED),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(8),
                      ),
                      dataLabelSettings: const DataLabelSettings(
                        isVisible: true,
                      ),
                    ),
                  ],
                  tooltipBehavior: TooltipBehavior(enable: true),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Premium Features Banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF7C3AED),
                  const Color(0xFF7C3AED).withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.auto_graph,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Unlock Advanced Analytics',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Get detailed insights, custom reports, and predictive analytics to grow your business.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF7C3AED),
                  ),
                  child: const Text('Upgrade Now'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<_ChartData> _getRevenueData() {
    return [
      _ChartData('Jan', 3200),
      _ChartData('Feb', 4100),
      _ChartData('Mar', 3800),
      _ChartData('Apr', 5200),
      _ChartData('May', 6100),
      _ChartData('Jun', 5800),
      _ChartData('Jul', 7200),
    ];
  }

  List<_StatusData> _getStatusData() {
    return [
      _StatusData('Delivered', 119, const Color(0xFF10B981)),
      _StatusData('Shipped', 12, const Color(0xFF3B82F6)),
      _StatusData('Processing', 8, const Color(0xFF7C3AED)),
      _StatusData('Pending', 8, const Color(0xFFF59E0B)),
      _StatusData('Cancelled', 3, const Color(0xFFEF4444)),
    ];
  }

  List<_DayData> _getDayData() {
    return [
      _DayData('Mon', 24),
      _DayData('Tue', 28),
      _DayData('Wed', 22),
      _DayData('Thu', 31),
      _DayData('Fri', 35),
      _DayData('Sat', 18),
      _DayData('Sun', 12),
    ];
  }
}

class _ChartData {
  final String x;
  final double y;

  _ChartData(this.x, this.y);
}

class _StatusData {
  final String status;
  final int count;
  final Color color;

  _StatusData(this.status, this.count, this.color);
}

class _DayData {
  final String day;
  final int orders;

  _DayData(this.day, this.orders);
}
