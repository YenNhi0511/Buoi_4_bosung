import 'database_service.dart';
import '../models/notification_model.dart';

class NotificationService {
  final DatabaseService _db = DatabaseService();
  final List<void Function(AppNotification)> _listeners = [];

  // Initialize local notification service
  Future<void> init({void Function(AppNotification)? onNotification}) async {
    if (onNotification != null) {
      _listeners.add(onNotification);
    }
  }

  // Add listener for notifications
  void addListener(void Function(AppNotification) listener) {
    _listeners.add(listener);
  }

  // Remove listener
  void removeListener(void Function(AppNotification) listener) {
    _listeners.remove(listener);
  }

  // Send notification to a user
  Future<void> sendNotification({
    required String userId,
    required String title,
    required String message,
    String type = 'general',
  }) async {
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      title: title,
      message: message,
      type: type,
      isRead: false,
      createdAt: DateTime.now(),
    );

    await _db.insertNotification(notification);

    // Notify listeners
    for (final listener in _listeners) {
      listener(notification);
    }
  }

  // Send notification to all users (for admin/teacher)
  Future<void> sendToAll({
    required String title,
    required String message,
    String type = 'announcement',
  }) async {
    final users = await _db.getAllUsers();
    for (final user in users) {
      await sendNotification(
        userId: user.id,
        title: title,
        message: message,
        type: type,
      );
    }
  }

  // Get unread notification count for user
  Future<int> getUnreadCount(String userId) async {
    final notifications = await _db.getNotificationsByUser(userId);
    return notifications.where((n) => !n.isRead).length;
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    await _db.markNotificationAsRead(notificationId);
  }

  // Mark all notifications as read for user
  Future<void> markAllAsRead(String userId) async {
    final notifications = await _db.getNotificationsByUser(userId);
    for (final n in notifications) {
      if (!n.isRead) {
        await _db.markNotificationAsRead(n.id);
      }
    }
  }
}
