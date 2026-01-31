import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wolf/data/services/notification_service.dart';

/// Notification service provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
