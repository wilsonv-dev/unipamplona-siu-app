import '../services/teacher_service.dart';
import '../models/group_student_model.dart';

class TeacherRepository {
  final TeacherService _service;

  TeacherRepository(this._service);

  Future<Map<String, dynamic>> getDashboard() => _service.getDashboard();

  Future<List<dynamic>> getGroups() => _service.getGroups();
  Future<List<dynamic>> getSchedule() => _service.getSchedule();
  // Nos quedamos solo con esta, que tipa correctamente los datos del modelo
  Future<List<GroupStudentModel>> getGroupStudents(int groupId) async {
    final data = await _service.getGroupStudents(groupId);
    return data.map((e) => GroupStudentModel.fromJson(e)).toList();
  }

  Future<List<dynamic>> getAttendance(int groupId, String date) =>
      _service.getAttendance(groupId, date);

  Future<void> saveAttendance(
    int groupId,
    String date,
    List<Map<String, dynamic>> records,
  ) => _service.saveAttendance(groupId, date, records);

  Future<void> upsertGrade(int enrollmentId, Map<String, dynamic> gradeData) =>
      _service.upsertGradeWithData(enrollmentId, gradeData);
}
