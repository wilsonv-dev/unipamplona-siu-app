class GradeModel {
  final int id;
  final String courseName;
  final String courseCode;

  // Nuevos campos de cortes agregados en tu esquema de Prisma
  final double cut1Follow;
  final double cut1Exam;
  final double cut2Follow;
  final double cut2Exam;
  final double cut3Follow;
  final double cut3Exam;

  final double? score; // Sigue siendo tu nota acumulada
  final String? remarks;
  final String period;

  const GradeModel({
    required this.id,
    required this.courseName,
    required this.courseCode,
    required this.cut1Follow,
    required this.cut1Exam,
    required this.cut2Follow,
    required this.cut2Exam,
    required this.cut3Follow,
    required this.cut3Exam,
    this.score,
    this.remarks,
    required this.period,
  });

  factory GradeModel.fromJson(Map<String, dynamic> json) {
    // Tu escudo protector para el ID se queda tal cual
    final int parsedId = json['enrollmentId'] != null
        ? (int.tryParse(json['enrollmentId'].toString()) ?? 0)
        : (json['id'] != null ? (int.tryParse(json['id'].toString()) ?? 0) : 0);

    return GradeModel(
      id: parsedId,
      courseName: json['name'] ?? json['courseName'] ?? 'Sin nombre',
      courseCode: json['code'] ?? json['courseCode'] ?? '',

      // Parseo ultra seguro para los decimales de Prisma en Neon
      cut1Follow: double.tryParse(json['cut1Follow'].toString()) ?? 0.0,
      cut1Exam: double.tryParse(json['cut1Exam'].toString()) ?? 0.0,
      cut2Follow: double.tryParse(json['cut2Follow'].toString()) ?? 0.0,
      cut2Exam: double.tryParse(json['cut2Exam'].toString()) ?? 0.0,
      cut3Follow: double.tryParse(json['cut3Follow'].toString()) ?? 0.0,
      cut3Exam: double.tryParse(json['cut3Exam'].toString()) ?? 0.0,

      score: json['score'] != null
          ? double.tryParse(json['score'].toString())
          : null,

      remarks: json['remarks'] ?? json['status'] ?? '',
      period: json['period'] ?? '2026-I', // Actualizado al periodo actual
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': courseName,
      'code': courseCode,
      'cut1Follow': cut1Follow,
      'cut1Exam': cut1Exam,
      'cut2Follow': cut2Follow,
      'cut2Exam': cut2Exam,
      'cut3Follow': cut3Follow,
      'cut3Exam': cut3Exam,
      'score': score,
      'status': remarks,
      'period': period,
    };
  }
}
