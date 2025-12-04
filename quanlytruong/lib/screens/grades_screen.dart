import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../models/grade_model.dart';

class GradesScreen extends StatefulWidget {
  const GradesScreen({Key? key}) : super(key: key);

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGrades();
  }

  Future<void> _loadGrades() async {
    final data = Provider.of<DataProvider>(context, listen: false);
    await data.loadGrades();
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

    final grades = data.grades;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: grades.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.assignment, size: 80, color: Colors.grey),
                    const SizedBox(height: 16),
                    const Text(
                      'Chưa có điểm số',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Điểm số sẽ được cập nhật bởi giáo viên',
                      style: TextStyle(color: Colors.grey),
                    ),
                    if (userRole == 'teacher' || userRole == 'admin') ...[
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _showAddGradeDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Thêm điểm'),
                      ),
                    ],
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadGrades,
                child: _buildGradesList(grades, userRole),
              ),
      ),
      floatingActionButton: (userRole == 'teacher' || userRole == 'admin')
          ? FloatingActionButton(
              onPressed: () => _showAddGradeDialog(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildGradesList(List<Grade> grades, String userRole) {
    // Group grades by subject
    final gradesBySubject = <String, List<Grade>>{};
    for (final grade in grades) {
      gradesBySubject.putIfAbsent(grade.subject, () => []);
      gradesBySubject[grade.subject]!.add(grade);
    }

    return ListView.builder(
      itemCount: gradesBySubject.length,
      itemBuilder: (context, index) {
        final subject = gradesBySubject.keys.elementAt(index);
        final subjectGrades = gradesBySubject[subject]!;

        // Calculate average
        double avg = 0;
        if (subjectGrades.isNotEmpty) {
          double sum = 0;
          for (final grade in subjectGrades) {
            sum += grade.score;
          }
          avg = sum / subjectGrades.length;
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: avg >= 8
                  ? Colors.green
                  : (avg >= 6.5 ? Colors.orange : Colors.red),
              child: Text(
                avg.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              subject,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${subjectGrades.length} điểm - TB: ${avg.toStringAsFixed(2)}',
            ),
            children: subjectGrades.map((grade) {
              return ListTile(
                leading: Icon(
                  Icons.grade,
                  color: grade.score >= 8
                      ? Colors.green
                      : (grade.score >= 6.5 ? Colors.orange : Colors.red),
                ),
                title: Text('${grade.score} / 10 điểm'),
                subtitle: Text(
                  'Học kỳ: ${grade.semester} - Năm: ${grade.schoolYear}${grade.note != null ? '\nGhi chú: ${grade.note}' : ''}',
                ),
                trailing: (userRole == 'teacher' || userRole == 'admin')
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
                            _showEditGradeDialog(context, grade);
                          } else if (value == 'delete') {
                            _deleteGrade(grade);
                          }
                        },
                      )
                    : Text(
                        _getGradeLabel(grade.score),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: grade.score >= 8
                              ? Colors.green
                              : (grade.score >= 6.5
                                    ? Colors.orange
                                    : Colors.red),
                        ),
                      ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _showAddGradeDialog(BuildContext context) async {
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
            'Chưa có học sinh nào tham gia lớp học. Hãy tạo lớp và chia sẻ mã tham gia!',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm điểm'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Học sinh'),
                  items: students
                      .map(
                        (s) =>
                            DropdownMenuItem(value: s.id, child: Text(s.name)),
                      )
                      .toList(),
                  validator: (v) => v == null ? 'Chọn học sinh' : null,
                  onChanged: (v) => studentId = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Môn học'),
                  validator: (v) => v?.isEmpty == true ? 'Nhập môn học' : null,
                  onSaved: (v) => subject = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Điểm (0-10)'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v?.isEmpty == true) return 'Nhập điểm';
                    final d = double.tryParse(v!);
                    if (d == null || d < 0 || d > 10) {
                      return 'Điểm từ 0-10';
                    }
                    return null;
                  },
                  onSaved: (v) => score = double.tryParse(v ?? '0') ?? 0,
                ),
                DropdownButtonFormField<String>(
                  value: semester,
                  decoration: const InputDecoration(labelText: 'Học kỳ'),
                  items: const [
                    DropdownMenuItem(value: '1', child: Text('Học kỳ 1')),
                    DropdownMenuItem(value: '2', child: Text('Học kỳ 2')),
                  ],
                  onChanged: (v) => semester = v ?? '1',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Năm học'),
                  initialValue: schoolYear.toString(),
                  keyboardType: TextInputType.number,
                  onSaved: (v) =>
                      schoolYear = int.tryParse(v ?? '') ?? DateTime.now().year,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Ghi chú'),
                  onSaved: (v) => note = v ?? '',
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
                Navigator.pop(ctx);
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditGradeDialog(BuildContext context, Grade grade) async {
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String subject = grade.subject;
    double score = grade.score;
    String semester = grade.semester;
    int schoolYear = grade.schoolYear;
    String note = grade.note ?? '';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sửa điểm'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Môn học'),
                  initialValue: subject,
                  validator: (v) => v?.isEmpty == true ? 'Nhập môn học' : null,
                  onSaved: (v) => subject = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Điểm (0-10)'),
                  initialValue: score.toString(),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v?.isEmpty == true) return 'Nhập điểm';
                    final d = double.tryParse(v!);
                    if (d == null || d < 0 || d > 10) {
                      return 'Điểm từ 0-10';
                    }
                    return null;
                  },
                  onSaved: (v) => score = double.tryParse(v ?? '0') ?? 0,
                ),
                DropdownButtonFormField<String>(
                  value: semester,
                  decoration: const InputDecoration(labelText: 'Học kỳ'),
                  items: const [
                    DropdownMenuItem(value: '1', child: Text('Học kỳ 1')),
                    DropdownMenuItem(value: '2', child: Text('Học kỳ 2')),
                  ],
                  onChanged: (v) => semester = v ?? '1',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Năm học'),
                  initialValue: schoolYear.toString(),
                  keyboardType: TextInputType.number,
                  onSaved: (v) =>
                      schoolYear = int.tryParse(v ?? '') ?? DateTime.now().year,
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Ghi chú'),
                  initialValue: note,
                  onSaved: (v) => note = v ?? '',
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
                final updatedGrade = grade.copyWith(
                  subject: subject,
                  score: score,
                  semester: semester,
                  schoolYear: schoolYear,
                  note: note.isEmpty ? null : note,
                  updatedAt: DateTime.now(),
                );
                await data.updateGrade(updatedGrade);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteGrade(Grade grade) async {
    final data = Provider.of<DataProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa điểm "${grade.subject}"?'),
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
      await data.deleteGrade(grade.id);
    }
  }

  String _getGradeLabel(double score) {
    if (score >= 9) return 'Xuất sắc';
    if (score >= 8) return 'Giỏi';
    if (score >= 6.5) return 'Khá';
    if (score >= 5) return 'Trung bình';
    return 'Yếu';
  }
}
