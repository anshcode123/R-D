import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import 'models/inventory_item.dart';

class InventoryService {
  final ApiClient apiClient;

  const InventoryService(this.apiClient);

  Future<List<InventoryItem>> list({
    String? search,
    String? status,
    String? categoryId,
  }) async {
    final response = await apiClient.get(
      '/items',
      queryParameters: {
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (status != null && status.isNotEmpty) 'status': status,
        if (categoryId != null && categoryId.isNotEmpty)
          'categoryId': categoryId,
      },
    );
    return _items(response);
  }

  Future<List<InventoryItem>> available() async {
    final response = await apiClient.get('/items/available');
    return _items(response);
  }

  Future<InventoryItem> getById(String id) async {
    final response = await apiClient.get('/items/$id');
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid inventory response');
    }
    return InventoryItem.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<InventoryItem> create({
    required String name,
    required String categoryId,
    String? description,
    String? serialNumber,
    String? brand,
    String? model,
    String? location,
  }) async {
    final response = await apiClient.post(
      '/items',
      data: {
        'name': name.trim(),
        'categoryId': categoryId,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (serialNumber != null && serialNumber.trim().isNotEmpty)
          'serialNumber': serialNumber.trim(),
        if (brand != null && brand.trim().isNotEmpty) 'brand': brand.trim(),
        if (model != null && model.trim().isNotEmpty) 'model': model.trim(),
        if (location != null && location.trim().isNotEmpty)
          'location': location.trim(),
      },
    );
    return _item(response);
  }

  Future<InventoryItem> update({
    required String id,
    required String name,
    required String categoryId,
    String? description,
    String? serialNumber,
    String? brand,
    String? model,
    String? location,
  }) async {
    final response = await apiClient.put(
      '/items/$id',
      data: {
        'name': name.trim(),
        'categoryId': categoryId,
        'description': description?.trim(),
        'serialNumber': serialNumber?.trim(),
        'brand': brand?.trim(),
        'model': model?.trim(),
        'location': location?.trim(),
      },
    );
    return _item(response);
  }

  Future<InventoryItem> updateStatus(String id, String status) async {
    final response = await apiClient.patch(
      '/items/$id/status',
      data: {'status': status},
    );
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid inventory status response');
    }
    return InventoryItem.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  Future<List<InventoryCategory>> categories() async {
    final response = await apiClient.get('/categories');
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];
    return (body['data'] as List)
        .whereType<Map>()
        .map(
          (item) => InventoryCategory.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  InventoryItem _item(Response response) {
    final body = response.data;
    if (body is! Map || body['data'] is! Map) {
      throw const FormatException('Invalid inventory response');
    }
    return InventoryItem.fromJson(
      Map<String, dynamic>.from(body['data'] as Map),
    );
  }

  List<InventoryItem> _items(Response response) {
    final body = response.data;
    if (body is! Map || body['data'] is! List) return const [];
    return (body['data'] as List)
        .whereType<Map>()
        .map((item) => InventoryItem.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
