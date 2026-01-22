import 'package:flutter/material.dart';
import 'order_detail_screen.dart';
import 'add_sale_screen.dart';
import 'add_purchase_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  OrderType _selectedType = OrderType.sales;

  final List<OrderSummary> _allOrders = [
    OrderSummary(
      id: 'SO001',
      type: OrderType.sales,
      partyName: 'Rajesh Traders',
      quantity: 500,
      totalAmount: 125000,
      date: DateTime.now().subtract(const Duration(hours: 2)),
      paymentStatus: PaymentStatus.paid,
    ),
    OrderSummary(
      id: 'PO023',
      type: OrderType.purchase,
      partyName: 'Steel Suppliers Ltd',
      quantity: 10,
      totalAmount: 450000,
      date: DateTime.now().subtract(const Duration(hours: 5)),
      paymentStatus: PaymentStatus.pending,
    ),
    OrderSummary(
      id: 'SO002',
      type: OrderType.sales,
      partyName: 'Mumbai Construction',
      quantity: 800,
      totalAmount: 200000,
      date: DateTime.now().subtract(const Duration(days: 1)),
      paymentStatus: PaymentStatus.partial,
    ),
    OrderSummary(
      id: 'PO024',
      type: OrderType.purchase,
      partyName: 'Coil Suppliers Inc',
      quantity: 15,
      totalAmount: 675000,
      date: DateTime.now().subtract(const Duration(days: 2)),
      paymentStatus: PaymentStatus.paid,
    ),
  ];

  List<OrderSummary> get _filteredOrders =>
      _allOrders.where((order) => order.type == _selectedType).toList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Show filter dialog
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Show search
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Type Selector
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _TypeChip(
                    label: 'Sales',
                    icon: Icons.trending_up,
                    color: const Color(0xFF10B981),
                    isSelected: _selectedType == OrderType.sales,
                    onTap: () {
                      setState(() {
                        _selectedType = OrderType.sales;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TypeChip(
                    label: 'Purchases',
                    icon: Icons.shopping_cart,
                    color: const Color(0xFF3B82F6),
                    isSelected: _selectedType == OrderType.purchase,
                    onTap: () {
                      setState(() {
                        _selectedType = OrderType.purchase;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),

          // Orders List
          Expanded(
            child: _filteredOrders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 64,
                          color: theme.colorScheme.primary.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No ${_selectedType == OrderType.sales ? 'sales' : 'purchase'} orders',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredOrders.length,
                    itemBuilder: (context, index) {
                      final order = _filteredOrders[index];
                      return _OrderCard(
                        order: order,
                        onTap: () {
                          // Navigate to detail screen with mock data
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OrderDetailScreen(
                                order: OrderDetailModel(
                                  orderId: order.id,
                                  orderType: order.type,
                                  partyName: order.partyName,
                                  partyPhone: '+91 98765 43210',
                                  partyAddress: 'Mumbai, Maharashtra',
                                  items: [
                                    OrderLineItem(
                                      itemName: 'ERW Pipe 2"',
                                      quantity: order.quantity,
                                      unit: 'Pcs',
                                      rate: order.totalAmount / order.quantity,
                                    ),
                                  ],
                                  truckNumber: 'MH-12-AB-1234',
                                  paymentStatus: order.paymentStatus,
                                  orderDate: order.date,
                                  notes: 'Sample order notes',
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => _selectedType == OrderType.sales
                  ? const AddSaleScreen()
                  : const AddPurchaseScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: Text('Add ${_selectedType == OrderType.sales ? 'Sale' : 'Purchase'}'),
      ),
    );
  }
}

class OrderSummary {
  final String id;
  final OrderType type;
  final String partyName;
  final double quantity;
  final double totalAmount;
  final DateTime date;
  final PaymentStatus paymentStatus;

  OrderSummary({
    required this.id,
    required this.type,
    required this.partyName,
    required this.quantity,
    required this.totalAmount,
    required this.date,
    required this.paymentStatus,
  });
}

class _TypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : theme.colorScheme.surface,
          border: Border.all(
            color: isSelected ? color : theme.colorScheme.outline.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? color : theme.colorScheme.onSurface.withOpacity(0.6),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: isSelected ? color : theme.colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderSummary order;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.onTap,
  });

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inHours < 24) {
      if (diff.inMinutes < 60) {
        return '${diff.inMinutes}m ago';
      }
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Color _getPaymentStatusColor() {
    switch (order.paymentStatus) {
      case PaymentStatus.paid:
        return const Color(0xFF10B981);
      case PaymentStatus.pending:
        return const Color(0xFFEF4444);
      case PaymentStatus.partial:
        return const Color(0xFFF59E0B);
    }
  }

  String _getPaymentStatusLabel() {
    switch (order.paymentStatus) {
      case PaymentStatus.paid:
        return 'PAID';
      case PaymentStatus.pending:
        return 'PENDING';
      case PaymentStatus.partial:
        return 'PARTIAL';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = order.type == OrderType.sales
        ? const Color(0xFF10B981)
        : const Color(0xFF3B82F6);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.id,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getPaymentStatusColor().withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _getPaymentStatusColor().withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      _getPaymentStatusLabel(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _getPaymentStatusColor(),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 18,
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.partyName,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.inventory_2_outlined,
                        size: 18,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${order.quantity.toInt()} ${order.type == OrderType.sales ? 'Pcs' : 'MT'}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  Text(
                    '₹${order.totalAmount.toStringAsFixed(0)}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: theme.colorScheme.onSurface.withOpacity(0.5),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _formatDate(order.date),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}