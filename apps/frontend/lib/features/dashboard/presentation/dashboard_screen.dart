import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/auth_controller.dart';
import '../../auth/models/auth_user.dart';
import '../../navigation/app_navigation_shell.dart';
import '../dashboard_service.dart';
import '../models/dashboard_data.dart';

class DashboardScreen extends StatefulWidget {
  final AuthController authController;
  final ValueChanged<AppDestination> onNavigate;

  const DashboardScreen({
    super.key,
    required this.authController,
    required this.onNavigate,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardService _service;
  DashboardData? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = DashboardService(widget.authController.apiClient);
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _service.load();
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final response = error.response?.data;
      setState(() {
        _error = response is Map && response['message'] is String
            ? response['message'] as String
            : 'Unable to load dashboard data.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load dashboard data.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          Text(
            'Overview',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'R&D inventory and assignment summary',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(top: 120),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            _DashboardError(
              message: _error!,
              onRetry: _load,
            )
          else if (_data != null)
            _DashboardContent(
              data: _data!,
              authController: widget.authController,
              onNavigate: widget.onNavigate,
            ),
        ],
      ),
    );
  }
}

class _DashboardError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _DashboardError({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            size: 48,
            color: AppColors.danger,
          ),
          const SizedBox(height: 12),
          Text(message),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final DashboardData data;
  final AuthController authController;
  final ValueChanged<AppDestination> onNavigate;

  const _DashboardContent({
    required this.data,
    required this.authController,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final user = authController.currentUser;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: MediaQuery.sizeOf(context).width >= 1200 ? 4 : 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.7,
          children: [
            _StatCard(
              title: 'Total employees',
              value: data.employeeCount,
              icon: Icons.badge_outlined,
              color: AppColors.info,
            ),
            _StatCard(
              title: 'Total inventory',
              value: data.inventoryCount,
              icon: Icons.inventory_2_outlined,
              color: AppColors.primary,
            ),
            _StatCard(
              title: 'Available',
              value: data.availableCount,
              icon: Icons.check_circle_outline,
              color: AppColors.success,
            ),
            _StatCard(
              title: 'Assigned',
              value: data.assignedCount,
              icon: Icons.assignment_ind_outlined,
              color: AppColors.warning,
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: MediaQuery.sizeOf(context).width >= 1200 ? 3 : 1,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 3,
          children: [
            _SmallStatCard(
              title: 'Active assignments',
              value: data.activeAssignmentCount,
              color: AppColors.info,
            ),
            _SmallStatCard(
              title: 'Returned items',
              value: data.returnedAssignmentCount,
              color: AppColors.success,
            ),
            _SmallStatCard(
              title: 'Items not available',
              value: data.maintenanceCount +
                  data.retiredCount +
                  data.lostCount,
              color: AppColors.danger,
            ),
          ],
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1000;
            final left = Expanded(
              child: _InventoryStatusCard(data: data),
            );
            final right = Expanded(
              child: _QuickActions(
                user: user,
                onNavigate: onNavigate,
              ),
            );

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  left,
                  const SizedBox(width: 16),
                  right,
                ],
              );
            }

            return Column(
              children: [
                _InventoryStatusCard(data: data),
                const SizedBox(height: 16),
                _QuickActions(
                  user: user,
                  onNavigate: onNavigate,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1000;
            final assignments =
                Expanded(child: _RecentAssignments(data.recentAssignments));
            final activity =
                Expanded(child: _RecentActivity(data.recentActivities));

            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  assignments,
                  const SizedBox(width: 16),
                  activity,
                ],
              );
            }

            return Column(
              children: [
                _RecentAssignments(data.recentAssignments),
                const SizedBox(height: 16),
                _RecentActivity(data.recentActivities),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        _EmployeeInventorySummary(data.employeeInventory),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallStatCard extends StatelessWidget {
  final String title;
  final int value;
  final Color color;

  const _SmallStatCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 8,
            height: 44,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Text(
            '$value',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _InventoryStatusCard extends StatelessWidget {
  final DashboardData data;

  const _InventoryStatusCard({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final total = data.inventoryCount == 0 ? 1 : data.inventoryCount;
    final statuses = [
      ('Available', data.availableCount, AppColors.success),
      ('Assigned', data.assignedCount, AppColors.warning),
      ('Maintenance', data.maintenanceCount, AppColors.info),
      ('Retired', data.retiredCount, AppColors.lightSecondaryText),
      ('Lost', data.lostCount, AppColors.danger),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Inventory status',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 18),
          for (final status in statuses) ...[
            Row(
              children: [
                Expanded(
                  child: Text(status.$1),
                ),
                Text(
                  '${status.$2}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                minHeight: 8,
                value: status.$2 / total,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                color: status.$3,
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final AuthUser? user;
  final ValueChanged<AppDestination> onNavigate;

  const _QuickActions({
    required this.user,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final canManage = user != null &&
        (user!.isAdmin || user!.isInventoryManager);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick actions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 14),
          if (canManage)
            _ActionTile(
              icon: Icons.assignment_add,
              label: 'Assignments',
              subtitle: 'Assign or return inventory',
              onTap: () => onNavigate(AppDestination.assignments),
            ),
          _ActionTile(
            icon: Icons.people_outline,
            label: 'Employees',
            subtitle: 'View employee inventory',
            onTap: () => onNavigate(AppDestination.employees),
          ),
          _ActionTile(
            icon: Icons.qr_code_scanner,
            label: 'QR Scanner',
            subtitle: 'Identify employee inventory',
            onTap: () => onNavigate(AppDestination.qrScanner),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(label),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _RecentAssignments extends StatelessWidget {
  final List<DashboardAssignment> assignments;

  const _RecentAssignments(this.assignments);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent assignments',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          if (assignments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('No assignments have been recorded.'),
            )
          else
            for (final assignment in assignments)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  child: Icon(Icons.assignment_outlined, size: 20),
                ),
                title: Text(
                  assignment.item?['name']?.toString() ??
                      'Inventory item',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${assignment.employee?['name']?.toString() ?? 'Unknown employee'}'
                  ' · ${_formatDate(assignment.assignedAt)}',
                ),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  final List<DashboardActivity> activities;

  const _RecentActivity(this.activities);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent activity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          if (activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('No recent activity is available.'),
            )
          else
            for (final activity in activities)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  child: Icon(Icons.history, size: 20),
                ),
                title: Text(
                  activity.description ?? activity.action,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${activity.user?['name']?.toString() ?? 'System'}'
                  '${activity.createdAt == null ? '' : ' · ${_formatDate(activity.createdAt!)}'}',
                ),
              ),
        ],
      ),
    );
  }
}

class _EmployeeInventorySummary extends StatelessWidget {
  final List<EmployeeInventorySummary> employees;

  const _EmployeeInventorySummary(this.employees);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Employee inventory summary',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          if (employees.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('No active employee assignments.'),
            )
          else
            for (final employee in employees)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  child: Text(employee.name.isNotEmpty ? employee.name[0] : '?'),
                ),
                title: Text(employee.name),
                trailing: Text(
                  '${employee.assignedCount} item${employee.assignedCount == 1 ? '' : 's'}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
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
