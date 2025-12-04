import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../models/student_model.dart';
import '../models/attendance_model.dart';
import 'package:intl/intl.dart';

class ClassRosterScreen extends StatefulWidget {
  const ClassRosterScreen({Key? key}) : super(key: key);

  @override
  State<ClassRosterScreen> createState() => _ClassRosterScreenState();
}

class _ClassRosterScreenState extends State<ClassRosterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Student> _students = [];
  bool _loading = true;
  String? _selectedClass;
  List<String> _classes = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadStudents();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStudents() async {
    final data = Provider.of<DataProvider>(context, listen: false);
    setState(() => _loading = true);
    await data.loadStudents();
    _students = data.students;

    // Extract unique classes
    final classSet = <String>{};
    for (var s in _students) {
      classSet.add(s.classRoom);
    }
    _classes = classSet.toList()..sort();

    if (mounted) {
      setState(() => _loading = false);
    }
  }

  List<Student> get _filteredStudents {
    if (_selectedClass == null) return _students;
    return _students.where((s) => s.classRoom == _selectedClass).toList();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lớp của tôi'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Danh sách', icon: Icon(Icons.list)),
            Tab(text: 'Điểm danh', icon: Icon(Icons.check_circle)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Class filter
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      const Text('Lọc theo lớp: '),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _selectedClass,
                        hint: const Text('Tất cả'),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('Tất cả'),
                          ),
                          ..._classes.map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          ),
                        ],
                        onChanged: (val) =>
                            setState(() => _selectedClass = val),
                      ),
                      const Spacer(),
                      Text('Tổng: ${_filteredStudents.length} học sinh'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [_buildStudentList(), _buildAttendanceTab()],
                  ),
                ),
              ],
            ),
      floatingActionButton: auth.user?.role == 'admin'
          ? FloatingActionButton(
              onPressed: () => _showAddStudentDialog(context),
              child: const Icon(Icons.person_add),
            )
          : null,
    );
  }

  Widget _buildStudentList() {
    if (_filteredStudents.isEmpty) {
      return const Center(child: Text('Không có học sinh'));
    }

    return RefreshIndicator(
      onRefresh: _loadStudents,
      child: ListView.builder(
        itemCount: _filteredStudents.length,
        itemBuilder: (context, index) {
          final s = _filteredStudents[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade100,
                child: Text(s.name.isNotEmpty ? s.name[0].toUpperCase() : 'S'),
              ),
              title: Text(s.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lớp: ${s.classRoom} - MSHS: ${s.studentId}'),
                  if (s.phone != null) Text('SĐT: ${s.phone}'),
                ],
              ),
              isThreeLine: s.phone != null,
              trailing: PopupMenuButton(
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Text('Xem chi tiết'),
                  ),
                  const PopupMenuItem(
                    value: 'attendance',
                    child: Text('Điểm danh'),
                  ),
                ],
                onSelected: (val) {
                  if (val == 'view') {
                    _showStudentDetails(s);
                  } else if (val == 'attendance') {
                    _showQuickAttendance(s);
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAttendanceTab() {
    final today = DateTime.now();
    final formattedDate = DateFormat('dd/MM/yyyy').format(today);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Điểm danh ngày $formattedDate',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(
          child: _filteredStudents.isEmpty
              ? const Center(child: Text('Không có học sinh'))
              : ListView.builder(
                  itemCount: _filteredStudents.length,
                  itemBuilder: (context, index) {
                    final s = _filteredStudents[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(s.name),
                        subtitle: Text('Lớp: ${s.classRoom}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _attendanceButton(
                              'Có',
                              Colors.green,
                              () => _markAttendance(s, 'present'),
                            ),
                            _attendanceButton(
                              'Vắng',
                              Colors.red,
                              () => _markAttendance(s, 'absent'),
                            ),
                            _attendanceButton(
                              'Trễ',
                              Colors.orange,
                              () => _markAttendance(s, 'late'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: ElevatedButton.icon(
            onPressed: _markAllPresent,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Điểm danh tất cả có mặt'),
          ),
        ),
      ],
    );
  }

  Widget _attendanceButton(String label, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: color),
          ),
          child: Text(label, style: TextStyle(color: color, fontSize: 12)),
        ),
      ),
    );
  }

  Future<void> _markAttendance(Student student, String status) async {
    final data = Provider.of<DataProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final attendance = Attendance(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      studentId: student.id,
      classRoom: student.classRoom,
      date: DateTime.now(),
      status: status,
      recordedBy: auth.user?.id ?? '',
    );
    await data.addAttendance(attendance);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã điểm danh ${student.name}: $status')),
    );
  }

  Future<void> _markAllPresent() async {
    final data = Provider.of<DataProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    for (var s in _filteredStudents) {
      final attendance = Attendance(
        id: DateTime.now().millisecondsSinceEpoch.toString() + s.id,
        studentId: s.id,
        classRoom: s.classRoom,
        date: DateTime.now(),
        status: 'present',
        recordedBy: auth.user?.id ?? '',
      );
      await data.addAttendance(attendance);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã điểm danh có mặt cho ${_filteredStudents.length} học sinh',
        ),
      ),
    );
  }

  void _showStudentDetails(Student student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(student.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow('MSHS', student.studentId),
            _detailRow('Lớp', student.classRoom),
            _detailRow(
              'Ngày sinh',
              DateFormat('dd/MM/yyyy').format(student.dateOfBirth),
            ),
            if (student.phone != null) _detailRow('SĐT', student.phone!),
            if (student.address != null)
              _detailRow('Địa chỉ', student.address!),
            _detailRow(
              'Ngày nhập học',
              DateFormat('dd/MM/yyyy').format(student.enrollmentDate),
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

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showQuickAttendance(Student student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Điểm danh: ${student.name}'),
        content: const Text('Chọn trạng thái điểm danh:'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _markAttendance(student, 'present');
            },
            child: const Text('Có mặt', style: TextStyle(color: Colors.green)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _markAttendance(student, 'absent');
            },
            child: const Text('Vắng', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _markAttendance(student, 'late');
            },
            child: const Text('Trễ', style: TextStyle(color: Colors.orange)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _markAttendance(student, 'excused');
            },
            child: const Text('Có phép', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddStudentDialog(BuildContext context) async {
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String name = '';
    String classRoom = '';
    String studentIdNum = '';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm học sinh'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Họ và tên'),
                validator: (v) => v?.isEmpty == true ? 'Nhập tên' : null,
                onSaved: (v) => name = v ?? '',
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Lớp'),
                validator: (v) => v?.isEmpty == true ? 'Nhập lớp' : null,
                onSaved: (v) => classRoom = v ?? '',
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Mã số học sinh'),
                validator: (v) => v?.isEmpty == true ? 'Nhập MSHS' : null,
                onSaved: (v) => studentIdNum = v ?? '',
              ),
            ],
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
                final student = Student(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  userId: '',
                  name: name,
                  classRoom: classRoom,
                  studentId: studentIdNum,
                  dateOfBirth: DateTime(2010, 1, 1),
                  enrollmentDate: DateTime.now(),
                );
                await data.addStudent(student);
                Navigator.pop(ctx);
                _loadStudents();
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }
}
