import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/errors/dio_error_handler.dart';
import '../models/curriculum_model.dart';

class StudentService {
  final ApiClient _apiClient;
  StudentService(this._apiClient);

  Future<Map<String, dynamic>> getDashboard() async {
    try {
      final response = await _apiClient.dio.get('/student/dashboard');
      return response.data['data'];
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getGrades() async {
    try {
      final response = await _apiClient.dio.get('/student/grades');
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getSchedule() async {
    try {
      final response = await _apiClient.dio.get('/student/schedule');
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _apiClient.dio.get('/student/profile');
      return response.data['data'];
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getAnnouncements() async {
    try {
      final response = await _apiClient.dio.get('/student/announcements');
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getAttendance() async {
    try {
      final response = await _apiClient.dio.get('/student/attendance');
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<dynamic>> getEnrollments() async {
    try {
      final response = await _apiClient.dio.get('/student/enrollments');
      return response.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }

  Future<List<SemesterModel>> getCurriculum() async {
    try {
      final response = await _apiClient.dio.get('/student/curriculum');
      final List data = response.data['data'];
      return data.map((e) => SemesterModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Exception(handleDioError(e));
    }
  }
}
