import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'models/dashboard_data.dart';

class DashboardService {
  final ApiClient apiClient;

  const DashboardService(this.apiClient);

  Future<DashboardData> load() async {
    final responses = await Future.wait([
      apiClient.get('/employees'),
      apiClient.get('/items'),
      apiClient.get('/assignments'),
    ]);

    final employees = _listData(responses[0]);
    final items = _listData(responses[1]);
    final assignments =
        _listData(responses[2]).map(DashboardAssignment.fromJson).toList();

    final statusCounts = <String, int>{};
    for (final item in items) {
      final status = item['status']?.toString() ?? '';
      statusCounts[status] = (statusCounts[status] ?? 0) + 1;
    }

    final activeAssignments =
        assignments.where((assignment) => assignment.status == 'ACTIVE').toList();
    final returnedAssignments =
        assignments.where((assignment) => assignment.status == 'RETURNED').toList();

    final employeeTotals = <String, EmployeeInventorySummary>{};
    for (final assignment in activeAssignments) {
      final employee = assignment.employee;
      final employeeId = employee?['id']?.toString() ?? '';
      if (employeeId.isEmpty) continue;

      final name = employee?['name']?.toString() ?? 'Unknown employee';
      final existing = employeeTotals[employeeId];
      employeeTotals[employeeId] = EmployeeInventorySummary(
        employeeId: employeeId,
        name: name,
        assignedCount: (existing?.assignedCount ?? 0) + 1,
      );
    }

    final employeeInventory = employeeTotals.values.toList()
      ..sort((a, b) => b.assignedCount.compareTo(a.assignedCount));

    var recentActivities = <DashboardActivity>[];
    try {
      final activityResponse =
          await apiClient.get('/activity-logs', queryParameters: {'limit': 5});
      final activityData = activityResponse.data;
      if (activityData is Map && activityData['activities'] is List) {
        recentActivities = (activityData['activities'] as List)
            .whereType<Map>()
            .map(
              (activity) => DashboardActivity.fromJson(
                Map<String, dynamic>.from(activity),
              ),
            )
            .toList();
      }
    } on DioException catch (error) {
      if (error.response?.statusCode != 403) rethrow;
    }

    assignments.sort((a, b) => b.assignedAt.compareTo(a.assignedAt));

    return DashboardData(
      employeeCount: employees.length,
      inventoryCount: items.length,
      availableCount: statusCounts['AVAILABLE'] ?? 0,
      assignedCount: statusCounts['ASSIGNED'] ?? 0,
      maintenanceCount: statusCounts['MAINTENANCE'] ?? 0,
      retiredCount: statusCounts['RETIRED'] ?? 0,
      lostCount: statusCounts['LOST'] ?? 0,
      activeAssignmentCount: activeAssignments.length,
      returnedAssignmentCount: returnedAssignments.length,
      recentAssignments: assignments.take(5).toList(),
      recentActivities: recentActivities,
      employeeInventory: employeeInventory.take(5).toList(),
    );
  }

  List<Map<String, dynamic>> _listData(dynamic response) {
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];

    return (body['data'] as List)
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
