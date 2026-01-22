import 'package:flutter/material.dart';

enum OrderType { sales, purchase }

enum PaymentStatus { paid, pending, partial }

class OrderDetailModel {
  final String orderId;
  final OrderType orderType;
  final String partyName;
  final String partyPhone;
  final String partyAddress;
  final List<OrderLineItem> items;
  final String truckNumber;
  final PaymentStatus paymentStatus;
  final DateTime orderDate;
  final String notes;

  OrderDetailModel({
    required this.orderId,
    required this.orderType,
    required this.partyName,
    required this.partyPhone,
    required this.partyAddress,
    required this.items,
    required this.truckNumber,
    required this.paymentStatus,
    required this.orderDate,
    required this.notes,
  });

  double get totalAmount => items.fold(0, (sum, item) => sum + item.lineTotal);
}

class OrderLineItem {
  final String itemName;
  final double quantity;
  final String unit;
  final double rate;

  OrderLineItem({
    required this.itemName,
    required this.quantity,
    required this.unit,
    required this.rate,
  });

  double get lineTotal => quantity * rate;
}

class OrderDetailScreen extends StatelessWidget {
  final OrderDetailModel order;

  const OrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Order ${order.orderId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Edit order
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Order Type Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: order.orderType == OrderType.sales
                  ? const Color(0xFF10B981).withOpacity(0.1)
                  : const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: order.orderType == OrderType.sales
                    ? const Color(0xFF10B981).withOpacity(0.3)
                    : const Color(0xFF3B82F6).withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  order.orderType == OrderType.sales
                      ? Icons.trending_up
                      : Icons.shopping_cart,
                  size: 16,
                  color: order.orderType == OrderType.sales
                      ? const Color(0xFF10B981)
                      : const Color(0xFF3B82F6),
                ),
                const SizedBox(width: 6),
                Text(
                  order.orderType == OrderType.sales ? 'SALES' : 'PURCHASE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: order.orderType == OrderType.sales
                        ? const Color(0xFF10B981)
                        : const Color(0xFF3B82F6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Party Details Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Party Details',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: Icons.person,
                    label: 'Name',
                    value: order.partyName,
                  ),
                  _DetailRow(
                    icon: Icons.phone,
                    label: 'Phone',
                    value: order.partyPhone,
                  ),
                  _DetailRow(
                    icon: Icons.location_on,
                    label: 'Address',
                    value: order.partyAddress,
                  ),
                  _DetailRow(
                    icon: Icons.local_shipping,
                    label: 'Truck Number',
                    value: order.truckNumber,
                  ),
                  _DetailRow(
                    icon: Icons.calendar_today,
                    label: 'Order Date',
                    value:
                        '${order.orderDate.day}/${order.orderDate.month}/${order.orderDate.year}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Items List
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Items',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...order.items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return Column(
                      children: [
                        if (index > 0) const Divider(),
                        _ItemRow(item: item),
                      ],
                    );
                  }).toList(),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Total Amount Card
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Amount',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '₹${order.totalAmount.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Payment Status
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payment Status',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getPaymentStatusColor(order.paymentStatus)
                              .withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _getPaymentStatusColor(order.paymentStatus)
                                .withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          _getPaymentStatusLabel(order.paymentStatus),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _getPaymentStatusColor(order.paymentStatus),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (order.paymentStatus != PaymentStatus.paid)
                    FilledButton.icon(
                      onPressed: () {
                        // TODO: Mark as paid
                      },
                      icon: const Icon(Icons.check_circle, size: 18),
                      label: const Text('Mark Paid'),
                    ),
                ],
              ),
            ),
          ),
          if (order.notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notes',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.notes,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return const Color(0xFF10B981);
      case PaymentStatus.pending:
        return const Color(0xFFEF4444);
      case PaymentStatus.partial:
        return const Color(0xFFF59E0B);
    }
  }

  String _getPaymentStatusLabel(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return 'PAID';
      case PaymentStatus.pending:
        return 'PENDING';
      case PaymentStatus.partial:
        return 'PARTIAL';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  final OrderLineItem item;

  const _ItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.itemName,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Qty: ${item.quantity} ${item.unit}',
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                'Rate: ₹${item.rate.toStringAsFixed(2)}',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Total: ',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              Text(
                '₹${item.lineTotal.toStringAsFixed(2)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
