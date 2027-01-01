import '../../core/network/api_client.dart';

class ActivityService {
  final ApiClient apiClient;

  const ActivityService(this.apiClient);

  Future<Map<String, dynamic>> list({
    String? action,
    String? entityType,
    int page = 1,
  }) async {
    final response = await apiClient.get(
      '/activity-logs',
      queryParameters: {
        if (action != null && action.isNotEmpty) 'action': action,
        if (entityType != null && entityType.isNotEmpty)
          'entityType': entityType,
        'page': page,
        'limit': 20,
      },
    );
    return _body(response.data);
  }

  Future<Map<String, dynamic>> report({
    required String period,
    int page = 1,
  }) async {
    final response = await apiClient.get(
      '/reports/activity',
      queryParameters: {
        'period': period,
        'page': page,
        'limit': 20,
      },
    );
    return _body(response.data);
  }

  Map<String, dynamic> _body(dynamic body) {
    if (body is! Map) {
      throw const FormatException('Invalid activity response');
    }
    return Map<String, dynamic>.from(body);
  }
}
