import 'package:flutter/material.dart';

class ScheduleItem extends StatelessWidget {
  final String time;
  final String subject;
  final String room;

  const ScheduleItem({
    Key? key,
    required this.time,
    required this.subject,
    this.room = '',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(subject),
        subtitle: Text(time + (room.isNotEmpty ? ' — $room' : '')),
      ),
    );
  }
}
