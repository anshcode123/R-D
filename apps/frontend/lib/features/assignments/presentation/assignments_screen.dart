import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/auth_controller.dart';
import '../../employees/models/employee.dart';
import '../../inventory/models/inventory_item.dart';
import '../assignment_service.dart';
import '../models/assignment.dart';

class AssignmentsScreen extends StatefulWidget {
  final AuthController authController;

  const AssignmentsScreen({
    super.key,
    required this.authController,
  });

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  late final AssignmentService _service;
  List<InventoryAssignment> _assignments = const [];
  String? _statusFilter;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = AssignmentService(widget.authController.apiClient);
    _load();
  }

  bool get _canManage {
    final user = widget.authController.currentUser;
    return user != null && (user.isAdmin || user.isInventoryManager);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final assignments =
          await _service.list(status: _statusFilter);
      if (!mounted) return;
      setState(() {
        _assignments = assignments;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load assignments.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load assignments.';
        _loading = false;
      });
    }
  }

  Future<void> _openAssignDialog() async {
    try {
      final results = await Future.wait([
        _service.employees(),
        _service.availableItems(),
      ]);
      final employees = results[0] as List<Employee>;
      final items = results[1] as List<InventoryItem>;

      if (!mounted) return;
      if (employees.isEmpty || items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              employees.isEmpty
                  ? 'No active employees are available.'
                  : 'No available inventory items are available.',
            ),
          ),
        );
        return;
      }

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _AssignDialog(
          employees: employees,
          items: items,
          onSubmit: (employeeId, itemId, notes) async {
            await _service.assign(
              employeeId: employeeId,
              itemId: itemId,
              notes: notes,
            );
            await _load();
          },
        ),
      );
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            data is Map && data['message'] is String
                ? data['message'] as String
                : 'Unable to prepare assignment.',
          ),
        ),
      );
    }
  }

  Future<void> _openReturnDialog(
    InventoryAssignment assignment,
  ) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ReturnDialog(
        assignment: assignment,
        onSubmit: (notes) async {
          await _service.returnAssignment(
            assignmentId: assignment.id,
            notes: notes,
          );
          await _load();
        },
      ),
    );
  }

  Future<void> _showDetails(InventoryAssignment assignment) async {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assignment details'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Employee: ${assignment.employee?.name ?? '-'}'),
              Text('Inventory: ${assignment.item?.name ?? '-'}'),
              if (assignment.item?.itemCode != null)
                Text('Item code: ${assignment.item!.itemCode}'),
              Text('Status: ${assignment.status}'),
              if (assignment.assignedAt != null)
                Text('Assigned: ${_formatDate(assignment.assignedAt!)}'),
              if (assignment.returnedAt != null)
                Text('Returned: ${_formatDate(assignment.returnedAt!)}'),
              if (assignment.notes?.isNotEmpty == true)
                Text('Notes: ${assignment.notes}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Assignments',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (_canManage)
                FilledButton.icon(
                  onPressed: _openAssignDialog,
                  icon: const Icon(Icons.assignment_add),
                  label: const Text('Assign inventory'),
                ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: 220,
            child: DropdownButtonFormField<String>(
              initialValue: _statusFilter,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem(value: null, child: Text('All')),
                DropdownMenuItem(value: 'ACTIVE', child: Text('Active')),
                DropdownMenuItem(value: 'RETURNED', child: Text('Returned')),
              ],
              onChanged: (value) {
                setState(() => _statusFilter = value);
                _load();
              },
            ),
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
          else if (_assignments.isEmpty)
            const AppCard(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(Icons.assignment_outlined, size: 48),
                    SizedBox(height: 12),
                    Text('No assignments found'),
                  ],
                ),
              ),
            )
          else
            Column(
              children: [
                for (final assignment in _assignments)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  assignment.item?.name ?? 'Inventory item',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${assignment.employee?.name ?? 'Unknown employee'}'
                                  ' · ${assignment.assignedAt == null ? '-' : _formatDate(assignment.assignedAt!)}',
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: assignment.status == 'ACTIVE'
                                  ? AppColors.info.withValues(alpha: 0.12)
                                  : AppColors.success.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              assignment.status,
                              style: TextStyle(
                                color: assignment.status == 'ACTIVE'
                                    ? AppColors.info
                                    : AppColors.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => _showDetails(assignment),
                            child: const Text('Details'),
                          ),
                          if (_canManage &&
                              assignment.status == 'ACTIVE')
                            TextButton(
                              onPressed: () =>
                                  _openReturnDialog(assignment),
                              child: const Text('Return'),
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
  }
}

String _formatDate(String value) {
  if (value.length >= 10) return value.substring(0, 10);
  return value;
}

class _AssignDialog extends StatefulWidget {
  final List<Employee> employees;
  final List<InventoryItem> items;
  final Future<void> Function(
    String employeeId,
    String itemId,
    String? notes,
  ) onSubmit;

  const _AssignDialog({
    required this.employees,
    required this.items,
    required this.onSubmit,
  });

  @override
  State<_AssignDialog> createState() => _AssignDialogState();
}

class _AssignDialogState extends State<_AssignDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  String? _employeeId;
  String? _itemId;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await widget.onSubmit(
        _employeeId!,
        _itemId!,
        _notesController.text,
      );
      if (mounted) Navigator.pop(context);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (!mounted) return;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to assign inventory.';
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to assign inventory.';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Assign inventory'),
      content: SizedBox(
        width: 520,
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
              DropdownButtonFormField<String>(
                initialValue: _employeeId,
                decoration: const InputDecoration(labelText: 'Employee'),
                items: [
                  for (final employee in widget.employees)
                    if (employee.isActive)
                      DropdownMenuItem(
                        value: employee.id,
                        child: Text(
                          '${employee.name} (${employee.employeeCode})',
                        ),
                      ),
                ],
                onChanged: _submitting
                    ? null
                    : (value) => setState(() => _employeeId = value),
                validator: (value) =>
                    value == null ? 'Select an employee' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _itemId,
                decoration:
                    const InputDecoration(labelText: 'Available item'),
                items: [
                  for (final item in widget.items)
                    DropdownMenuItem(
                      value: item.id,
                      child: Text(
                        '${item.name} (${item.itemCode})',
                      ),
                    ),
                ],
                onChanged: _submitting
                    ? null
                    : (value) => setState(() => _itemId = value),
                validator: (value) =>
                    value == null ? 'Select an inventory item' : null,
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: 'Remarks',
                controller: _notesController,
                enabled: !_submitting,
              ),
            ],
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
          child: Text(_submitting ? 'Assigning...' : 'Assign'),
        ),
      ],
    );
  }
}

class _ReturnDialog extends StatefulWidget {
  final InventoryAssignment assignment;
  final Future<void> Function(String? notes) onSubmit;

  const _ReturnDialog({
    required this.assignment,
    required this.onSubmit,
  });

  @override
  State<_ReturnDialog> createState() => _ReturnDialogState();
}

class _ReturnDialogState extends State<_ReturnDialog> {
  final _notesController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await widget.onSubmit(_notesController.text);
      if (mounted) Navigator.pop(context);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (!mounted) return;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to return inventory.';
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to return inventory.';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Return inventory'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Employee: ${widget.assignment.employee?.name ?? '-'}'),
            Text('Inventory: ${widget.assignment.item?.name ?? '-'}'),
            const SizedBox(height: 12),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            AppTextField(
              label: 'Return remarks',
              controller: _notesController,
              enabled: !_submitting,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(_submitting ? 'Returning...' : 'Return'),
        ),
      ],
    );
  }
}
