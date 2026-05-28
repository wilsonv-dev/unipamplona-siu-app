class EnrollmentModel {
  final int enrollmentId;
  final String courseCode;
  final String courseName;
  final int credits;
  final String groupCode;
  final String teacherName;
  final String status;

  const EnrollmentModel({
    required this.enrollmentId,
    required this.courseCode,
    required this.courseName,
    required this.credits,
    required this.groupCode,
    required this.teacherName,
    required this.status,
  });

  factory EnrollmentModel.fromJson(Map<String, dynamic> json) {
    return EnrollmentModel(
      enrollmentId: json['enrollmentId'] ?? 0,
      courseCode: json['courseCode'] ?? '',
      courseName: json['courseName'] ?? '',
      credits: json['credits'] ?? 0,
      groupCode: json['groupCode'] ?? 'A',
      teacherName: json['teacherName'] ?? 'Sin asignar',
      status: json['status'] ?? 'ENROLLED',
    );
  }
}
