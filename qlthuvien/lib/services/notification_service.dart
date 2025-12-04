import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings();
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(initSettings);
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'library_channel',
          'Library Notifications',
          channelDescription: 'Notifications for library app',
          importance: Importance.max,
          priority: Priority.high,
        );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(id, title, body, notificationDetails);
  }

  Future<void> showLoanDueNotification(String bookTitle, int daysLeft) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Sắp đến hạn trả sách',
      body: 'Sách "$bookTitle" còn $daysLeft ngày nữa đến hạn trả.',
    );
  }

  Future<void> showOverdueNotification(
    String bookTitle,
    int daysOverdue,
  ) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Quá hạn trả sách!',
      body:
          'Sách "$bookTitle" đã quá hạn $daysOverdue ngày. Vui lòng trả sách ngay.',
    );
  }

  Future<void> showBorrowSuccessNotification(String bookTitle) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Mượn sách thành công',
      body: 'Bạn đã mượn "$bookTitle" thành công.',
    );
  }

  Future<void> showReturnSuccessNotification(String bookTitle) async {
    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Trả sách thành công',
      body: 'Bạn đã trả "$bookTitle" thành công.',
    );
  }

  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }
}
