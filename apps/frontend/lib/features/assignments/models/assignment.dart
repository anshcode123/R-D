class AssignmentEmployee {
  final String id;
  final String name;
  final String? employeeCode;

  const AssignmentEmployee({
    required this.id,
    required this.name,
    this.employeeCode,
  });

  factory AssignmentEmployee.fromJson(Map<String, dynamic> json) {
    return AssignmentEmployee(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown employee',
      employeeCode: json['employeeCode']?.toString(),
    );
  }
}

class AssignmentItem {
  final String id;
  final String name;
  final String? itemCode;
  final String? serialNumber;

  const AssignmentItem({
    required this.id,
    required this.name,
    this.itemCode,
    this.serialNumber,
  });

  factory AssignmentItem.fromJson(Map<String, dynamic> json) {
    return AssignmentItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown item',
      itemCode: json['itemCode']?.toString(),
      serialNumber: json['serialNumber']?.toString(),
    );
  }
}

class InventoryAssignment {
  final String id;
  final String status;
  final String? assignedAt;
  final String? returnedAt;
  final String? notes;
  final AssignmentEmployee? employee;
  final AssignmentItem? item;

  const InventoryAssignment({
    required this.id,
    required this.status,
    this.assignedAt,
    this.returnedAt,
    this.notes,
    this.employee,
    this.item,
  });

  factory InventoryAssignment.fromJson(Map<String, dynamic> json) {
    return InventoryAssignment(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      assignedAt: json['assignedAt']?.toString(),
      returnedAt: json['returnedAt']?.toString(),
      notes: json['notes']?.toString(),
      employee: json['employee'] is Map
          ? AssignmentEmployee.fromJson(
              Map<String, dynamic>.from(json['employee'] as Map),
            )
          : null,
      item: json['item'] is Map
          ? AssignmentItem.fromJson(
              Map<String, dynamic>.from(json['item'] as Map),
            )
          : null,
    );
  }
}
