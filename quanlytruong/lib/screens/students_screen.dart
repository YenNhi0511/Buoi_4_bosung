import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../models/student_model.dart';
import 'child_details_screen.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({Key? key}) : super(key: key);

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  List<Student> _students = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final data = Provider.of<DataProvider>(context, listen: false);
    if (auth.user == null) return;

    setState(() => _loading = true);
    try {
      if (auth.user!.role == 'parent') {
        _students = await data.getStudentsByParentId(auth.user!.id);
      } else if (auth.user!.role == 'teacher' || auth.user!.role == 'admin') {
        await data.loadStudents();
        _students = data.students;
      } else {
        _students = [];
      }
    } catch (e) {
      debugPrint('Failed to load students: $e');
      _students = [];
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.people_outline,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    auth.user?.role == 'parent'
                        ? 'Không có học sinh liên kết'
                        : 'Không có học sinh',
                    style: const TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  if (auth.user?.role == 'teacher' ||
                      auth.user?.role == 'admin') ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _showAddStudentDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Thêm học sinh'),
                    ),
                  ],
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadStudents,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _students.length,
                itemBuilder: (context, index) {
                  final student = _students[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Text(
                          student.name.isNotEmpty
                              ? student.name[0].toUpperCase()
                              : 'S',
                        ),
                      ),
                      title: Text(student.name),
                      subtitle: Text(
                        'Lớp: ${student.classRoom} - MSHS: ${student.studentId}',
                      ),
                      trailing:
                          (auth.user?.role == 'teacher' ||
                              auth.user?.role == 'admin')
                          ? PopupMenuButton(
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Sửa'),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Xóa'),
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'edit') {
                                  _showEditStudentDialog(context, student);
                                } else if (value == 'delete') {
                                  _deleteStudent(student);
                                }
                              },
                            )
                          : const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ChildDetailsScreen(
                              studentId: student.id,
                              name: student.name,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
      floatingActionButton:
          (auth.user?.role == 'teacher' || auth.user?.role == 'admin')
          ? FloatingActionButton(
              onPressed: () => _showAddStudentDialog(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Future<void> _showAddStudentDialog(BuildContext context) async {
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String name = '';
    String classRoom = '';
    String studentIdNum = '';
    String phone = '';
    String address = '';
    DateTime dateOfBirth = DateTime(2010, 1, 1);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm học sinh'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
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
                  decoration: const InputDecoration(
                    labelText: 'Mã số học sinh',
                  ),
                  validator: (v) => v?.isEmpty == true ? 'Nhập MSHS' : null,
                  onSaved: (v) => studentIdNum = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Số điện thoại'),
                  keyboardType: TextInputType.phone,
                  onSaved: (v) => phone = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Địa chỉ'),
                  onSaved: (v) => address = v ?? '',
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
                final student = Student(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  userId: '', // Will be linked when student account is created
                  name: name,
                  classRoom: classRoom,
                  studentId: studentIdNum,
                  dateOfBirth: dateOfBirth,
                  phone: phone.isEmpty ? null : phone,
                  address: address.isEmpty ? null : address,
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

  Future<void> _showEditStudentDialog(
    BuildContext context,
    Student student,
  ) async {
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String name = student.name;
    String classRoom = student.classRoom;
    String studentIdNum = student.studentId;
    String phone = student.phone ?? '';
    String address = student.address ?? '';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sửa thông tin học sinh'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Họ và tên'),
                  initialValue: name,
                  validator: (v) => v?.isEmpty == true ? 'Nhập tên' : null,
                  onSaved: (v) => name = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Lớp'),
                  initialValue: classRoom,
                  validator: (v) => v?.isEmpty == true ? 'Nhập lớp' : null,
                  onSaved: (v) => classRoom = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Mã số học sinh',
                  ),
                  initialValue: studentIdNum,
                  validator: (v) => v?.isEmpty == true ? 'Nhập MSHS' : null,
                  onSaved: (v) => studentIdNum = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Số điện thoại'),
                  initialValue: phone,
                  keyboardType: TextInputType.phone,
                  onSaved: (v) => phone = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Địa chỉ'),
                  initialValue: address,
                  onSaved: (v) => address = v ?? '',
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
                final updatedStudent = student.copyWith(
                  name: name,
                  classRoom: classRoom,
                  studentId: studentIdNum,
                  phone: phone.isEmpty ? null : phone,
                  address: address.isEmpty ? null : address,
                );
                await data.updateStudent(updatedStudent);
                Navigator.pop(ctx);
                _loadStudents();
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStudent(Student student) async {
    final data = Provider.of<DataProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa học sinh "${student.name}"?'),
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
      await data.deleteStudent(student.id);
      _loadStudents();
    }
  }
}
