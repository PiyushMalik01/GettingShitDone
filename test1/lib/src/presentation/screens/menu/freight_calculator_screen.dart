import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FreightCalculatorScreen extends StatefulWidget {
  const FreightCalculatorScreen({super.key});

  @override
  State<FreightCalculatorScreen> createState() =>
      _FreightCalculatorScreenState();
}

class _FreightCalculatorScreenState extends State<FreightCalculatorScreen> {
  final _distanceController = TextEditingController();
  final _rateController = TextEditingController();

  double get _totalFreight {
    final distance = double.tryParse(_distanceController.text) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 0;
    return distance * rate;
  }

  @override
  void initState() {
    super.initState();
    _distanceController.addListener(() => setState(() {}));
    _rateController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _distanceController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Freight Calculator'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Calculate Transportation Cost',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Distance
                  TextFormField(
                    controller: _distanceController,
                    decoration: const InputDecoration(
                      labelText: 'Distance',
                      suffixText: 'km',
                      prefixIcon: Icon(Icons.route),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Rate per Ton
                  TextFormField(
                    controller: _rateController,
                    decoration: const InputDecoration(
                      labelText: 'Rate per Ton',
                      prefixText: '₹ ',
                      suffixText: 'per km',
                      prefixIcon: Icon(Icons.currency_rupee),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Divider(),
                  const SizedBox(height: 16),

                  // Total Freight
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Freight',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '₹${_totalFreight.toStringAsFixed(2)}',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
