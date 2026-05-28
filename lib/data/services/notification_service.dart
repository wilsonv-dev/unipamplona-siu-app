import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';

class NotificationService {
  final ApiClient _apiClient;
  NotificationService(this._apiClient);

  Future<List<dynamic>> getNotifications() async {
    try {
      final r = await _apiClient.dio.get('/notifications');
      return r.data['data'] as List;
    } on DioException catch (e) {
      throw Exception(e.response?.data?['error'] ?? 'Error');
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final r = await _apiClient.dio.get('/notifications/unread-count');
      return r.data['data']['count'] ?? 0;
    } on DioException catch (e) {
      throw Exception(e.response?.data?['error'] ?? 'Error');
    }
  }

  Future<void> markRead(int id) async {
    try {
      await _apiClient.dio.patch('/notifications/$id/read');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['error'] ?? 'Error');
    }
  }

  Future<void> markAllRead() async {
    try {
      await _apiClient.dio.patch('/notifications/read-all');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['error'] ?? 'Error');
    }
  }
}
