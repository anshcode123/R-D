import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/auth_controller.dart';
import '../employee_service.dart';
import '../models/employee.dart';

class EmployeesScreen extends StatefulWidget {
  final AuthController authController;

  const EmployeesScreen({
    super.key,
    required this.authController,
  });

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  late final EmployeeService _service;
  final _searchController = TextEditingController();
  List<Employee> _employees = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = EmployeeService(widget.authController.apiClient);
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _canManage {
    final user = widget.authController.currentUser;
    return user != null && (user.isAdmin || user.isInventoryManager);
  }

  bool get _canDeactivate =>
      widget.authController.currentUser?.isAdmin ?? false;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final employees = await _service.list(search: _searchController.text);
      if (!mounted) return;
      setState(() {
        _employees = employees;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load employees.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load employees.';
        _loading = false;
      });
    }
  }

  Future<void> _openForm({Employee? employee}) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _EmployeeFormDialog(
        employee: employee,
        onSubmit: (data) async {
          if (employee == null) {
            await _service.create(
              name: data['name'] ?? '',
              email: data['email'],
              phone: data['phone'],
              designation: data['designation'],
            );
          } else {
            await _service.update(
              id: employee.id,
              name: data['name'] ?? '',
              email: data['email'],
              phone: data['phone'],
              designation: data['designation'],
            );
          }
          await _load();
        },
      ),
    );
  }

  Future<void> _confirmDeactivate(Employee employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deactivate employee'),
        content: Text(
          'Deactivate ${employee.name}? This will remove the employee from active listings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _service.deactivate(employee.id);
      await _load();
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            data is Map && data['message'] is String
                ? data['message'] as String
                : 'Unable to deactivate employee.',
          ),
        ),
      );
    }
  }

  Future<void> _showDetails(Employee employee) async {
    showDialog<void>(
      context: context,
      builder: (context) => _EmployeeDetailsDialog(
        employee: employee,
        service: _service,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            padding: const EdgeInsets.all(28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Employees',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                  ),
                  if (_canManage)
                    FilledButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.person_add_alt),
                      label: const Text('Add employee'),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search name or employee identifier',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onSubmitted: (_) => _load(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton.filled(
                    tooltip: 'Search',
                    onPressed: _load,
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                AppCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: AppColors.danger,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(_error!),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _load,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else if (_employees.isEmpty)
                const AppCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Icon(Icons.people_outline, size: 48),
                        SizedBox(height: 12),
                        Text('No employees found'),
                      ],
                    ),
                  ),
                )
              else if (isDesktop)
                AppCard(
                  padding: EdgeInsets.zero,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Employee')),
                        DataColumn(label: Text('Identifier')),
                        DataColumn(label: Text('Department')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: [
                        for (final employee in _employees)
                          DataRow(
                            cells: [
                              DataCell(
                                Text(employee.name),
                                onTap: () => _showDetails(employee),
                              ),
                              DataCell(Text(employee.employeeCode)),
                              DataCell(
                                Text(employee.department?.name ?? 'R&D'),
                              ),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: employee.isActive
                                        ? AppColors.success
                                            .withValues(alpha: 0.12)
                                        : AppColors.danger
                                            .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(employee.status),
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'View details',
                                      onPressed: () =>
                                          _showDetails(employee),
                                      icon: const Icon(Icons.visibility_outlined),
                                    ),
                                    if (_canManage)
                                      IconButton(
                                        tooltip: 'Edit',
                                        onPressed: () =>
                                            _openForm(employee: employee),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                    if (_canDeactivate)
                                      IconButton(
                                        tooltip: 'Deactivate',
                                        onPressed: employee.isActive
                                            ? () =>
                                                _confirmDeactivate(employee)
                                            : null,
                                        icon: const Icon(
                                          Icons.person_off_outlined,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    for (final employee in _employees)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                employee.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${employee.employeeCode} · ${employee.department?.name ?? 'R&D'}',
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  TextButton(
                                    onPressed: () =>
                                        _showDetails(employee),
                                    child: const Text('Details'),
                                  ),
                                  if (_canManage)
                                    TextButton(
                                      onPressed: () =>
                                          _openForm(employee: employee),
                                      child: const Text('Edit'),
                                    ),
                                  if (_canDeactivate && employee.isActive)
                                    TextButton(
                                      onPressed: () =>
                                          _confirmDeactivate(employee),
                                      child: const Text('Deactivate'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _EmployeeFormDialog extends StatefulWidget {
  final Employee? employee;
  final Future<void> Function(Map<String, String?> data) onSubmit;

  const _EmployeeFormDialog({
    required this.onSubmit,
    this.employee,
  });

  @override
  State<_EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<_EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _designationController;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.employee?.name);
    _emailController =
        TextEditingController(text: widget.employee?.email);
    _phoneController =
        TextEditingController(text: widget.employee?.phone);
    _designationController =
        TextEditingController(text: widget.employee?.designation);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _designationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await widget.onSubmit({
        'name': _nameController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'designation': _designationController.text,
      });
      if (mounted) Navigator.pop(context);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (!mounted) return;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to save employee.';
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to save employee.';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.employee == null ? 'Add employee' : 'Edit employee',
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ),
                AppTextField(
                  label: 'Name',
                  controller: _nameController,
                  prefixIcon: Icons.person_outline,
                  enabled: !_submitting,
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Name is required'
                          : null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Email',
                  controller: _emailController,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  enabled: !_submitting,
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return null;
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(email)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Phone',
                  controller: _phoneController,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  enabled: !_submitting,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Designation',
                  controller: _designationController,
                  prefixIcon: Icons.work_outline,
                  enabled: !_submitting,
                ),
                const SizedBox(height: 12),
                const AppTextField(
                  label: 'Department',
                  hint: 'R&D',
                  prefixIcon: Icons.account_tree_outlined,
                  enabled: false,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(_submitting ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}

class _EmployeeDetailsDialog extends StatefulWidget {
  final Employee employee;
  final EmployeeService service;

  const _EmployeeDetailsDialog({
    required this.employee,
    required this.service,
  });

  @override
  State<_EmployeeDetailsDialog> createState() =>
      _EmployeeDetailsDialogState();
}

class _EmployeeDetailsDialogState extends State<_EmployeeDetailsDialog> {
  Map<String, dynamic>? _inventory;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final inventory =
          await widget.service.getInventory(widget.employee.id);
      if (!mounted) return;
      setState(() {
        _inventory = inventory;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load assigned inventory.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load assigned inventory.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentInventory = _inventory?['currentInventory'];
    final currentItems = currentInventory is List
        ? currentInventory.whereType<Map>().toList()
        : const <Map>[];

    return AlertDialog(
      title: Text(widget.employee.name),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Employee ID: ${widget.employee.employeeCode}'),
              if (widget.employee.email != null)
                Text('Email: ${widget.employee.email}'),
              if (widget.employee.phone != null)
                Text('Phone: ${widget.employee.phone}'),
              if (widget.employee.designation != null)
                Text('Designation: ${widget.employee.designation}'),
              Text(
                'Department: ${widget.employee.department?.name ?? 'R&D'}',
              ),
              const SizedBox(height: 20),
              Text(
                'Assigned inventory',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 8),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                Text(_error!)
              else if (currentItems.isEmpty)
                const Text('No inventory is currently assigned.')
              else
                for (final assignment in currentItems)
                  _AssignedItemTile(
                    assignment: Map<String, dynamic>.from(assignment),
                  ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _AssignedItemTile extends StatelessWidget {
  final Map<String, dynamic> assignment;

  const _AssignedItemTile({
    required this.assignment,
  });

  @override
  Widget build(BuildContext context) {
    final item = assignment['item'] is Map
        ? Map<String, dynamic>.from(assignment['item'] as Map)
        : const <String, dynamic>{};

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        child: Icon(Icons.inventory_2_outlined, size: 20),
      ),
      title: Text(item['name']?.toString() ?? 'Inventory item'),
      subtitle: Text(
        '${item['itemCode']?.toString() ?? ''}'
        '${item['serialNumber'] == null ? '' : ' · ${item['serialNumber']}'}',
      ),
    );
  }
}
