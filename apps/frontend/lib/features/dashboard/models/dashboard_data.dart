class DashboardAssignment {
  final String id;
  final String status;
  final String assignedAt;
  final String? returnedAt;
  final Map<String, dynamic>? employee;
  final Map<String, dynamic>? item;

  const DashboardAssignment({
    required this.id,
    required this.status,
    required this.assignedAt,
    this.returnedAt,
    this.employee,
    this.item,
  });

  factory DashboardAssignment.fromJson(Map<String, dynamic> json) {
    return DashboardAssignment(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      assignedAt: json['assignedAt']?.toString() ?? '',
      returnedAt: json['returnedAt']?.toString(),
      employee: json['employee'] is Map
          ? Map<String, dynamic>.from(json['employee'] as Map)
          : null,
      item: json['item'] is Map
          ? Map<String, dynamic>.from(json['item'] as Map)
          : null,
    );
  }
}

class DashboardActivity {
  final String id;
  final String action;
  final String? description;
  final Map<String, dynamic>? user;
  final String? createdAt;

  const DashboardActivity({
    required this.id,
    required this.action,
    this.description,
    this.user,
    this.createdAt,
  });

  factory DashboardActivity.fromJson(Map<String, dynamic> json) {
    return DashboardActivity(
      id: json['id']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      description: json['description']?.toString(),
      user: json['user'] is Map
          ? Map<String, dynamic>.from(json['user'] as Map)
          : null,
      createdAt: json['createdAt']?.toString(),
    );
  }
}

class EmployeeInventorySummary {
  final String employeeId;
  final String name;
  final int assignedCount;

  const EmployeeInventorySummary({
    required this.employeeId,
    required this.name,
    required this.assignedCount,
  });
}

class DashboardData {
  final int employeeCount;
  final int inventoryCount;
  final int availableCount;
  final int assignedCount;
  final int maintenanceCount;
  final int retiredCount;
  final int lostCount;
  final int activeAssignmentCount;
  final int returnedAssignmentCount;
  final List<DashboardAssignment> recentAssignments;
  final List<DashboardActivity> recentActivities;
  final List<EmployeeInventorySummary> employeeInventory;

  const DashboardData({
    required this.employeeCount,
    required this.inventoryCount,
    required this.availableCount,
    required this.assignedCount,
    required this.maintenanceCount,
    required this.retiredCount,
    required this.lostCount,
    required this.activeAssignmentCount,
    required this.returnedAssignmentCount,
    required this.recentAssignments,
    required this.recentActivities,
    required this.employeeInventory,
  });
}
