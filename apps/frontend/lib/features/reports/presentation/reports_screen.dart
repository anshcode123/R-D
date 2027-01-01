import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/auth_controller.dart';
import '../report_service.dart';

class ReportsScreen extends StatefulWidget {
  final AuthController authController;

  const ReportsScreen({
    super.key,
    required this.authController,
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late final ReportService _service;
  late final TabController _tabController;
  final Map<int, Map<String, dynamic>> _reports = {};
  bool _loading = true;
  String? _error;
  String _period = 'last30days';
  int _activityPage = 1;

  @override
  void initState() {
    super.initState();
    _service = ReportService(widget.authController.apiClient);
    _tabController = TabController(length: 4, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final inventory = await _service.inventory();
      final assignments = await _service.assignments();
      final employees = await _service.employees();
      final activity =
          await _service.activity(period: _period, page: _activityPage);
      if (!mounted) return;
      setState(() {
        _reports
          ..clear()
          ..[0] = inventory
          ..[1] = assignments
          ..[2] = employees
          ..[3] = activity;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load reports.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load reports.';
        _loading = false;
      });
    }
  }

  Future<void> _loadActivityPage(int page) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final activity =
          await _service.activity(period: _period, page: page);
      if (!mounted) return;
      setState(() {
        _activityPage = page;
        _reports[3] = activity;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load activity report.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reports',
                style:
                    Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
              ),
              const SizedBox(height: 12),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabs: const [
                  Tab(text: 'Inventory'),
                  Tab(text: 'Assignments'),
                  Tab(text: 'Employees'),
                  Tab(text: 'Activity'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: AppCard(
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
                              onPressed: _loadAll,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _ReportScroll(
                          child: _InventoryReport(_reports[0]!),
                        ),
                        _ReportScroll(
                          child: _AssignmentReport(_reports[1]!),
                        ),
                        _ReportScroll(
                          child: _EmployeeReport(_reports[2]!),
                        ),
                        _ReportScroll(
                          child: _ActivityReport(
                            report: _reports[3]!,
                            period: _period,
                            onPeriodChanged: (period) {
                              setState(() => _period = period);
                              _activityPage = 1;
                              _loadActivityPage(1);
                            },
                            onPageChanged: _loadActivityPage,
                          ),
                        ),
                      ],
                    ),
        ),
      ],
    );
  }
}

class _AssignmentReport extends StatelessWidget {
  final Map<String, dynamic> report;

  const _AssignmentReport(this.report);

  @override
  Widget build(BuildContext context) {
    final status = report['assignmentStatus'] is Map
        ? Map<String, dynamic>.from(report['assignmentStatus'] as Map)
        : const <String, dynamic>{};
    final active =
        status['active'] is Map
            ? Map<String, dynamic>.from(status['active'] as Map)
            : const <String, dynamic>{};
    final returned =
        status['returned'] is Map
            ? Map<String, dynamic>.from(status['returned'] as Map)
            : const <String, dynamic>{};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Text(
            'Total assignments: ${report['totalAssignments'] ?? 0}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2,
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Active'),
                  Text(
                    '${active['count'] ?? 0}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text('${active['percentage'] ?? 0}%'),
                ],
              ),
            ),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Returned'),
                  Text(
                    '${returned['count'] ?? 0}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text('${returned['percentage'] ?? 0}%'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Text(
            'Employees with assignments: '
            '${report['employeesWithAssignments'] ?? 0}',
          ),
        ),
      ],
    );
  }
}

class _EmployeeReport extends StatelessWidget {
  final Map<String, dynamic> report;

  const _EmployeeReport(this.report);

