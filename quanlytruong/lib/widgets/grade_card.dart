import 'package:flutter/material.dart';

class GradeCard extends StatelessWidget {
  final String subject;
  final String grade;

  const GradeCard({Key? key, required this.subject, required this.grade})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(subject),
        trailing: Text(
          grade,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
