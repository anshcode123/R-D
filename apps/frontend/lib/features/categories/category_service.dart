import '../../core/network/api_client.dart';
import 'models/category.dart';

class CategoryService {
  final ApiClient apiClient;

  const CategoryService(this.apiClient);

  Future<List<InventoryCategoryModel>> list({String? search}) async {
    final response = await apiClient.get('/categories');
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];

    final categories = (body['data'] as List)
        .whereType<Map>()
        .map(
          (item) =>
              InventoryCategoryModel.fromJson(
                Map<String, dynamic>.from(item),
              ),
        )
        .toList();

    if (search == null || search.trim().isEmpty) return categories;
    final query = search.trim().toLowerCase();
    return categories
        .where(
          (category) =>
              category.name.toLowerCase().contains(query) ||
              (category.description?.toLowerCase().contains(query) ?? false),
        )
        .toList();
  }

  Future<InventoryCategoryModel> create({
    required String name,
    String? description,
  }) async {
    final response = await apiClient.post(
      '/categories',
      data: {
        'name': name.trim(),
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
      },
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid category response');
    }
    return InventoryCategoryModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<InventoryCategoryModel> update({
    required String id,
    required String name,
    String? description,
  }) async {
    final response = await apiClient.put(
      '/categories/$id',
      data: {
        'name': name.trim(),
        'description': description?.trim(),
      },
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid category response');
    }
    return InventoryCategoryModel.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<void> delete(String id) async {
    await apiClient.delete('/categories/$id');
  }
}
