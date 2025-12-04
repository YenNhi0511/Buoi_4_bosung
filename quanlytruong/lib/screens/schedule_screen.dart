import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../models/schedule_model.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({Key? key}) : super(key: key);

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    final data = Provider.of<DataProvider>(context, listen: false);
    await data.loadSchedules();
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final data = Provider.of<DataProvider>(context);

    if (!auth.isAuthenticated) {
      return const Center(child: Text('Vui lòng đăng nhập'));
    }

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final schedules = data.schedules;

    if (schedules.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calendar_today, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Chưa có lịch học',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text(
              'Lịch học sẽ được cập nhật bởi giáo viên',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            if (auth.user?.role == 'teacher' || auth.user?.role == 'admin')
              ElevatedButton.icon(
                onPressed: () => _showAddScheduleDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Thêm lịch học'),
              ),
          ],
        ),
      );
    }

    // Group schedules by day
    final schedulesByDay = <String, List<Schedule>>{};
    for (final schedule in schedules) {
      schedulesByDay.putIfAbsent(schedule.dayOfWeek, () => []);
      schedulesByDay[schedule.dayOfWeek]!.add(schedule);
    }

    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final dayNames = {
      'Monday': 'Thứ 2',
      'Tuesday': 'Thứ 3',
      'Wednesday': 'Thứ 4',
      'Thursday': 'Thứ 5',
      'Friday': 'Thứ 6',
      'Saturday': 'Thứ 7',
      'Sunday': 'Chủ Nhật',
    };

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadSchedules,
        child: ListView.builder(
          padding: const EdgeInsets.all(12.0),
          itemCount: days.length,
          itemBuilder: (context, index) {
            final day = days[index];
            final daySchedules = schedulesByDay[day] ?? [];
            daySchedules.sort((a, b) => a.startTime.compareTo(b.startTime));

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Text(
                    '${index + 2 > 7 ? 'CN' : index + 2}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text(
                  dayNames[day] ?? day,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  daySchedules.isEmpty
                      ? 'Không có lịch'
                      : '${daySchedules.length} tiết học',
                ),
                initiallyExpanded: _isToday(day),
                children: daySchedules.isEmpty
                    ? [
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('Chưa có lịch học'),
                        ),
                      ]
                    : daySchedules.map((schedule) {
                        return ListTile(
                          leading: const Icon(Icons.book, color: Colors.blue),
                          title: Text(
                            schedule.subject,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '⏰ ${schedule.startTime} - ${schedule.endTime}',
                              ),
                              Text(
                                '🏫 Phòng ${schedule.room ?? 'Chưa xác định'}',
                              ),
                              Text('📚 Lớp ${schedule.classRoom}'),
                            ],
                          ),
                          isThreeLine: true,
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
                                      _showEditScheduleDialog(
                                        context,
                                        schedule,
                                      );
                                    } else if (value == 'delete') {
                                      _deleteSchedule(schedule);
                                    }
                                  },
                                )
                              : null,
                        );
                      }).toList(),
              ),
            );
          },
        ),
      ),
      floatingActionButton:
          (auth.user?.role == 'teacher' || auth.user?.role == 'admin')
          ? FloatingActionButton(
              onPressed: () => _showAddScheduleDialog(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  bool _isToday(String day) {
    final now = DateTime.now();
    final dayIndex = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ].indexOf(day);
    return now.weekday == dayIndex + 1;
  }

  Future<void> _showAddScheduleDialog(BuildContext context) async {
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
        title: const Text('Thêm lịch học'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Môn học'),
                  validator: (v) => v?.isEmpty == true ? 'Nhập môn học' : null,
                  onSaved: (v) => subject = v ?? '',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Lớp'),
                  validator: (v) => v?.isEmpty == true ? 'Nhập lớp' : null,
                  onSaved: (v) => classRoom = v ?? '',
                ),
                DropdownButtonFormField<String>(
                  value: dayOfWeek,
                  decoration: const InputDecoration(labelText: 'Thứ'),
                  items: const [
                    DropdownMenuItem(value: 'Monday', child: Text('Thứ 2')),
                    DropdownMenuItem(value: 'Tuesday', child: Text('Thứ 3')),
                    DropdownMenuItem(value: 'Wednesday', child: Text('Thứ 4')),
                    DropdownMenuItem(value: 'Thursday', child: Text('Thứ 5')),
                    DropdownMenuItem(value: 'Friday', child: Text('Thứ 6')),
                    DropdownMenuItem(value: 'Saturday', child: Text('Thứ 7')),
                    DropdownMenuItem(value: 'Sunday', child: Text('Chủ Nhật')),
                  ],
                  onChanged: (v) => dayOfWeek = v ?? 'Monday',
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Giờ bắt đầu (HH:mm)',
                  ),
                  initialValue: startTime,
                  onSaved: (v) => startTime = v ?? '08:00',
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Giờ kết thúc (HH:mm)',
                  ),
                  initialValue: endTime,
                  onSaved: (v) => endTime = v ?? '09:00',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Phòng học'),
                  onSaved: (v) => room = v ?? '',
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
                final schedule = Schedule(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  classRoom: classRoom,
                  subject: subject,
                  teacherId: auth.user!.id,
                  dayOfWeek: dayOfWeek,
                  startTime: startTime,
                  endTime: endTime,
                  room: room,
                );
                await data.addSchedule(schedule);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditScheduleDialog(
    BuildContext context,
    Schedule schedule,
  ) async {
    final data = Provider.of<DataProvider>(context, listen: false);

    final formKey = GlobalKey<FormState>();
    String subject = schedule.subject;
    String classRoom = schedule.classRoom;
    String dayOfWeek = schedule.dayOfWeek;
    String startTime = schedule.startTime;
    String endTime = schedule.endTime;
    String room = schedule.room ?? '';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sửa lịch học'),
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
                  decoration: const InputDecoration(labelText: 'Lớp'),
                  initialValue: classRoom,
                  validator: (v) => v?.isEmpty == true ? 'Nhập lớp' : null,
                  onSaved: (v) => classRoom = v ?? '',
                ),
                DropdownButtonFormField<String>(
                  value: dayOfWeek,
                  decoration: const InputDecoration(labelText: 'Thứ'),
                  items: const [
                    DropdownMenuItem(value: 'Monday', child: Text('Thứ 2')),
                    DropdownMenuItem(value: 'Tuesday', child: Text('Thứ 3')),
                    DropdownMenuItem(value: 'Wednesday', child: Text('Thứ 4')),
                    DropdownMenuItem(value: 'Thursday', child: Text('Thứ 5')),
                    DropdownMenuItem(value: 'Friday', child: Text('Thứ 6')),
                    DropdownMenuItem(value: 'Saturday', child: Text('Thứ 7')),
                    DropdownMenuItem(value: 'Sunday', child: Text('Chủ Nhật')),
                  ],
                  onChanged: (v) => dayOfWeek = v ?? 'Monday',
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Giờ bắt đầu (HH:mm)',
                  ),
                  initialValue: startTime,
                  onSaved: (v) => startTime = v ?? '08:00',
                ),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Giờ kết thúc (HH:mm)',
                  ),
                  initialValue: endTime,
                  onSaved: (v) => endTime = v ?? '09:00',
                ),
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Phòng học'),
                  initialValue: room,
                  onSaved: (v) => room = v ?? '',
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
                final updatedSchedule = schedule.copyWith(
                  classRoom: classRoom,
                  subject: subject,
                  dayOfWeek: dayOfWeek,
                  startTime: startTime,
                  endTime: endTime,
                  room: room,
                );
                await data.updateSchedule(updatedSchedule);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteSchedule(Schedule schedule) async {
    final data = Provider.of<DataProvider>(context, listen: false);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa lịch học "${schedule.subject}"?'),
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
      await data.deleteSchedule(schedule.id);
    }
  }
}
