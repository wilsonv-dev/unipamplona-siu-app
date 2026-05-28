import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/errors/dio_error_handler.dart';

class TeacherService {
  final ApiClient _apiClient;
  TeacherService(this._apiClient);

  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await _apiClient.dio.get('/teacher/dashboard');
      return response.data['data'];
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getGroups() async {
    try {
      final response = await _apiClient.dio.get('/teacher/groups');
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<void> upsertGrade(int gradeId, double score, String? remarks) async {
    try {
      await _apiClient.dio.patch(
        '/teacher/grades/$gradeId',
        data: {'score': score, 'remarks': remarks},
      );
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getGroupStudents(int groupId) async {
    try {
      final response = await _apiClient.dio.get(
        '/teacher/groups/$groupId/students',
      );
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getAttendance(int groupId, String date) async {
    try {
      final response = await _apiClient.dio.get(
        '/teacher/groups/$groupId/attendance',
        queryParameters: {'date': date},
      );
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<void> saveAttendance(
    int groupId,
    String date,
    List<Map<String, dynamic>> records,
  ) async {
    try {
      await _apiClient.dio.post(
        '/teacher/groups/$groupId/attendance',
        data: {'date': date, 'records': records},
      );
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<void> upsertGradeWithData(
    int enrollmentId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _apiClient.dio.patch('/teacher/grades/$enrollmentId', data: data);
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getSchedule() async {
    try {
      final response = await _apiClient.dio.get('/teacher/schedule');
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }
}
