import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../models/schedule_model.dart';
import '../models/grade_model.dart';
import '../models/notification_model.dart';
import '../models/user_model.dart';
import 'teacher_classrooms_screen.dart';
import 'schedule_screen.dart';
import 'grades_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class TeacherHomeScreen extends StatefulWidget {
  const TeacherHomeScreen({Key? key}) : super(key: key);

  @override
  State<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends State<TeacherHomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final data = Provider.of<DataProvider>(context, listen: false);
    if (auth.user != null) {
      await data.loadSchedules();
      await data.loadGrades();
      await data.loadStudents();
      await data.loadNotifications(auth.user!.id);
      await data.loadClassroomsByTeacher(auth.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    final pages = [
      const _TeacherDashboard(),
      const TeacherClassroomsScreen(),
      const ScheduleScreen(),
      const GradesScreen(),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Giao vien: ${auth.user?.name ?? ""}'),
        actions: [
          IconButton(
            onPressed: () async => await auth.signOut(),
            icon: const Icon(Icons.logout),
            tooltip: 'Dang xuat',
          ),
        ],
      ),
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: Colors.blue,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chu'),
          BottomNavigationBarItem(icon: Icon(Icons.class_), label: 'Lop hoc'),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Lich day',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.grade), label: 'Diem so'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Thong bao',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Ho so'),
        ],
      ),
    );
  }
}

class _TeacherDashboard extends StatelessWidget {
  const _TeacherDashboard();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final data = Provider.of<DataProvider>(context);

