// lib/data/models/group_student_model.dart
class GroupStudentModel {
  final int enrollmentId;
  final int id;
  final String code;
  final String firstName;
  final String lastName;
  final double? score;
  final String? remarks;
  final double? cut1Follow;
  final double? cut1Exam;
  final double? cut2Follow;
  final double? cut2Exam;
  final double? cut3Follow;
  final double? cut3Exam;

  const GroupStudentModel({
    required this.enrollmentId,
    required this.id,
    required this.code,
    required this.firstName,
    required this.lastName,
    this.score,
    this.remarks,
    this.cut1Follow,
    this.cut1Exam,
    this.cut2Follow,
    this.cut2Exam,
    this.cut3Follow,
    this.cut3Exam,
  });

  String get fullName => '$firstName $lastName';

  factory GroupStudentModel.fromJson(Map<String, dynamic> json) {
    return GroupStudentModel(
      enrollmentId: json['enrollmentId'],
      id: json['id'],
      code: json['code'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      score: json['score'] != null
          ? double.tryParse(json['score'].toString())
          : null,
      remarks: json['remarks'],
      cut1Follow: _toDouble(json['cut1Follow']),
      cut1Exam: _toDouble(json['cut1Exam']),
      cut2Follow: _toDouble(json['cut2Follow']),
      cut2Exam: _toDouble(json['cut2Exam']),
      cut3Follow: _toDouble(json['cut3Follow']),
      cut3Exam: _toDouble(json['cut3Exam']),
    );
  }

  static double? _toDouble(dynamic val) =>
      val != null ? double.tryParse(val.toString()) : null;
}
