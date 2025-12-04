import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/data_provider.dart';
import '../models/grade_model.dart';
import '../models/attendance_model.dart';
import '../models/schedule_model.dart';
import '../models/student_model.dart';
import 'package:intl/intl.dart';

class ChildDetailsScreen extends StatefulWidget {
  final String studentId;
  final String name;
  const ChildDetailsScreen({
    Key? key,
    required this.studentId,
    required this.name,
  }) : super(key: key);

  @override
  State<ChildDetailsScreen> createState() => _ChildDetailsScreenState();
}

class _ChildDetailsScreenState extends State<ChildDetailsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Student? _student;
  List<Grade> _grades = [];
  List<Attendance> _attendance = [];
  List<Schedule> _schedules = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final data = Provider.of<DataProvider>(context, listen: false);
    setState(() => _loading = true);

    // Load student info
    await data.loadStudents();
    _student = data.students.firstWhere(
      (s) => s.id == widget.studentId,
      orElse: () => Student(
        id: widget.studentId,
        userId: '',
        name: widget.name,
        classRoom: '',
        studentId: '',
        dateOfBirth: DateTime.now(),
        enrollmentDate: DateTime.now(),
      ),
    );

    // Load grades for this student
    await data.loadGrades();
    _grades = data.grades
        .where((g) => g.studentId == widget.studentId)
        .toList();

    // Load attendance for this student
    await data.loadAttendance();
    _attendance = data.attendance
        .where((a) => a.studentId == widget.studentId)
        .toList();

    // Load schedules
    await data.loadSchedules();
    _schedules = data.schedules;

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chi tiết: ${widget.name}'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Thông tin', icon: Icon(Icons.person)),
            Tab(text: 'Điểm', icon: Icon(Icons.grade)),
            Tab(text: 'Điểm danh', icon: Icon(Icons.check_circle)),
            Tab(text: 'Thời khóa biểu', icon: Icon(Icons.schedule)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildInfoTab(),
                _buildGradesTab(),
                _buildAttendanceTab(),
                _buildScheduleTab(),
              ],
            ),
    );
  }

  Widget _buildInfoTab() {
    if (_student == null) {
      return const Center(child: Text('Không tìm thấy thông tin học sinh'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.blue.shade100,
            child: Text(
              widget.name.isNotEmpty ? widget.name[0].toUpperCase() : 'S',
              style: const TextStyle(fontSize: 40),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _infoRow(Icons.badge, 'MSHS', _student!.studentId),
                  _infoRow(Icons.class_, 'Lớp', _student!.classRoom),
                  _infoRow(
                    Icons.cake,
                    'Ngày sinh',
                    DateFormat('dd/MM/yyyy').format(_student!.dateOfBirth),
                  ),
                  if (_student!.phone != null)
                    _infoRow(Icons.phone, 'SĐT', _student!.phone!),
                  if (_student!.address != null)
                    _infoRow(Icons.home, 'Địa chỉ', _student!.address!),
                  _infoRow(
                    Icons.school,
                    'Ngày nhập học',
                    DateFormat('dd/MM/yyyy').format(_student!.enrollmentDate),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Summary cards
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  'Điểm TB',
                  _calculateAverageGrade(),
                  Icons.grade,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryCard(
                  'Điểm danh',
                  '${_attendance.where((a) => a.status == 'present').length}/${_attendance.length}',
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 12),
          Text('$label:', style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      color: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 12)),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _calculateAverageGrade() {
    if (_grades.isEmpty) return '—';
    final avg =
        _grades.map((g) => g.score).reduce((a, b) => a + b) / _grades.length;
    return avg.toStringAsFixed(1);
  }

  Widget _buildGradesTab() {
    if (_grades.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.grade_outlined, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text('Chưa có điểm'),
          ],
        ),
      );
    }

    // Group grades by subject
    final gradesBySubject = <String, List<Grade>>{};
    for (var g in _grades) {
      gradesBySubject.putIfAbsent(g.subject, () => []).add(g);
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: gradesBySubject.entries.map((entry) {
          final subject = entry.key;
          final grades = entry.value;
          final avg =
              grades.map((g) => g.score).reduce((a, b) => a + b) /
              grades.length;

          return Card(
            child: ExpansionTile(
              leading: Icon(Icons.book, color: Colors.blue.shade400),
              title: Text(subject),
              subtitle: Text('Trung bình: ${avg.toStringAsFixed(1)}'),
              children: grades
                  .map(
                    (g) => ListTile(
                      dense: true,
                      title: Text('HK${g.semester} - ${g.schoolYear}'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getGradeColor(g.score),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${g.score}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      subtitle: g.note != null ? Text(g.note!) : null,
                    ),
                  )
                  .toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getGradeColor(double score) {
    if (score >= 8) return Colors.green;
    if (score >= 6.5) return Colors.blue;
    if (score >= 5) return Colors.orange;
    return Colors.red;
  }

  Widget _buildAttendanceTab() {
    if (_attendance.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_available, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text('Chưa có dữ liệu điểm danh'),
          ],
        ),
      );
    }

    // Sort by date descending
    final sortedAttendance = List<Attendance>.from(_attendance)
      ..sort((a, b) => b.date.compareTo(a.date));

    // Calculate statistics
    final present = _attendance.where((a) => a.status == 'present').length;
    final absent = _attendance.where((a) => a.status == 'absent').length;
    final late = _attendance.where((a) => a.status == 'late').length;
    final excused = _attendance.where((a) => a.status == 'excused').length;

    return Column(
      children: [
        // Statistics
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _statChip('Có mặt', present, Colors.green),
              _statChip('Vắng', absent, Colors.red),
              _statChip('Trễ', late, Colors.orange),
              _statChip('Có phép', excused, Colors.blue),
            ],
          ),
        ),
        const Divider(),
        // Attendance list
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              itemCount: sortedAttendance.length,
              itemBuilder: (context, index) {
                final a = sortedAttendance[index];
                return ListTile(
                  leading: Icon(
                    _getAttendanceIcon(a.status),
                    color: _getAttendanceColor(a.status),
                  ),
                  title: Text(
                    DateFormat('EEEE, dd/MM/yyyy', 'vi').format(a.date),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getAttendanceColor(a.status).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getAttendanceLabel(a.status),
                      style: TextStyle(color: _getAttendanceColor(a.status)),
                    ),
                  ),
                  subtitle: a.note != null ? Text(a.note!) : null,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _statChip(String label, int count, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Text(
            '$count',
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  IconData _getAttendanceIcon(String status) {
    switch (status) {
      case 'present':
        return Icons.check_circle;
      case 'absent':
        return Icons.cancel;
      case 'late':
        return Icons.access_time;
      case 'excused':
        return Icons.info;
      default:
        return Icons.help;
    }
  }

  Color _getAttendanceColor(String status) {
    switch (status) {
      case 'present':
        return Colors.green;
      case 'absent':
        return Colors.red;
      case 'late':
        return Colors.orange;
      case 'excused':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getAttendanceLabel(String status) {
    switch (status) {
      case 'present':
        return 'Có mặt';
      case 'absent':
        return 'Vắng';
      case 'late':
        return 'Trễ';
      case 'excused':
        return 'Có phép';
      default:
        return status;
    }
  }

  Widget _buildScheduleTab() {
    if (_schedules.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule, size: 60, color: Colors.grey),
            SizedBox(height: 16),
            Text('Chưa có thời khóa biểu'),
          ],
        ),
      );
    }

    // Group by day
    final days = [
      'Thứ 2',
      'Thứ 3',
      'Thứ 4',
      'Thứ 5',
      'Thứ 6',
      'Thứ 7',
      'Chủ nhật',
    ];

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(8),
        children: days.map((day) {
          final daySchedules =
              _schedules.where((s) => s.dayOfWeek == day).toList()
                ..sort((a, b) => a.startTime.compareTo(b.startTime));

          if (daySchedules.isEmpty) return const SizedBox.shrink();

          return Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: Text(
                    day,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                ...daySchedules.map(
                  (s) => ListTile(
                    dense: true,
                    leading: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          s.startTime,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          s.endTime,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    title: Text(s.subject),
                    subtitle: Text('Lớp: ${s.classRoom}'),
                    trailing: Text('Phòng ${s.room ?? 'N/A'}'),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
