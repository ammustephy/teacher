import 'package:flutter/material.dart';

class MarkScreen extends StatefulWidget {
  const MarkScreen({super.key});

  @override
  State<MarkScreen> createState() => _MarkScreenState();
}

class _MarkScreenState extends State<MarkScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('Add Marks'),
          backgroundColor: Colors.blue.shade800,
            foregroundColor: Colors.white
        )
    );
  }
}
