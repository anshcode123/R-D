import '../../core/network/api_client.dart';

class ReportService {
  final ApiClient apiClient;

  const ReportService(this.apiClient);

  Future<Map<String, dynamic>> inventory() async {
    final response = await apiClient.get('/reports/inventory');
    return _data(response.data);
  }

  Future<Map<String, dynamic>> assignments() async {
    final response = await apiClient.get('/reports/assignments');
    return _data(response.data);
  }

  Future<Map<String, dynamic>> employees() async {
    final response = await apiClient.get('/reports/employees');
    return _data(response.data);
  }

  Future<Map<String, dynamic>> activity({
    String? period,
    int page = 1,
  }) async {
    final response = await apiClient.get(
      '/reports/activity',
      queryParameters: {
        if (period != null && period.isNotEmpty) 'period': period,
        'page': page,
        'limit': 20,
      },
    );
    return _data(response.data);
  }

  Map<String, dynamic> _data(dynamic body) {
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid report response');
    }
    return Map<String, dynamic>.from(body['data'] as Map);
  }
}
