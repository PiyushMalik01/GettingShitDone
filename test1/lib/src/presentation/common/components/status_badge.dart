import 'package:flutter/material.dart';
import '../theme.dart';

enum StatusType { success, warning, error, neutral }

class StatusBadge extends StatelessWidget {
  final String label;
  final StatusType type;

  const StatusBadge({
    Key? key,
    required this.label,
    this.type = StatusType.neutral,
  }) : super(key: key);

  Color _getBackgroundColor(BuildContext context) {
    switch (type) {
      case StatusType.success:
        return AppTheme.statusSuccess.withOpacity(0.1);
      case StatusType.warning:
        return AppTheme.statusWarning.withOpacity(0.1);
      case StatusType.error:
        return AppTheme.statusError.withOpacity(0.1);
      case StatusType.neutral:
        return Theme.of(context).colorScheme.primary.withOpacity(0.1);
    }
  }

  Color _getTextColor() {
    switch (type) {
      case StatusType.success:
        return AppTheme.statusSuccess;
      case StatusType.warning:
        return AppTheme.statusWarning;
      case StatusType.error:
        return AppTheme.statusError;
      case StatusType.neutral:
        return AppTheme.primaryLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getBackgroundColor(context),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _getTextColor(),
        ),
      ),
    );
  }
}
