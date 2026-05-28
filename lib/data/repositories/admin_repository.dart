import '../models/user_model.dart';
import '../models/announcement_model.dart';
import '../services/admin_service.dart';

class AdminRepository {
  final AdminService _service;
  AdminRepository(this._service);

  Future<Map<String, dynamic>> getDashboard() => _service.getDashboard();

  Future<List<UserModel>> getStudents({int page = 1, String? search}) async {
    final data = await _service.getStudents(page: page, search: search);
    final list = data['data'] as List? ?? [];
    return list.map((e) => UserModel.fromJson(e)).toList();
  }

  Future<List<UserModel>> getTeachers({int page = 1, String? search}) async {
    final data = await _service.getTeachers(page: page, search: search);
    final list = data['data'] as List? ?? [];
    return list.map((e) => UserModel.fromJson(e)).toList();
  }

  Future<List<AnnouncementModel>> getAnnouncements() async {
    final data = await _service.getAnnouncements();
    return data.map((e) => AnnouncementModel.fromJson(e)).toList();
  }

  Future<void> createAnnouncement(String title, String body, String priority) =>
      _service.createAnnouncement(title, body, priority);

  Future<void> toggleAnnouncement(int id) => _service.toggleAnnouncement(id);
  Future<Map<String, dynamic>> getAcademicStats() =>
      _service.getAcademicStats();

  Future<void> toggleUserStatus(int id) => _service.toggleUserStatus(id);
}
