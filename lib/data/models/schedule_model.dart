class ScheduleModel {
  final int id;
  final String courseName;
  final String courseCode;
  final String dayOfWeek;
  final String startTime;
  final String endTime;
  final String? classroom;
  final String teacherName;

  const ScheduleModel({
    required this.id,
    required this.courseName,
    required this.courseCode,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.classroom,
    required this.teacherName,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    // Escudo para el ID por si viene null o en formato String
    final int parsedId = json['id'] != null
        ? (int.tryParse(json['id'].toString()) ?? 0)
        : 0;

    return ScheduleModel(
      id: parsedId,

      // Tu backend envía el nombre de la materia directamente en 'name' o 'courseName'
      courseName: json['name'] ?? json['courseName'] ?? 'Materia sin nombre',

      // Tu backend envía el código directamente en 'code' o 'courseCode'
      courseCode: json['code'] ?? json['courseCode'] ?? '',

      // Tu backend envía el día mapeado directamente en la llave 'day' (ej: 'LUN', 'MAR')
      dayOfWeek: json['day'] ?? json['dayOfWeek'] ?? '',

      // Formateo seguro para horas de inicio y fin
      startTime: json['startTime'] ?? '00:00',
      endTime: json['endTime'] ?? '00:00',

      // Tu backend envía el salón bajo la llave 'room' o 'classroom'
      classroom: json['room'] ?? json['classroom'] ?? 'Por asignar',

      // Si tu backend no envía profesor en este endpoint, le asignamos un valor por defecto seguro
      teacherName: json['teacherName'] ?? 'Docente por asignar',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseName': courseName,
      'courseCode': courseCode,
      'day': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'room': classroom,
      'teacherName': teacherName,
    };
  }
}