  @override
  Widget build(BuildContext context) {
    final employeeReports =
        report['employeeReports'] is List
            ? (report['employeeReports'] as List)
                .whereType<Map>()
                .toList()
            : const <Map>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total employees: ${report['totalEmployees'] ?? 0}'),
              Text(
                'Employees with inventory: '
                '${report['employeesWithInventory'] ?? 0}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (employeeReports.isEmpty)
          const AppCard(child: Text('No employee report data.'))
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Employee')),
                  DataColumn(label: Text('Assignments')),
                  DataColumn(label: Text('Assigned')),
                  DataColumn(label: Text('Returned')),
                  DataColumn(label: Text('Status')),
                ],
                rows: [
                  for (final row in employeeReports)
                    () {
                      final rowData = Map<String, dynamic>.from(row);
                      final employee = rowData['employee'] is Map
                          ? Map<String, dynamic>.from(
                              rowData['employee'] as Map,
                            )
                          : const <String, dynamic>{};
                      final summary = rowData['summary'] is Map
                          ? Map<String, dynamic>.from(
                              rowData['summary'] as Map,
                            )
                          : const <String, dynamic>{};
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(employee['name']?.toString() ?? '-'),
                          ),
                          DataCell(
                            Text('${summary['totalAssignments'] ?? 0}'),
                          ),
                          DataCell(
                            Text('${summary['currentlyAssigned'] ?? 0}'),
                          ),
                          DataCell(
                            Text('${summary['returned'] ?? 0}'),
                          ),
                          DataCell(
                            Text(employee['status']?.toString() ?? '-'),
                          ),
                        ],
                      );
                    }(),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ActivityReport extends StatelessWidget {
  final Map<String, dynamic> report;
  final String period;
  final ValueChanged<String> onPeriodChanged;
  final ValueChanged<int> onPageChanged;

  const _ActivityReport({
    required this.report,
    required this.period,
    required this.onPeriodChanged,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final activities = report['activities'] is List
        ? (report['activities'] as List).whereType<Map>().toList()
        : const <Map>[];
    final pagination = report['pagination'] is Map
        ? Map<String, dynamic>.from(report['pagination'] as Map)
        : const <String, dynamic>{};
    final page = int.tryParse(pagination['page']?.toString() ?? '1') ?? 1;
    final totalPages =
        int.tryParse(pagination['totalPages']?.toString() ?? '1') ?? 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: period,
                  decoration: const InputDecoration(labelText: 'Period'),
                  items: const [
                    DropdownMenuItem(
                      value: 'today',
                      child: Text('Today'),
                    ),
                    DropdownMenuItem(
                      value: 'last7days',
                      child: Text('Last 7 days'),
                    ),
                    DropdownMenuItem(
                      value: 'last30days',
                      child: Text('Last 30 days'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) onPeriodChanged(value);
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Total activities: ${report['totalActivities'] ?? 0}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (activities.isEmpty)
          const AppCard(child: Text('No activity records found.'))
        else
          AppCard(
            child: Column(
              children: [
                for (final activity in activities)
                  () {
                    final data = Map<String, dynamic>.from(activity);
                    final user = data['user'] is Map
                        ? Map<String, dynamic>.from(data['user'] as Map)
                        : const <String, dynamic>{};
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        data['description']?.toString() ??
                            data['action']?.toString() ??
                            'Activity',
                      ),
                      subtitle: Text(
                        '${user['name']?.toString() ?? 'System'}'
                        '${data['createdAt'] == null ? '' : ' · ${data['createdAt'].toString().substring(0, 10)}'}',
                      ),
                    );
                  }(),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              onPressed: page > 1 ? () => onPageChanged(page - 1) : null,
              child: const Text('Previous'),
            ),
            const SizedBox(width: 8),
            Text('Page $page of $totalPages'),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: page < totalPages
                  ? () => onPageChanged(page + 1)
                  : null,
              child: const Text('Next'),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReportScroll extends StatelessWidget {
  final Widget child;

  const _ReportScroll({required this.child});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(28),
      children: [child],
    );
  }
}

class _InventoryReport extends StatelessWidget {
  final Map<String, dynamic> report;

  const _InventoryReport(this.report);

  @override
  Widget build(BuildContext context) {
    final status =
        report['inventoryStatus'] is Map
            ? Map<String, dynamic>.from(report['inventoryStatus'] as Map)
            : const <String, dynamic>{};
    final entries = [
      ('Available', status['available']),
      ('Assigned', status['assigned']),
      ('Maintenance', status['maintenance']),
      ('Lost', status['lost']),
      ('Retired', status['retired']),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Text(
            'Total inventory: ${report['totalItems'] ?? 0}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisExtent: 120,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            final value = entry.$2 is Map
                ? Map<String, dynamic>.from(entry.$2 as Map)
                : const <String, dynamic>{};
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.$1),
                  const SizedBox(height: 6),
                  Text(
                    '${value['count'] ?? 0}',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text('${value['percentage'] ?? 0}%'),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
