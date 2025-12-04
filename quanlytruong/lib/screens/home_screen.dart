import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import 'schedule_screen.dart';
import 'grades_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'students_screen.dart';
import 'class_roster_screen.dart';
import 'teacher_classrooms_screen.dart';
import 'student_classrooms_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // Load data after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final data = Provider.of<DataProvider>(context, listen: false);
    if (auth.isAuthenticated && auth.user != null) {
      await data.loadSchedules();
      await data.loadNotifications(auth.user!.id);
    }
  }

  List<Widget> _buildPages(AuthProvider auth) {
    return [
      const _DashboardPage(),
      if (auth.user?.role == 'teacher') const ClassRosterScreen(),
      if (auth.user?.role == 'parent') const StudentsScreen(),
      if (auth.user?.role != 'teacher' && auth.user?.role != 'parent')
        const ScheduleScreen(),
      const GradesScreen(),
      const NotificationsScreen(),
      const ProfileScreen(),
    ];
  }

  List<BottomNavigationBarItem> _buildNavItems(AuthProvider auth) {
    return [
      const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
      BottomNavigationBarItem(
        icon: Icon(
          (auth.user?.role == 'teacher' || auth.user?.role == 'parent')
              ? Icons.group
              : Icons.calendar_today,
        ),
        label: auth.user?.role == 'teacher'
            ? 'Lớp'
            : auth.user?.role == 'parent'
            ? 'Học sinh'
            : 'Lịch học',
      ),
      const BottomNavigationBarItem(icon: Icon(Icons.grade), label: 'Điểm số'),
      const BottomNavigationBarItem(
        icon: Icon(Icons.notifications),
        label: 'Thông báo',
      ),
      const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Hồ sơ'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final pages = _buildPages(auth);
    final items = _buildNavItems(auth);

    return Scaffold(
      appBar: AppBar(
        title: Text('Quản lý trường - ${auth.user?.name ?? ''}'),
        actions: [
          IconButton(
            onPressed: () async => await auth.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: items,
      ),
    );
  }
}

// Dashboard Page
class _DashboardPage extends StatelessWidget {
  const _DashboardPage();

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final data = Provider.of<DataProvider>(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.blue.shade100,
                    child: Text(
                      auth.user?.name.isNotEmpty == true
                          ? auth.user!.name[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Xin chào, ${auth.user?.name ?? 'Người dùng'}!',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          _getRoleName(auth.user?.role),
                          style: Theme.of(context).textTheme.bodyMedium,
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
                icon: Icons.calendar_today,
                title: 'Lich hoc',
                value: '${data.schedules.length}',
                color: Colors.blue,
              ),
              _StatCard(
                icon: Icons.grade,
                title: 'Diem so',
                value: '${data.grades.length}',
                color: Colors.green,
              ),
              _StatCard(
                icon: Icons.notifications,
                title: 'Thong bao moi',
                value: '${data.notifications.where((n) => !n.isRead).length}',
                color: Colors.orange,
              ),
              _StatCard(
                icon: Icons.people,
                title: 'Hoc sinh',
                value: '${data.students.length}',
                color: Colors.purple,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Classrooms Section - Show for teacher and student
          if (auth.user?.role == 'teacher' || auth.user?.role == 'student') ...[
            Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.class_, color: Colors.indigo.shade700),
                ),
                title: Text(
                  auth.user?.role == 'teacher'
                      ? 'Quan ly lop hoc'
                      : 'Lop hoc cua toi',
                ),
                subtitle: Text(
                  auth.user?.role == 'teacher'
                      ? 'Tao lop va quan ly hoc sinh'
                      : 'Xem cac lop da tham gia',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => auth.user?.role == 'teacher'
                          ? const TeacherClassroomsScreen()
                          : const StudentClassroomsScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Recent Notifications
          Text(
            'Thông báo gần đây',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (data.notifications.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Không có thông báo mới'),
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

  String _getRoleName(String? role) {
    switch (role) {
      case 'student':
        return 'Học sinh';
      case 'parent':
        return 'Phụ huynh';
      case 'teacher':
        return 'Giáo viên';
      case 'admin':
        return 'Quản trị viên';
      default:
        return 'Người dùng';
    }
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
