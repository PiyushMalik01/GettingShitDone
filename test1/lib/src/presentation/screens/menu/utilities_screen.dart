import 'package:flutter/material.dart';

class UtilitiesScreen extends StatelessWidget {
  const UtilitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Utilities'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Measurement Units',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _UtilityRow(label: 'Weight', value: 'Tons'),
                  const Divider(),
                  _UtilityRow(label: 'Length', value: 'Meters'),
                  const Divider(),
                  _UtilityRow(label: 'Thickness', value: 'Millimeters (mm)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pipe Sizes',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _UtilityRow(label: 'Small', value: '1 inch, 1.5 inch'),
                  const Divider(),
                  _UtilityRow(label: 'Medium', value: '2 inch, 2.5 inch'),
                  const Divider(),
                  _UtilityRow(label: 'Large', value: '3 inch, 4 inch'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Material Grades',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _UtilityRow(label: 'Grade A', value: 'Standard quality'),
                  const Divider(),
                  _UtilityRow(label: 'Grade B', value: 'Premium quality'),
                  const Divider(),
                  _UtilityRow(label: 'Grade C', value: 'Industrial grade'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UtilityRow extends StatelessWidget {
  final String label;
  final String value;

  const _UtilityRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
}
