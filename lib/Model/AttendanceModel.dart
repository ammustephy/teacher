// Root model
class AttendanceModel {
  final bool success;
  final String message;
  final Data data;

  AttendanceModel({required this.success, required this.message, required this.data});

  factory AttendanceModel.fromJson(Map<String, dynamic> json) => AttendanceModel(
    success: json['success'] as bool,
    message: json['message'] as String,
    data: Data.fromJson(json['data'] as Map<String, dynamic>),
  );
}

// Data container holding the list
class Data {
  final List<TimetableSlot> timetableSlots;

  Data({required this.timetableSlots});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    timetableSlots: (json['timetable_slots'] as List<dynamic>)
        .map((e) => TimetableSlot.fromJson(e as Map<String, dynamic>))
        .toList(),
  );
}

// Individual slot entry
class TimetableSlot {
  final int id;
  final String dayName;
  final String timeSlotName;
  final int roomNumber;
  final TeacherDetails teacherDetails;
  final CourseDetails courseDetails;
  final BatchDetails batchDetails;

  TimetableSlot({
    required this.id,
    required this.dayName,
    required this.timeSlotName,
    required this.roomNumber,
    required this.teacherDetails,
    required this.courseDetails,
    required this.batchDetails,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) => TimetableSlot(
    id: json['id'] as int,
    dayName: json['day_name'] as String,
    timeSlotName: json['time_slot_name'] as String,
    roomNumber: json['room_number'] as int,
    teacherDetails: TeacherDetails.fromJson(json['teacher_details'] as Map<String, dynamic>),
    courseDetails: CourseDetails.fromJson(json['course_details'] as Map<String, dynamic>),
    batchDetails: BatchDetails.fromJson(json['batch_details'] as Map<String, dynamic>),
  );
}

class TeacherDetails {
  final int id;
  final String teacherName;
  final String teacherEmail;

  TeacherDetails({required this.id, required this.teacherName, required this.teacherEmail});

  factory TeacherDetails.fromJson(Map<String, dynamic> json) => TeacherDetails(
    id: json['id'] as int,
    teacherName: json['teacher_name'] as String,
    teacherEmail: json['teacher_email'] as String,
  );
}

class CourseDetails {
  final int id;
  final String name;
  final String code;

  CourseDetails({required this.id, required this.name, required this.code});

  factory CourseDetails.fromJson(Map<String, dynamic> json) => CourseDetails(
    id: json['id'] as int,
    name: json['name'] as String,
    code: json['code'] as String,
  );
}

class BatchDetails {
  final int id;

  BatchDetails({required this.id});

  factory BatchDetails.fromJson(Map<String, dynamic> json) => BatchDetails(
    id: json['id'] as int,
  );
}
