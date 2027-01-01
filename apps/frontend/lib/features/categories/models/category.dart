class InventoryCategoryModel {
  final String id;
  final String name;
  final String? description;
  final int itemCount;

  const InventoryCategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.itemCount = 0,
  });

  factory InventoryCategoryModel.fromJson(Map<String, dynamic> json) {
    final count = json['_count'];
    return InventoryCategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      itemCount: count is Map
          ? int.tryParse(count['items']?.toString() ?? '0') ?? 0
          : 0,
    );
  }
}
