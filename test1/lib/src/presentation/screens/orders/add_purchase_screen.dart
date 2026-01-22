import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddPurchaseScreen extends StatefulWidget {
  const AddPurchaseScreen({super.key});

  @override
  State<AddPurchaseScreen> createState() => _AddPurchaseScreenState();
}

class _AddPurchaseScreenState extends State<AddPurchaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _boughtFromController = TextEditingController();
  final _coilSizeController = TextEditingController();
  final _quantityController = TextEditingController();
  final _rateController = TextEditingController();
  final _truckNumberController = TextEditingController();

  double get _calculatedAmount {
    final quantity = double.tryParse(_quantityController.text) ?? 0;
    final rate = double.tryParse(_rateController.text) ?? 0;
    return quantity * rate;
  }

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(() => setState(() {}));
    _rateController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _boughtFromController.dispose();
    _coilSizeController.dispose();
    _quantityController.dispose();
    _rateController.dispose();
    _truckNumberController.dispose();
    super.dispose();
  }

  void _savePurchase() {
    if (_formKey.currentState!.validate()) {
      // TODO: Add to mock purchases list
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Purchase added successfully'),
          backgroundColor: Color(0xFF3B82F6),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Purchase'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Bought From
            TextFormField(
              controller: _boughtFromController,
              decoration: const InputDecoration(
                labelText: 'Bought From',
                hintText: 'Supplier name',
                prefixIcon: Icon(Icons.business_outlined),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter supplier name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // HR Coil Size
            TextFormField(
              controller: _coilSizeController,
              decoration: const InputDecoration(
                labelText: 'HR Coil Size',
                hintText: '2.5mm',
                prefixIcon: Icon(Icons.layers_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter coil size';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Quantity
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                suffixText: 'Tons',
                prefixIcon: Icon(Icons.inventory_2_outlined),
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter quantity';
                }
                if (double.tryParse(value) == null || double.parse(value) <= 0) {
                  return 'Please enter a valid quantity';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Rate
            TextFormField(
              controller: _rateController,
              decoration: const InputDecoration(
                labelText: 'Rate',
                prefixText: '₹ ',
                prefixIcon: Icon(Icons.currency_rupee),
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter rate';
                }
                if (double.tryParse(value) == null || double.parse(value) <= 0) {
                  return 'Please enter a valid rate';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Amount (Auto-calculated)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: theme.colorScheme.outline.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calculate_outlined,
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Amount',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '₹${_calculatedAmount.toStringAsFixed(2)}',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Truck Number
            TextFormField(
              controller: _truckNumberController,
              decoration: const InputDecoration(
                labelText: 'Truck Number',
                hintText: 'MH-12-AB-1234',
                prefixIcon: Icon(Icons.local_shipping_outlined),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.characters,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter truck number';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // Save Button
            FilledButton.icon(
              onPressed: _savePurchase,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Save Purchase'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
