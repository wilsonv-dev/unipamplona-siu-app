import 'package:unipamplona_siu/data/models/attendance_model.dart';
import '../models/grade_model.dart';
import '../models/schedule_model.dart';
import '../services/student_service.dart';
import '../models/enrollment_model.dart';
import '../models/curriculum_model.dart'; // ← agrega este import arriba

class StudentRepository {
  final StudentService _service;
  StudentRepository(this._service);

  Future<Map<String, dynamic>> getDashboard() => _service.getDashboard();

  Future<List<GradeModel>> getGrades() async {
    final data = await _service.getGrades();
    return data.map((e) => GradeModel.fromJson(e)).toList();
  }

  Future<List<ScheduleModel>> getSchedule() async {
    final data = await _service.getSchedule();
    return data.map((e) => ScheduleModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>> getProfile() => _service.getProfile();

  Future<List<dynamic>> getAnnouncements() => _service.getAnnouncements();

  Future<List<AttendanceModel>> getAttendance() async {
    final data = await _service.getAttendance();
    return data.map((e) => AttendanceModel.fromJson(e)).toList();
  }

  Future<List<EnrollmentModel>> getEnrollments() async {
    final data = await _service.getEnrollments();
    return data.map((e) => EnrollmentModel.fromJson(e)).toList();
  }

  Future<List<SemesterModel>> getCurriculum() async {
    final response = await _service.getCurriculum();
    return response;
  }
}
