import '../../core/network/api_client.dart';
import '../employees/models/employee.dart';
import '../inventory/models/inventory_item.dart';
import 'models/assignment.dart';

class AssignmentService {
  final ApiClient apiClient;

  const AssignmentService(this.apiClient);

  Future<List<InventoryAssignment>> list({String? status}) async {
    final response = await apiClient.get(
      '/assignments',
      queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];
    return (body['data'] as List)
        .whereType<Map>()
        .map(
          (item) => InventoryAssignment.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<List<Employee>> employees() async {
    final response = await apiClient.get('/employees');
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];
    return (body['data'] as List)
        .whereType<Map>()
        .map((item) => Employee.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<InventoryItem>> availableItems() async {
    final response = await apiClient.get('/items/available');
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];
    return (body['data'] as List)
        .whereType<Map>()
        .map(
          (item) => InventoryItem.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<InventoryAssignment> assign({
    required String employeeId,
    required String itemId,
    String? notes,
  }) async {
    final response = await apiClient.post(
      '/assignments',
      data: {
        'employeeId': employeeId,
        'itemId': itemId,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid assignment response');
    }
    return InventoryAssignment.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<InventoryAssignment> returnAssignment({
    required String assignmentId,
    String? notes,
  }) async {
    final response = await apiClient.patch(
      '/assignments/$assignmentId/return',
      data: {
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid return response');
    }
    return InventoryAssignment.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }
}
