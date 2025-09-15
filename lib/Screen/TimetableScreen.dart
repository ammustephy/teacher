import 'package:flutter/material.dart';

class Timetablescreen extends StatefulWidget {
  const Timetablescreen({super.key});

  @override
  State<Timetablescreen> createState() => _TimetablescreenState();
}

class _TimetablescreenState extends State<Timetablescreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Timetable'),
        backgroundColor: Colors.blue.shade800,
          foregroundColor: Colors.white
      )
    );
  }
}
