import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Model to parse attendance submission response
class AttendanceResponse {
  final bool success;
  final Message message;
  AttendanceResponse({required this.success, required this.message});
  factory AttendanceResponse.fromJson(Map<String, dynamic> json) =>
      AttendanceResponse(
        success: json['success'] as bool,
        message: Message.fromJson(json['message'] as Map<String, dynamic>),
      );
}

class Message {
  final String message;
  Message({required this.message});
  factory Message.fromJson(Map<String, dynamic> json) =>
      Message(message: json['message'] as String);
}

// Main screen
class AddAttendanceScreen extends StatefulWidget {
  final String? subjectName;
  final String? courseCode;
  final String? timeSlotName;
  final int? roomNumber;
  final int? batchId;
  final int? sessionId; // Add this

  AddAttendanceScreen({
    this.subjectName,
    this.courseCode,
    this.timeSlotName,
    this.roomNumber,
    this.batchId,
    this.sessionId,
  });

  @override
  _AddAttendanceScreenState createState() => _AddAttendanceScreenState();
}

class _AddAttendanceScreenState extends State<AddAttendanceScreen> {
  List<Student> students = [];
  Map<String, String> attendance = {};
  late TextEditingController _notesController;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    _fetchStudents();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchStudents() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || widget.batchId == null) {
      setState(() {
        _error = token == null ? 'Missing token' : 'Batch information missing';
        _loading = false;
      });
      return;
    }

    final uri = Uri.parse('http://192.168.1.42:8000/pre-exam/api/dropdowns/students/');
    try {
      final resp = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'batch_id': widget.batchId}),
      );

      if (resp.statusCode == 200) {
        final Map<String, dynamic> jsonMap = json.decode(resp.body);
        final List<dynamic> studentsList = jsonMap['data']?['students'] ?? [];
        final loadedStudents = studentsList.map((e) => Student(
          id: e['id'] as int?,
          name: e['name'] as String? ?? '',
          code: e['candidate_code'] as String? ?? '',
          email: e['email'] as String? ?? '',
        )).toList();

        setState(() {
          students = loadedStudents;
          attendance = {for (var s in students) s.code: 'Present'};
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Server error: ${resp.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch students: $e';
        _loading = false;
      });
    }
  }

  Future<void> _submitAttendance() async {
    final notes = _notesController.text.trim();
    if (attendance.isEmpty || widget.sessionId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Missing session or attendance')));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Token missing')));
      return;
    }

    final uri = Uri.parse(
      'http://192.168.1.56:8000/pre-exam/api/timetableattendance/',
    );

    final payload = {
      'session_id': widget.sessionId,
      'attendance': attendance.entries
          .map((e) => {'student_code': e.key, 'status': e.value})
          .toList(),
      'notes': notes,
    };

    try {
      print('Submitting to $uri');
      print('Payload: ${jsonEncode(payload)}');

      final resp = await http.post(uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(payload));

      // Log status code and full response body
      print('Response status: ${resp.statusCode}');
      print('Response body: ${resp.body}');

      if (resp.statusCode == 200) {
        final respMap = json.decode(resp.body) as Map<String, dynamic>;
        final responseModel = AttendanceResponse.fromJson(respMap);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(responseModel.message.message)));
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: ${resp.statusCode}')));
      }
    } catch (e) {
      print('Submission failed with error: $e');
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Submission failed: $e')));
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mark Attendance'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!, style: TextStyle(color: Colors.red)))
          : Column(
        children: [
          _buildHeader(),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(onPressed: () => setState(() => attendance.updateAll((k, v) => 'Present')), child: Text('Mark All Present')),
              ElevatedButton(onPressed: () => setState(() => attendance.updateAll((k, v) => 'Absent')), child: Text('Mark All Absent')),
            ],
          ),
          SizedBox(height: 12),
          Expanded(
            child: students.isEmpty
                ? Center(child: Text('No students found.'))
                : ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) {
                final s = students[index];
                final currentStatus = attendance[s.code] ?? 'Present';
                return ListTile(
                  leading: Text('${index + 1}.'),
                  title: Text(s.name),
                  subtitle: Text('Code: ${s.code}'),
                  trailing: DropdownButton<String>(
                    value: currentStatus,
                    items: ['Present', 'Absent', 'Late']
                        .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                        .toList(),
                    onChanged: (val) {
                      setState(() {
                        attendance[s.code] = val!;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _notesController,
              maxLines: null,
              decoration: InputDecoration(
                labelText: 'Attendance Notes (optional)',
                hintText: 'Any remarks...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _submitAttendance,
              child: Text('Submit Attendance'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      color: Colors.grey.shade200,
      child: Text(
        'Subject: ${widget.subjectName ?? "-"} (${widget.courseCode ?? "-"})\n'
            'Time: ${widget.timeSlotName ?? "-"}, Room: ${widget.roomNumber ?? "-"}, Batch: ${widget.batchId ?? "-"}',
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class Student {
  final int? id;
  final String name;
  final String code;
  final String email;
  Student({this.id, required this.name, required this.code, required this.email});
}
