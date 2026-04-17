import 'package:dio/dio.dart';

import '../domain/dashboard_data.dart';

class FakeNetworkRepository {
  const FakeNetworkRepository(this._dio);

  final Dio _dio;

  Future<DashboardData> fetchDashboard() async {
    final response = await _dio.get<Map<String, dynamic>>('/dashboard');
    final data = response.data;

    if (response.statusCode != 200 || data == null) {
      throw Exception('Заглушечный сервер вернул некорректный ответ');
    }

    return DashboardData.fromJson(data);
  }
}