    // Tính tổng số học sinh unique từ các lớp học
    final Set<String> uniqueStudentIds = {};
    for (final classroom in data.classrooms) {
      uniqueStudentIds.addAll(classroom.studentIds);
    }
    final totalStudents = uniqueStudentIds.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.blue,
                    child: Text(
                      auth.user?.name.isNotEmpty == true
                          ? auth.user!.name[0].toUpperCase()
                          : 'G',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chao, ${auth.user?.name ?? "Giao vien"}!',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Text(
                          'Giao vien',
                          style: TextStyle(color: Colors.blue),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quick Stats
          Text('Tong quan', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.5,
            children: [
              _StatCard(
                icon: Icons.class_,
                title: 'Lop hoc',
                value: '${data.classrooms.length}',
                color: Colors.blue,
              ),
              _StatCard(
                icon: Icons.people,
                title: 'Hoc sinh',
                value: '$totalStudents',
                color: Colors.green,
              ),
              _StatCard(
                icon: Icons.calendar_today,
                title: 'Lich day',
                value: '${data.schedules.length}',
                color: Colors.orange,
              ),
              _StatCard(
                icon: Icons.grade,
                title: 'Diem da nhap',
                value: '${data.grades.length}',
                color: Colors.purple,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Actions
          Text(
            'Thao tac nhanh',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.add_circle,
                  title: 'Them lich day',
                  color: Colors.blue,
                  onTap: () => _showAddScheduleDialog(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.grade,
                  title: 'Them diem',
                  color: Colors.green,
                  onTap: () => _showAddGradeDialog(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.notifications_active,
                  title: 'Gui thong bao',
                  color: Colors.orange,
                  onTap: () => _showAddNotificationDialog(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.class_,
                  title: 'Tao lop moi',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TeacherClassroomsScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Activity
          Text(
            'Hoat dong gan day',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (data.notifications.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Chua co hoat dong nao'),
              ),
            )
          else
            ...data.notifications
                .take(3)
                .map(
                  (n) => Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.notifications,
                        color: n.isRead ? Colors.grey : Colors.blue,
                      ),
                      title: Text(n.title),
                      subtitle: Text(
                        n.message,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  void _showAddScheduleDialog(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String subject = '';
    String classRoom = '';
    String dayOfWeek = 'Monday';
    String startTime = '08:00';
    String endTime = '09:00';
    String room = '';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Them lich day'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Mon hoc *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty == true ? 'Nhap mon hoc' : null,
                  onSaved: (v) => subject = v ?? '',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Lop *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty == true ? 'Nhap lop' : null,
                  onSaved: (v) => classRoom = v ?? '',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: dayOfWeek,
                  decoration: const InputDecoration(
                    labelText: 'Thu',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Monday', child: Text('Thu 2')),
                    DropdownMenuItem(value: 'Tuesday', child: Text('Thu 3')),
                    DropdownMenuItem(value: 'Wednesday', child: Text('Thu 4')),
                    DropdownMenuItem(value: 'Thursday', child: Text('Thu 5')),
                    DropdownMenuItem(value: 'Friday', child: Text('Thu 6')),
                    DropdownMenuItem(value: 'Saturday', child: Text('Thu 7')),
                    DropdownMenuItem(value: 'Sunday', child: Text('Chu Nhat')),
                  ],
                  onChanged: (v) => dayOfWeek = v ?? 'Monday',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Gio bat dau',
                          border: OutlineInputBorder(),
                        ),
                        initialValue: startTime,
                        onSaved: (v) => startTime = v ?? '08:00',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Gio ket thuc',
                          border: OutlineInputBorder(),
                        ),
                        initialValue: endTime,
                        onSaved: (v) => endTime = v ?? '09:00',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Phong hoc',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (v) => room = v ?? '',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Huy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                final schedule = Schedule(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  classRoom: classRoom,
                  subject: subject,
                  teacherId: auth.user!.id,
                  dayOfWeek: dayOfWeek,
                  startTime: startTime,
                  endTime: endTime,
                  room: room.isEmpty ? null : room,
                );
                await data.addSchedule(schedule);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Da them lich day thanh cong!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            child: const Text('Them'),
          ),
        ],
      ),
    );
  }

  void _showAddGradeDialog(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String studentId = '';
    String subject = '';
    double score = 0;
    String semester = '1';
    int schoolYear = DateTime.now().year;
    String note = '';

    // Lấy danh sách học sinh từ các lớp học của giảng viên
    final students = await data.getStudentsFromTeacherClassrooms(auth.user!.id);

    if (!context.mounted) return;

    if (students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Chua co hoc sinh nao tham gia lop hoc. Hay tao lop va chia se ma tham gia!',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Them diem'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Hoc sinh *',
                    border: OutlineInputBorder(),
                  ),
                  items: students
                      .map(
                        (s) =>
                            DropdownMenuItem(value: s.id, child: Text(s.name)),
                      )
                      .toList(),
                  validator: (v) => v == null ? 'Chon hoc sinh' : null,
                  onChanged: (v) => studentId = v ?? '',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Mon hoc *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty == true ? 'Nhap mon hoc' : null,
                  onSaved: (v) => subject = v ?? '',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Diem (0-10) *',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v?.isEmpty == true) return 'Nhap diem';
                    final d = double.tryParse(v!);
                    if (d == null || d < 0 || d > 10) return 'Diem tu 0-10';
                    return null;
                  },
                  onSaved: (v) => score = double.tryParse(v ?? '0') ?? 0,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: semester,
                        decoration: const InputDecoration(
                          labelText: 'Hoc ky',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: '1', child: Text('HK 1')),
                          DropdownMenuItem(value: '2', child: Text('HK 2')),
                        ],
                        onChanged: (v) => semester = v ?? '1',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Nam hoc',
                          border: OutlineInputBorder(),
                        ),
                        initialValue: schoolYear.toString(),
                        keyboardType: TextInputType.number,
                        onSaved: (v) => schoolYear =
                            int.tryParse(v ?? '') ?? DateTime.now().year,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Ghi chu',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (v) => note = v ?? '',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Huy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                final grade = Grade(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  studentId: studentId,
                  subject: subject,
                  score: score,
                  semester: semester,
                  schoolYear: schoolYear,
                  note: note.isEmpty ? null : note,
                  teacherId: auth.user!.id,
                );
                await data.addGrade(grade);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Da them diem thanh cong!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            child: const Text('Them'),
          ),
        ],
      ),
    );
  }

  void _showAddNotificationDialog(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String title = '';
    String message = '';
    String type = 'announcement';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Gui thong bao'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Tieu de *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty == true ? 'Nhap tieu de' : null,
                  onSaved: (v) => title = v ?? '',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Noi dung *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: (v) => v?.isEmpty == true ? 'Nhap noi dung' : null,
                  onSaved: (v) => message = v ?? '',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  decoration: const InputDecoration(
                    labelText: 'Loai thong bao',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'announcement',
                      child: Text('Thong bao chung'),
                    ),
                    DropdownMenuItem(
                      value: 'grade_update',
                      child: Text('Cap nhat diem'),
                    ),
                    DropdownMenuItem(
                      value: 'attendance',
                      child: Text('Diem danh'),
                    ),
                    DropdownMenuItem(value: 'event', child: Text('Su kien')),
                  ],
                  onChanged: (v) => type = v ?? 'announcement',
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Huy'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                final notification = AppNotification(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  userId: auth.user!.id,
                  title: title,
                  message: message,
                  type: type,
                );
                await data.addNotification(notification);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Da gui thong bao thanh cong!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              }
            },
            child: const Text('Gui'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(title, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.bold, color: color),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
