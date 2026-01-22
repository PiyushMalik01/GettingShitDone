import 'package:flutter/material.dart';

class FilterChipGroup extends StatelessWidget {
  final List<String> options;
  final String? selectedOption;
  final ValueChanged<String?> onSelected;

  const FilterChipGroup({
    Key? key,
    required this.options,
    required this.selectedOption,
    required this.onSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilterChip(
          label: const Text('All'),
          selected: selectedOption == null,
          onSelected: (selected) {
            if (selected) onSelected(null);
          },
        ),
        ...options.map((option) {
          return FilterChip(
            label: Text(option),
            selected: selectedOption == option,
            onSelected: (selected) {
              onSelected(selected ? option : null);
            },
          );
        }).toList(),
      ],
    );
  }
}
