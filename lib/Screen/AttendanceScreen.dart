import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teacher/Screen/AddAttendanceScreen.dart';

// Models
class AttendanceModel {
  bool? success;
  String? message;
  Data? data;

  AttendanceModel({this.success, this.message, this.data});

  factory AttendanceModel.fromJson(Map<String, dynamic> json) => AttendanceModel(
    success: json['success'] as bool?,
    message: json['message'] as String?,
    data: json['data'] != null ? Data.fromJson(json['data']) : null,
  );
}

class Data {
  List<TimetableSlot>? timetableSlots;
  String? message;

  Data({this.timetableSlots, this.message});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    timetableSlots: json['timetable_slots'] is List
        ? (json['timetable_slots'] as List)
        .map((e) => TimetableSlot.fromJson(e as Map<String, dynamic>))
        .toList()
        : null,
    message: json['message'] as String?,
  );
}

class TimetableSlot {
  final int? id;
  final String timeSlotName;
  final int? roomNumber;
  final CourseDetails courseDetails;
  final BatchDetails batchDetails;

  TimetableSlot({
    required this.id,
    required this.timeSlotName,
    required this.roomNumber,
    required this.courseDetails,
    required this.batchDetails,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse(rawId.toString());

    final rawRoom = json['room_number'];
    final room = rawRoom is int ? rawRoom : int.tryParse(rawRoom.toString());

    return TimetableSlot(
      id: id,
      timeSlotName: json['time_slot_name'] as String,
      roomNumber: room,
      courseDetails: CourseDetails.fromJson(json['course_details']),
      batchDetails: BatchDetails.fromJson(json['batch_details']),
    );
  }
}

class CourseDetails {
  final String name;
  final String code;

  CourseDetails({required this.name, required this.code});

  factory CourseDetails.fromJson(Map<String, dynamic> json) => CourseDetails(
    name: json['name'] as String,
    code: json['code'] as String,
  );
}

class BatchDetails {
  final int? id;
  BatchDetails({this.id});

  factory BatchDetails.fromJson(Map<String, dynamic> json) {
    final raw = json['id'];
    final id = raw is int ? raw : int.tryParse(raw.toString());
    return BatchDetails(id: id);
  }
}

// Widget Screen
class AttendanceScreen extends StatefulWidget {
  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime? _selectedDate;
  AttendanceModel? _attendanceData;
  bool _loading = false;
  String? _error;

  String get formattedDate =>
      _selectedDate != null ? DateFormat.yMMMd().format(_selectedDate!) : 'Select Date';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _attendanceData = null;
        _error = null;
      });
      await _fetchAttendanceData();
    }
  }

  Future<void> _fetchAttendanceData() async {
    if (_selectedDate == null) return;
    final String dateParameter = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final int dayOfWeek = _selectedDate!.weekday; // 1 = Monday ... 7 = Sunday

    setState(() {
      _loading = true;
      _error = null;
    });

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      setState(() {
        _loading = false;
        _error = 'User not logged in. Token missing.';
      });
      print("Error: User not logged in. Token missing.");
      return;
    }

    final uri = Uri.parse(
      'http://192.168.1.56:8000/pre-exam/api/timetableslotttt/?date=$dateParameter&day_of_week=$dayOfWeek',
    );

    print("Fetching data from: $uri");

    try {
      final resp = await http.get(uri, headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Token $token',
      });

      print('Response status: ${resp.statusCode}');
      print('Response body: ${resp.body}');

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final jsonMap = json.decode(resp.body);
        print('Decoded JSON response: $jsonMap');

        setState(() {
          _attendanceData = AttendanceModel.fromJson(jsonMap);
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
          _error = 'Server error: ${resp.statusCode}';
        });
        print('Server error: ${resp.statusCode} with body ${resp.body}');
      }
    } catch (e, stacktrace) {
      setState(() {
        _loading = false;
        _error = 'Failed to fetch: $e';
      });
      print('Exception caught in _fetchAttendanceData: $e');
      print(stacktrace);
    }
  }

  Widget _buildTimetableList(List<TimetableSlot> slots) {
    return ListView.builder(
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final slot = slots[index];
        return Card(
          margin: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          child: ListTile(
            leading: Text('${index + 1}'),
            title: Text('${slot.courseDetails.name} (${slot.courseDetails.code})'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Time: ${slot.timeSlotName}'),
                Text('Room: ${slot.roomNumber}'),
                Text('Batch: ${slot.batchDetails.id}'),
              ],
            ),
            trailing: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddAttendanceScreen(
                      subjectName: slot.courseDetails.name,
                      courseCode: slot.courseDetails.code,
                      timeSlotName: slot.timeSlotName,
                      roomNumber: slot.roomNumber ?? 0,
                      batchId: slot.batchDetails.id ?? 0,
                    ),
                  ),
                );
              },
              child: Text('Attendance'),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final slots = _attendanceData?.data?.timetableSlots ?? [];
    return Scaffold(
      appBar: AppBar(
        title: Text('Attendance'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Label
                    Row(
                      children: [
                        Icon(Icons.calendar_today_outlined),
                        SizedBox(width: 10,),
                        Text('Select Date',
                          style: TextStyle(
                            fontSize: 16,
                            // fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    // Date display row with icon
                    TextField(
                      readOnly: true,
                      onTap: _pickDate, // triggers your date picker
                      decoration: InputDecoration(
                        hintText: formattedDate, // or any placeholder you need
                        // prefixIcon: Icon(Icons.search),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Text(
                            //   formattedDate,
                            //   style: TextStyle(
                            //     fontSize: 16,
                            //     color: _selectedDate != null ? Colors.black : Colors.grey,
                            //   ),
                            // ),
                            SizedBox(width: 8),
                            Icon(Icons.calendar_today, color: Colors.grey[600]),
                            SizedBox(width: 8),
                          ],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      ),
                    ),
                    SizedBox(height: 20,)
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),
            if (_loading)
              Center(child: CircularProgressIndicator())
            else if (_error != null)
              Center(child: Text(_error!, style: TextStyle(color: Colors.red)))
            else if (_attendanceData?.success != true)
                Center(child: Text(_attendanceData?.message ?? 'No data'))
              else if (slots.isEmpty)
                  Center(child: Text(_attendanceData?.data?.message ?? 'No slots for this date'))
                else
                  Expanded(child: _buildTimetableList(slots)), // Ensure constrain within Column
          ],
        ),
      ),
    );
  }
}
