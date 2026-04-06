// lib/models/item.dart
class Item {
  final int? id;
  final int sellerId;
  final String title;
  final String description;
  final double price;
  final String category;
  final String? imagePath;
  final String createdAt;

  // Joined field — not stored in DB column
  final String? sellerName;
  final String? sellerEmail;

  const Item({
    this.id,
    required this.sellerId,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    this.imagePath,
    required this.createdAt,
    this.sellerName,
    this.sellerEmail,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'seller_id': sellerId,
        'title': title,
        'description': description,
        'price': price,
        'category': category,
        'image_path': imagePath,
        'created_at': createdAt,
      };

  factory Item.fromMap(Map<String, dynamic> map) => Item(
        id: map['id'] as int?,
        sellerId: map['seller_id'] as int,
        title: map['title'] as String,
        description: map['description'] as String,
        price: (map['price'] as num).toDouble(),
        category: map['category'] as String,
        imagePath: map['image_path'] as String?,
        createdAt: map['created_at'] as String,
        sellerName: map['seller_name'] as String?,
        sellerEmail: map['seller_email'] as String?,
      );

  Item copyWith({
    int? id,
    int? sellerId,
    String? title,
    String? description,
    double? price,
    String? category,
    String? imagePath,
    String? createdAt,
    String? sellerName,
    String? sellerEmail,
  }) =>
      Item(
        id: id ?? this.id,
        sellerId: sellerId ?? this.sellerId,
        title: title ?? this.title,
        description: description ?? this.description,
        price: price ?? this.price,
        category: category ?? this.category,
        imagePath: imagePath ?? this.imagePath,
        createdAt: createdAt ?? this.createdAt,
        sellerName: sellerName ?? this.sellerName,
        sellerEmail: sellerEmail ?? this.sellerEmail,
      );
}

const List<String> kCategories = [
  'Electronics',
  'Clothing',
  'Books',
  'Furniture',
  'Sports',
  'Toys',
  'Food',
  'Other',
];
