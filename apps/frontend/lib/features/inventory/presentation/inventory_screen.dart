import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/auth_controller.dart';
import '../inventory_service.dart';
import '../models/inventory_item.dart';

class InventoryScreen extends StatefulWidget {
  final AuthController authController;

  const InventoryScreen({
    super.key,
    required this.authController,
  });

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late final InventoryService _service;
  final _searchController = TextEditingController();
  List<InventoryItem> _items = const [];
  List<InventoryCategory> _categories = const [];
  String? _statusFilter;
  String? _categoryFilter;
  bool _loading = true;
  String? _error;

  static const _statuses = [
    'AVAILABLE',
    'ASSIGNED',
    'MAINTENANCE',
    'RETIRED',
    'LOST',
  ];

  @override
  void initState() {
    super.initState();
    _service = InventoryService(widget.authController.apiClient);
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

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        _service.list(
          search: _searchController.text,
          status: _statusFilter,
          categoryId: _categoryFilter,
        ),
        _service.categories(),
      ]);
      if (!mounted) return;
      setState(() {
        _items = results[0] as List<InventoryItem>;
        _categories = results[1] as List<InventoryCategory>;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load inventory.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load inventory.';
        _loading = false;
      });
    }
  }

  Future<void> _openForm({InventoryItem? item}) async {
    if (_categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create a category before adding inventory.'),
        ),
      );
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _InventoryFormDialog(
        item: item,
        categories: _categories,
        onSubmit: (data) async {
          if (item == null) {
            await _service.create(
              name: data['name'] ?? '',
              categoryId: data['categoryId'] ?? '',
              description: data['description'],
              serialNumber: data['serialNumber'],
              brand: data['brand'],
              model: data['model'],
              location: data['location'],
            );
          } else {
            await _service.update(
              id: item.id,
              name: data['name'] ?? '',
              categoryId: data['categoryId'] ?? '',
              description: data['description'],
              serialNumber: data['serialNumber'],
              brand: data['brand'],
              model: data['model'],
              location: data['location'],
            );
          }
          await _load();
        },
      ),
    );
  }

  Future<void> _changeStatus(InventoryItem item) async {
    var selected = item.status;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Update inventory status'),
          content: DropdownButtonFormField<String>(
            initialValue: selected,
            items: [
              for (final status in _statuses)
                DropdownMenuItem(value: status, child: Text(status)),
            ],
            onChanged: (value) {
              if (value != null) {
                setDialogState(() => selected = value);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    try {
      await _service.updateStatus(item.id, selected);
      await _load();
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            data is Map && data['message'] is String
                ? data['message'] as String
                : 'Unable to update inventory status.',
          ),
        ),
      );
    }
  }

  Future<void> _showDetails(InventoryItem item) async {
    try {
      final details = await _service.getById(item.id);
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(details.name),
          content: SizedBox(
            width: 520,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Item code: ${details.itemCode}'),
                Text('Status: ${details.status}'),
                Text('Category: ${details.category?.name ?? '-'}'),
                if (details.serialNumber != null)
                  Text('Serial number: ${details.serialNumber}'),
                if (details.brand != null) Text('Brand: ${details.brand}'),
                if (details.model != null) Text('Model: ${details.model}'),
                if (details.location != null)
                  Text('Location: ${details.location}'),
                if (details.description != null)
                  Text('Description: ${details.description}'),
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
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            data is Map && data['message'] is String
                ? data['message'] as String
                : 'Unable to load inventory details.',
          ),
        ),
      );
    }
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
                      'Inventory',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (_canManage)
                    FilledButton.icon(
                      onPressed: () => _openForm(),
                      icon: const Icon(Icons.add),
                      label: const Text('Add item'),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: isDesktop ? 360 : 260,
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search name, code, serial or brand',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onSubmitted: (_) => _load(),
                    ),
                  ),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<String>(
                      initialValue: _statusFilter,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('All statuses'),
                        ),
                        for (final status in _statuses)
                          DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() => _statusFilter = value);
                        _load();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 180,
                    child: DropdownButtonFormField<String>(
                      initialValue: _categoryFilter,
                      decoration:
                          const InputDecoration(labelText: 'Category'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('All categories'),
                        ),
                        for (final category in _categories)
                          DropdownMenuItem(
                            value: category.id,
                            child: Text(category.name),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() => _categoryFilter = value);
                        _load();
                      },
                    ),
                  ),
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
              else if (_items.isEmpty)
                const AppCard(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 48),
                        SizedBox(height: 12),
                        Text('No inventory items found'),
                      ],
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: isDesktop ? 380 : 260,
                    mainAxisExtent: 210,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${item.itemCode} · ${item.category?.name ?? '-'}',
                          ),
                          if (item.serialNumber != null)
                            Text('SN: ${item.serialNumber}'),
                          const SizedBox(height: 8),
                          Text(
                            item.status,
                            style: TextStyle(
                              color: _statusColor(item.status),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () => _showDetails(item),
                                child: const Text('Details'),
                              ),
                              if (_canManage)
                                TextButton(
                                  onPressed: () => _openForm(item: item),
                                  child: const Text('Edit'),
                                ),
                              if (_canManage)
                                IconButton(
                                  tooltip: 'Change status',
                                  onPressed: () => _changeStatus(item),
                                  icon: const Icon(Icons.swap_horiz),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'AVAILABLE':
        return AppColors.success;
      case 'ASSIGNED':
        return AppColors.warning;
      case 'MAINTENANCE':
        return AppColors.info;
      case 'LOST':
      case 'RETIRED':
        return AppColors.danger;
      default:
        return AppColors.lightSecondaryText;
    }
  }
}

