import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/auth_controller.dart';
import '../category_service.dart';
import '../models/category.dart';

class CategoriesScreen extends StatefulWidget {
  final AuthController authController;

  const CategoriesScreen({
    super.key,
    required this.authController,
  });

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late final CategoryService _service;
  final _searchController = TextEditingController();
  List<InventoryCategoryModel> _categories = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _service = CategoryService(widget.authController.apiClient);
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

  bool get _canDelete =>
      widget.authController.currentUser?.isAdmin ?? false;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final categories =
          await _service.list(search: _searchController.text);
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _loading = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to load categories.';
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load categories.';
        _loading = false;
      });
    }
  }

  Future<void> _openForm({InventoryCategoryModel? category}) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _CategoryFormDialog(
        category: category,
        onSubmit: (data) async {
          if (category == null) {
            await _service.create(
              name: data['name'] ?? '',
              description: data['description'],
            );
          } else {
            await _service.update(
              id: category.id,
              name: data['name'] ?? '',
              description: data['description'],
            );
          }
          await _load();
        },
      ),
    );
  }

  Future<void> _confirmDelete(InventoryCategoryModel category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete category'),
        content: Text(
          'Delete ${category.name}? '
          '${category.itemCount > 0 ? 'This category currently contains ${category.itemCount} inventory item(s).' : 'This category is empty.'}',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _service.delete(category.id);
      await _load();
    } on DioException catch (error) {
      if (!mounted) return;
      final data = error.response?.data;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            data is Map && data['message'] is String
                ? data['message'] as String
                : 'Unable to delete category.',
          ),
        ),
      );
    }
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
                  'Categories',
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
                  label: const Text('Add category'),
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
                    hintText: 'Search categories',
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
          else if (_categories.isEmpty)
            const AppCard(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(Icons.category_outlined, size: 48),
                    SizedBox(height: 12),
                    Text('No categories found'),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 360,
                mainAxisExtent: 170,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        category.description?.isNotEmpty == true
                            ? category.description!
                            : 'No description',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Text(
                            '${category.itemCount} item${category.itemCount == 1 ? '' : 's'}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          if (_canManage)
                            IconButton(
                              tooltip: 'Edit',
                              onPressed: () =>
                                  _openForm(category: category),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                          if (_canDelete)
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () =>
                                  _confirmDelete(category),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.danger,
                              ),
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
  }
}

class _CategoryFormDialog extends StatefulWidget {
  final InventoryCategoryModel? category;
  final Future<void> Function(Map<String, String?> data) onSubmit;

  const _CategoryFormDialog({
    required this.onSubmit,
    this.category,
  });

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.category?.name);
    _descriptionController =
        TextEditingController(text: widget.category?.description);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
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
        'description': _descriptionController.text,
      });
      if (mounted) Navigator.pop(context);
    } on DioException catch (error) {
      final data = error.response?.data;
      if (!mounted) return;
      setState(() {
        _error = data is Map && data['message'] is String
            ? data['message'] as String
            : 'Unable to save category.';
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to save category.';
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.category == null ? 'Add category' : 'Edit category',
      ),
      content: SizedBox(
        width: 480,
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
                label: 'Category name',
                controller: _nameController,
                enabled: !_submitting,
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Category name is required'
                        : null,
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
