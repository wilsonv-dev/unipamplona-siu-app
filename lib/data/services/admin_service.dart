import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/errors/dio_error_handler.dart';

class AdminService {
  final ApiClient _apiClient;
  AdminService(this._apiClient);

  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final r = await _apiClient.dio.get('/admin/dashboard');
      return r.data['data'];
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<Map<String, dynamic>> getStudents({
    int page = 1,
    String? search,
  }) async {
    try {
      final r = await _apiClient.dio.get(
        '/admin/students',
        queryParameters: {
          'page': page,
          'limit': 20,
          if (search != null) 'search': search,
        },
      );
      return r.data;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<Map<String, dynamic>> getTeachers({
    int page = 1,
    String? search,
  }) async {
    try {
      final r = await _apiClient.dio.get(
        '/admin/teachers',
        queryParameters: {
          'page': page,
          'limit': 20,
          if (search != null) 'search': search,
        },
      );
      return r.data;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getAnnouncements() async {
    try {
      final r = await _apiClient.dio.get('/admin/announcements');
      return r.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<void> createAnnouncement(
    String title,
    String body,
    String priority,
  ) async {
    try {
      await _apiClient.dio.post(
        '/admin/announcements',
        data: {'title': title, 'body': body, 'priority': priority},
      );
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<void> toggleAnnouncement(int id) async {
    try {
      await _apiClient.dio.patch('/admin/announcements/$id');
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<void> toggleUserStatus(int id) async {
    try {
      await _apiClient.dio.patch('/admin/users/$id/toggle');
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<Map<String, dynamic>> getAcademicStats() async {
    try {
      final r = await _apiClient.dio.get('/admin/academic-stats');
      return r.data['data'];
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }
}
