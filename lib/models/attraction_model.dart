class AttractionModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String category; // 'VIP' | 'Básica'
  final bool active;

  AttractionModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.active,
  });

  factory AttractionModel.fromMap(Map<String, dynamic> map, String id) {
    return AttractionModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      category: map['category'] ?? 'Básica',
      active: map['active'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'active': active,
    };
  }

  AttractionModel copyWith({
    String? name,
    String? description,
    String? imageUrl,
    String? category,
    bool? active,
  }) {
    return AttractionModel(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      active: active ?? this.active,
    );
  }
}