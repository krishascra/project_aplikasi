import 'dart:io';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String image;
  final double rating;
  final int stock;
  final String category;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.rating,
    required this.stock,
    required this.category,
  });

  // GETTER untuk cek apakah gambar dari assets
  bool get isAssetImage => image.startsWith('assets/');
  
  // GETTER untuk mendapatkan path file (jika bukan asset)
  String get path => image;

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? image,
    double? rating,
    int? stock,
    String? category,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      image: image ?? this.image,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      category: category ?? this.category,
    );
  }

  // Method untuk convert Product ke Map (untuk simpan ke SharedPreferences)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image': image,
      'rating': rating,
      'stock': stock,
      'category': category,
    };
  }

  // Method untuk create Product dari Map (dari SharedPreferences)
  static Product fromMap(Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int parseInt(dynamic value) {
      if (value is int) return value;
      if (value is double) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return Product(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      price: parseDouble(map['price']),
      image: map['image']?.toString() ?? '',
      rating: parseDouble(map['rating']),
      stock: parseInt(map['stock']),
      category: map['category']?.toString() ?? '',
    );
  }
}