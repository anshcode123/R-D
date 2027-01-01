class InventoryCategory {
  final String id;
  final String name;

  const InventoryCategory({
    required this.id,
    required this.name,
  });

  factory InventoryCategory.fromJson(Map<String, dynamic> json) {
    return InventoryCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

class InventoryItem {
  final String id;
  final String itemCode;
  final String name;
  final String? description;
  final String? serialNumber;
  final String? brand;
  final String? model;
  final String? location;
  final String status;
  final InventoryCategory? category;

  const InventoryItem({
    required this.id,
    required this.itemCode,
    required this.name,
    required this.status,
    this.description,
    this.serialNumber,
    this.brand,
    this.model,
    this.location,
    this.category,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id']?.toString() ?? '',
      itemCode: json['itemCode']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      serialNumber: json['serialNumber']?.toString(),
      brand: json['brand']?.toString(),
      model: json['model']?.toString(),
      location: json['location']?.toString(),
      status: json['status']?.toString() ?? '',
      category: json['category'] is Map
          ? InventoryCategory.fromJson(
              Map<String, dynamic>.from(json['category'] as Map),
            )
          : null,
    );
  }
}
