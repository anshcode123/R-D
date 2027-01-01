import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'models/employee.dart';

class EmployeeService {
  final ApiClient apiClient;

  const EmployeeService(this.apiClient);

  Future<List<Employee>> list({String? search}) async {
    final response = await apiClient.get(
      '/employees',
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );
    return _employees(response);
  }

  Future<Employee> getById(String id) async {
    final response = await apiClient.get('/employees/$id');
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid employee response');
    }
    return Employee.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<Employee> create({
    required String name,
    String? email,
    String? phone,
    String? designation,
  }) async {
    final response = await apiClient.post(
      '/employees',
      data: {
        'name': name.trim(),
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (designation != null && designation.trim().isNotEmpty)
          'designation': designation.trim(),
      },
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid employee response');
    }
    return Employee.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<Employee> update({
    required String id,
    required String name,
    String? email,
    String? phone,
    String? designation,
  }) async {
    final response = await apiClient.put(
      '/employees/$id',
      data: {
        'name': name.trim(),
        'email': email?.trim(),
        'phone': phone?.trim(),
        'designation': designation?.trim(),
      },
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid employee response');
    }
    return Employee.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<void> deactivate(String id) async {
    await apiClient.patch('/employees/$id/deactivate');
  }

  Future<Map<String, dynamic>> getInventory(String id) async {
    final response = await apiClient.get('/employees/$id/inventory');
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid employee inventory response');
    }
    return Map<String, dynamic>.from(body['data'] as Map);
  }

  List<Employee> _employees(Response response) {
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];
    return (body['data'] as List)
        .whereType<Map>()
        .map((item) => Employee.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
