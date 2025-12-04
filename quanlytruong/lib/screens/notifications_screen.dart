import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../models/notification_model.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final data = Provider.of<DataProvider>(context, listen: false);
    if (auth.user != null) {
      await data.loadNotifications(auth.user!.id);
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final data = Provider.of<DataProvider>(context);
    final userRole = auth.user?.role ?? 'student';

    if (!auth.isAuthenticated) {
      return const Center(child: Text('Vui lòng đăng nhập'));
    }

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final notifications = data.notifications;

    return Scaffold(
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.notifications_off,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Không có thông báo',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  if (userRole == 'teacher' || userRole == 'admin') ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _showAddNotificationDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Gửi thông báo'),
                    ),
                  ],
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadNotifications,
              child: ListView.builder(
                padding: const EdgeInsets.all(12.0),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  return _buildNotificationCard(notification, userRole);
                },
              ),
            ),
      floatingActionButton: (userRole == 'teacher' || userRole == 'admin')
          ? FloatingActionButton(
              onPressed: () => _showAddNotificationDialog(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildNotificationCard(AppNotification notification, String userRole) {
    final data = Provider.of<DataProvider>(context, listen: false);

    return Card(
      color: notification.isRead ? null : Colors.blue.shade50,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getTypeColor(notification.type),
          child: Icon(_getTypeIcon(notification.type), color: Colors.white),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead
                ? FontWeight.normal
                : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.message),
            const SizedBox(height: 4),
            Text(
              DateFormat('dd/MM/yyyy HH:mm').format(notification.createdAt),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            if (!notification.isRead)
              const PopupMenuItem(
                value: 'read',
                child: Text('Đánh dấu đã đọc'),
              ),
            if (userRole == 'teacher' || userRole == 'admin')
              const PopupMenuItem(value: 'delete', child: Text('Xóa')),
          ],
          onSelected: (value) async {
            if (value == 'read') {
              await data.markNotificationAsRead(notification.id);
            } else if (value == 'delete') {
              await _deleteNotification(notification);
            }
          },
        ),
        onTap: () async {
          if (!notification.isRead) {
            await data.markNotificationAsRead(notification.id);
          }
          _showNotificationDetail(notification);
        },
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'announcement':
        return Icons.campaign;
      case 'grade_update':
        return Icons.grade;
      case 'attendance':
        return Icons.check_circle;
      case 'event':
        return Icons.event;
      default:
        return Icons.notifications;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'announcement':
        return Colors.blue;
      case 'grade_update':
        return Colors.green;
      case 'attendance':
        return Colors.orange;
      case 'event':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _showNotificationDetail(AppNotification notification) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(notification.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.message),
            const SizedBox(height: 16),
            Text(
              'Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(notification.createdAt)}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddNotificationDialog(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String title = '';
    String message = '';
    String type = 'announcement';
    String targetUserId = '';

    // Get list of users for dropdown
    await data.loadStudents();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gửi thông báo'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Tiêu đề'),
                  validator: (v) => v?.isEmpty == true ? 'Nhập tiêu đề' : null,
                  onSaved: (v) => title = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Nội dung'),
                  maxLines: 3,
                  validator: (v) => v?.isEmpty == true ? 'Nhập nội dung' : null,
                  onSaved: (v) => message = v ?? '',
                ),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(
                    labelText: 'Loại thông báo',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'announcement',
                      child: Text('Thông báo chung'),
                    ),
                    DropdownMenuItem(
                      value: 'grade_update',
                      child: Text('Cập nhật điểm'),
                    ),
                    DropdownMenuItem(
                      value: 'attendance',
                      child: Text('Điểm danh'),
                    ),
                    DropdownMenuItem(value: 'event', child: Text('Sự kiện')),
                  ],
                  onChanged: (v) => type = v ?? 'announcement',
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'ID người nhận (để trống = gửi tất cả)',
                  ),
                  onSaved: (v) => targetUserId = v ?? '',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();

                // If no target user, send to all students
                if (targetUserId.isEmpty) {
                  for (final student in data.students) {
                    final notification = AppNotification(
                      id: '${DateTime.now().millisecondsSinceEpoch}_${student.userId}',
                      userId: student.userId,
                      title: title,
                      message: message,
                      type: type,
                    );
                    await data.addNotification(notification);
                  }
                } else {
                  final notification = AppNotification(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    userId: targetUserId,
                    title: title,
                    message: message,
                    type: type,
                  );
                  await data.addNotification(notification);
                }

                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã gửi thông báo')),
                );
              }
            },
            child: const Text('Gửi'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteNotification(AppNotification notification) async {
    final data = Provider.of<DataProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc muốn xóa thông báo "${notification.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await data.deleteNotification(notification.id);
    }
  }
}