class _InventoryFormDialog extends StatefulWidget {
  final InventoryItem? item;
  final List<InventoryCategory> categories;
  final Future<void> Function(Map<String, String?> data) onSubmit;

  const _InventoryFormDialog({
    required this.categories,
    required this.onSubmit,
    this.item,
  });

  @override
  State<_InventoryFormDialog> createState() => _InventoryFormDialogState();
}

class _InventoryFormDialogState extends State<_InventoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _serialController;
  late final TextEditingController _brandController;
  late final TextEditingController _modelController;
  late final TextEditingController _locationController;
  String? _categoryId;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item?.name);
    _descriptionController =
        TextEditingController(text: widget.item?.description);
    _serialController =
        TextEditingController(text: widget.item?.serialNumber);
    _brandController = TextEditingController(text: widget.item?.brand);
    _modelController = TextEditingController(text: widget.item?.model);
    _locationController =
        TextEditingController(text: widget.item?.location);
    _categoryId = widget.item?.category?.id ??
        (widget.categories.isNotEmpty ? widget.categories.first.id : null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _serialController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_categoryId == null) {
      setState(() => _error = 'Select a category.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await widget.onSubmit({
        'name': _nameController.text,
        'categoryId': _categoryId,
        'description': _descriptionController.text,
        'serialNumber': _serialController.text,
        'brand': _brandController.text,
        'model': _modelController.text,
        'location': _locationController.text,
      });
      if (mounted) Navigator.pop(context);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (!mounted) return;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to save inventory item.';
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to save inventory item.';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Add inventory item' : 'Edit item'),
      content: SizedBox(
        width: 560,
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
                  label: 'Item name',
                  controller: _nameController,
                  enabled: !_submitting,
                  validator: (value) =>
                      value == null || value.trim().isEmpty
                          ? 'Item name is required'
                          : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration:
                      const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final category in widget.categories)
                      DropdownMenuItem(
                        value: category.id,
                        child: Text(category.name),
                      ),
                  ],
                  onChanged: _submitting
                      ? null
                      : (value) => setState(() => _categoryId = value),
                  validator: (value) =>
                      value == null ? 'Category is required' : null,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Serial number',
                  controller: _serialController,
                  enabled: !_submitting,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Brand',
                  controller: _brandController,
                  enabled: !_submitting,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Model',
                  controller: _modelController,
                  enabled: !_submitting,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Location',
                  controller: _locationController,
                  enabled: !_submitting,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Description',
                  controller: _descriptionController,
                  enabled: !_submitting,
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
