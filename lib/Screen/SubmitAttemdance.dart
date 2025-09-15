import 'package:flutter/material.dart';

class AttendanceResponse {
  final bool success;
  final Message message;
  final Map<String, dynamic>? data;

  AttendanceResponse({required this.success, required this.message, this.data});

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) => AttendanceResponse(
    success: json['success'] as bool,
    message: Message.fromJson(json['message'] as Map<String, dynamic>),
    data: json['data'] as Map<String, dynamic>?,
  );
}

class Message {
  final String message;
  final Summary summary;
  final Details details;

  Message({required this.message, required this.summary, required this.details});

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    message: json['message'] as String,
    summary: Summary.fromJson(json['summary'] as Map<String, dynamic>),
    details: Details.fromJson(json['details'] as Map<String, dynamic>),
  );
}

class Summary {
  final int totalProcessed;
  final int created;
  final int updated;
  final int sessionId;
  final String date;
  final String timetableSlot;

  Summary({
    required this.totalProcessed,
    required this.created,
    required this.updated,
    required this.sessionId,
    required this.date,
    required this.timetableSlot,
  });

  factory Summary.fromJson(Map<String, dynamic> json) => Summary(
    totalProcessed: json['total_processed'] as int,
    created: json['created'] as int,
    updated: json['updated'] as int,
    sessionId: json['session_id'] as int,
    date: json['date'] as String,
    timetableSlot: json['timetable_slot'] as String,
  );
}

class Details {
  final List<dynamic>? createdRecords;
  final List<dynamic>? updatedRecords;

  Details({this.createdRecords, this.updatedRecords});

  factory Details.fromJson(Map<String, dynamic> json) => Details(
    createdRecords: json['created_records'] as List<dynamic>?,
    updatedRecords: json['updated_records'] as List<dynamic>?,
  );
}


class AttendanceResultScreen extends StatelessWidget {
  final AttendanceResponse response;
  const AttendanceResultScreen({Key? key, required this.response}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final summary = response.message.summary;
    return Scaffold(
      appBar: AppBar(title: Text('Attendance Submission Result')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(response.message.message, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('Total processed: ${summary.totalProcessed}'),
            Text('Created: ${summary.created}'),
            Text('Updated: ${summary.updated}'),
            Text('Session ID: ${summary.sessionId}'),
            Text('Date: ${summary.date}'),
            Text('Time Slot: ${summary.timetableSlot}'),
            // Optionally, expand details.createdRecords / updatedRecords...
          ],
        ),
      ),
    );
  }
}
