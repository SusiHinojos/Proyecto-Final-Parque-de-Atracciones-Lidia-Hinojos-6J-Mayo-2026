class TicketModel {
  final String id;
  final String name;
  final double price;
  final String description;
  final List<String> benefits;

  TicketModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.benefits,
  });

  factory TicketModel.fromMap(Map<String, dynamic> map, String id) {
    return TicketModel(
      id: id,
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      description: map['description'] ?? '',
      benefits: List<String>.from(map['benefits'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'price': price,
      'description': description,
      'benefits': benefits,
    };
  }

  TicketModel copyWith({
    String? name,
    double? price,
    String? description,
    List<String>? benefits,
  }) {
    return TicketModel(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      description: description ?? this.description,
      benefits: benefits ?? this.benefits,
    );
  }
}