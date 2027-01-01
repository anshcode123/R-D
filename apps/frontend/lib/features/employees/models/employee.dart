class EmployeeDepartment {
  final String id;
  final String name;

  const EmployeeDepartment({
    required this.id,
    required this.name,
  });

  factory EmployeeDepartment.fromJson(Map<String, dynamic> json) {
    return EmployeeDepartment(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

class Employee {
  final String id;
  final String employeeCode;
  final String name;
  final String? email;
  final String? phone;
  final String? designation;
  final String status;
  final EmployeeDepartment? department;

  const Employee({
    required this.id,
    required this.employeeCode,
    required this.name,
    required this.status,
    this.email,
    this.phone,
    this.designation,
    this.department,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id']?.toString() ?? '',
      employeeCode: json['employeeCode']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString(),
      phone: json['phone']?.toString(),
      designation: json['designation']?.toString(),
      status: json['status']?.toString() ?? '',
      department: json['department'] is Map
          ? EmployeeDepartment.fromJson(
              Map<String, dynamic>.from(json['department'] as Map),
            )
          : null,
    );
  }

  bool get isActive => status == 'ACTIVE';
}
