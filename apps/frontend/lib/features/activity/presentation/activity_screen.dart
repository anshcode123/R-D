import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/auth_controller.dart';
import '../activity_service.dart';

class ActivityScreen extends StatefulWidget {
  final AuthController authController;

  const ActivityScreen({
    super.key,
    required this.authController,
  });

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  late final ActivityService _service;
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _activities = const [];
  Map<String, dynamic> _pagination = const {};
  String? _period;
  int _page = 1;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = ActivityService(widget.authController.apiClient);
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({int page = 1}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final body = _period == null
          ? await _service.list(page: page)
          : await _service.report(period: _period!, page: page);
      var activities = body['activities'] is List
          ? (body['activities'] as List)
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList()
          : <Map<String, dynamic>>[];

      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        activities = activities.where((activity) {
          final action =
              activity['action']?.toString().toLowerCase() ?? '';
          final description =
              activity['description']?.toString().toLowerCase() ?? '';
          final entityType =
              activity['entityType']?.toString().toLowerCase() ?? '';
          return action.contains(query) ||
              description.contains(query) ||
              entityType.contains(query);
        }).toList();
      }

      if (!mounted) return;
      setState(() {
        _activities = activities;
        _pagination = body['pagination'] is Map
            ? Map<String, dynamic>.from(body['pagination'] as Map)
            : const {};
        _page = page;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load activity logs.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load activity logs.';
        _loading = false;
      });
    }
  }

  Future<void> _showDetails(Map<String, dynamic> activity) async {
    final user = activity['user'] is Map
        ? Map<String, dynamic>.from(activity['user'] as Map)
        : const <String, dynamic>{};
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(activity['action']?.toString() ?? 'Activity'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (activity['description'] != null)
                Text(activity['description'].toString()),
              if (activity['entityType'] != null)
                Text('Entity: ${activity['entityType']}'),
              if (activity['entityId'] != null)
                Text('Entity ID: ${activity['entityId']}'),
              Text('User: ${user['name']?.toString() ?? 'Unknown'}'),
              if (activity['createdAt'] != null)
                Text('Created: ${activity['createdAt']}'),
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
    final totalPages =
        int.tryParse(_pagination['totalPages']?.toString() ?? '1') ?? 1;

    return RefreshIndicator(
      onRefresh: () => _load(page: _page),
      child: ListView(
        padding: const EdgeInsets.all(28),
        children: [
          Text(
            'Activity Logs',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 320,
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search action or description',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (_) => _load(page: 1),
                ),
              ),
              SizedBox(
                width: 180,
                child: DropdownButtonFormField<String>(
                  initialValue: _period,
                  decoration: const InputDecoration(labelText: 'Period'),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('All time')),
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
                    setState(() => _period = value);
                    _load(page: 1);
                  },
                ),
              ),
              IconButton.filled(
                tooltip: 'Search',
                onPressed: () => _load(page: 1),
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
                    onPressed: () => _load(page: _page),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (_activities.isEmpty)
            const AppCard(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(Icons.history, size: 48),
                    SizedBox(height: 12),
                    Text('No activity records found'),
                  ],
                ),
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final activity in _activities)
                    ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.history, size: 20),
                      ),
                      title: Text(
                        activity['description']?.toString() ??
                            activity['action']?.toString() ??
                            'Activity',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${activity['action']?.toString() ?? '-'}'
                        '${activity['createdAt'] == null ? '' : ' · ${activity['createdAt'].toString().substring(0, 10)}'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showDetails(activity),
                    ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: _page > 1
                              ? () => _load(page: _page - 1)
                              : null,
                          child: const Text('Previous'),
                        ),
                        const SizedBox(width: 8),
                        Text('Page $_page of $totalPages'),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _page < totalPages
                              ? () => _load(page: _page + 1)
                              : null,
                          child: const Text('Next'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
