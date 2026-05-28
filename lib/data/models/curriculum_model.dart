class SubjectModel {
  final String code;
  final String name;
  final int credits;
  final int semester;
  final bool isRequired;
  final String status; // 'PENDING', 'CURSING', 'APPROVED', 'FAILED'
  final double? finalGrade;
  final String? prerequisiteCode;

  SubjectModel({
    required this.code,
    required this.name,
    required this.credits,
    required this.semester,
    required this.isRequired,
    required this.status,
    this.finalGrade,
    this.prerequisiteCode,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      credits: json['credits'] ?? 0,
      semester: json['semester'] ?? 1,
      isRequired: json['isRequired'] ?? true,
      status: json['status'] ?? 'PENDING',
      finalGrade: json['finalGrade'] != null
          ? (json['finalGrade'] as num).toDouble()
          : null,
      prerequisiteCode: json['prerequisiteCode'],
    );
  }
}

class SemesterModel {
  final int semesterNumber;
  final List<SubjectModel> subjects;

  SemesterModel({required this.semesterNumber, required this.subjects});

  factory SemesterModel.fromJson(Map<String, dynamic> json) {
    final List<dynamic> subjectsJson = json['subjects'] ?? [];
    return SemesterModel(
      semesterNumber: json['semesterNumber'] ?? 1,
      subjects: subjectsJson.map((s) => SubjectModel.fromJson(s)).toList(),
    );
  }
}
