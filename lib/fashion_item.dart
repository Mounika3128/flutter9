class FashionItem {
  String? id;
  String name;
  String category;
  double price;
  String size;

  FashionItem({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.size,
  });

  factory FashionItem.fromMap(Map<String, dynamic> map, String id) {
    return FashionItem(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      size: map['size'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'price': price,
      'size': size,
    };
  }
}
