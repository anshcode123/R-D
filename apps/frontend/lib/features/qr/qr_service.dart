import '../../core/network/api_client.dart';
import '../employees/models/employee.dart';

class QrService {
  final ApiClient apiClient;

  const QrService(this.apiClient);

  Future<List<Employee>> employees() async {
    final response = await apiClient.get('/employees');
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];
    return (body['data'] as List)
        .whereType<Map>()
        .map((item) => Employee.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<String> generate(String employeeId) async {
    final response =
        await apiClient.post('/qr/employees/$employeeId/generate');
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid QR response');
    }
    final data = Map<String, dynamic>.from(body['data'] as Map);
    final qrImage = data['qrImage'];
    if (qrImage is! String) {
      throw const FormatException('QR image is missing');
    }
    return qrImage;
  }

  Future<String> getExisting(String employeeId) async {
    final response = await apiClient.get('/qr/employees/$employeeId');
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid QR response');
    }
    final data = Map<String, dynamic>.from(body['data'] as Map);
    final qrImage = data['qrImage'];
    if (qrImage is! String) {
      throw const FormatException('QR image is missing');
    }
    return qrImage;
  }

  Future<Map<String, dynamic>> scan(String token) async {
    final response = await apiClient.post(
      '/qr/scan',
      data: {'token': token.trim()},
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid QR scan response');
    }
    return Map<String, dynamic>.from(body['data'] as Map);
  }
}
