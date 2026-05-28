class AttendanceModel {
  final int enrollmentId;
  final String courseName;
  final String courseCode;
  final int total;
  final int present;
  final int absent;
  final int excused;
  final int? percentage;

  const AttendanceModel({
    required this.enrollmentId,
    required this.courseName,
    required this.courseCode,
    required this.total,
    required this.present,
    required this.absent,
    required this.excused,
    this.percentage,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      enrollmentId: json['enrollmentId'],
      courseName: json['courseName'] ?? '',
      courseCode: json['courseCode'] ?? '',
      total: json['total'] ?? 0,
      present: json['present'] ?? 0,
      absent: json['absent'] ?? 0,
      excused: json['excused'] ?? 0,
      percentage: json['percentage'],
    );
  }
}
