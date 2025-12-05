import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class ProductService {
  static final ValueNotifier<List<Product>> _productsNotifier = 
      ValueNotifier<List<Product>>([]);
  static bool _initialized = false;

  // Key untuk SharedPreferences
  static const String _productsKey = 'user_products';

  // Getter untuk products stream
  static ValueNotifier<List<Product>> get productsNotifier => _productsNotifier;
  
  // Getter untuk products list
  static List<Product> get products => _productsNotifier.value;

  // Inisialisasi produk default
  static Future<void> initialize() async {
    if (_initialized) return;
    
    final defaultProducts = [
      // Smartphone (1 item)
      Product(
        id: 's1',
        name: 'iPhone 15 Pro',
        description: 'Smartphone flagship Apple dengan chip A17 Pro',
        price: 19999000,
        image: 'assets/images/iphone_15_pro.jpg',
        rating: 4.9,
        stock: 10,
        category: 'Smartphone',
      ),
      // Tablet (1 item)
      Product(
        id: 't1',
        name: 'iPad Pro 12.9"',
        description: 'Tablet profesional dengan display Liquid Retina XDR',
        price: 22999000,
        image: 'assets/images/ipad_pro.jpg',
        rating: 4.7,
        stock: 9,
        category: 'Tablet',
      ),
      // Audio (1 item)
      Product(
        id: 'a1',
        name: 'AirPods Pro 2',
        description: 'Wireless earphones dengan noise cancellation',
        price: 3999000,
        image: 'assets/images/airpods_pro2.jpg',
        rating: 4.6,
        stock: 20,
        category: 'Audio',
      ),
      // Laptop (1 item)
      Product(
        id: 'l1',
        name: 'MacBook Air M3',
        description: 'Laptop ultra tipis dengan chip Apple M3',
        price: 22999000,
        image: 'assets/images/macbook_m3.jpg',
        rating: 4.8,
        stock: 7,
        category: 'Laptop',
      ),
      // Smartwatch (1 item)
      Product(
        id: 'w1',
        name: 'Apple Watch Series 9',
        description: 'Smartwatch dengan fitur kesehatan lengkap',
        price: 7999000,
        image: 'assets/images/apple_watch.jpg',
        rating: 4.5,
        stock: 18,
        category: 'Smartwatch',
      ),
    ];

    // Load produk yang disimpan pengguna
    final userProducts = await _loadUserProducts();
    
    _productsNotifier.value = [...defaultProducts, ...userProducts];
    _initialized = true;
  }

  // Load produk dari SharedPreferences
  static Future<List<Product>> _loadUserProducts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? productsJson = prefs.getString(_productsKey);
      
      if (productsJson != null && productsJson.isNotEmpty) {
        final List<dynamic> productsList = json.decode(productsJson);
        
        return productsList.map<Product>((item) {
          return Product.fromMap(item as Map<String, dynamic>);
        }).toList();
      }
    } catch (e) {
      debugPrint('Error loading user products: $e');
    }
    return [];
  }

  // Simpan produk ke SharedPreferences
  static Future<void> _saveUserProducts() async {
    try {
      // Filter hanya produk buatan pengguna (id tidak dimulai dengan huruf)
      final userProducts = _productsNotifier.value.where((p) => 
        !['s1', 't1', 'a1', 'l1', 'w1'].contains(p.id)).toList();
      
      final List<Map<String, dynamic>> productsMapList = 
          userProducts.map((product) => product.toMap()).toList();
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_productsKey, json.encode(productsMapList));
    } catch (e) {
      debugPrint('Error saving user products: $e');
    }
  }

  // Get produk berdasarkan ID
  static Product? getProductById(String id) {
    try {
      return _productsNotifier.value.firstWhere((product) => product.id == id);
    } catch (e) {
      return null;
    }
  }

  // Update produk dan notify listeners
  static Future<void> updateProduct(String id, Product updatedProduct) async {
    final index = _productsNotifier.value.indexWhere((product) => product.id == id);
    if (index != -1) {
      final newList = List<Product>.from(_productsNotifier.value);
      newList[index] = updatedProduct;
      _productsNotifier.value = newList;
      
      await _saveUserProducts();
    }
  }

  // Tambah produk baru
  static Future<void> addProduct(Product product) async {
    final newList = List<Product>.from(_productsNotifier.value);
    newList.add(product);
    _productsNotifier.value = newList;
    
    await _saveUserProducts();
  }

  // Hapus produk
  static Future<void> deleteProduct(String id) async {
    final newList = List<Product>.from(_productsNotifier.value);
    newList.removeWhere((product) => product.id == id);
    _productsNotifier.value = newList;
    
    await _saveUserProducts();
  }

  // Kurangi stok dengan validasi
  static Future<bool> reduceStock(String productId, int quantity) async {
    try {
      final index = _productsNotifier.value.indexWhere((p) => p.id == productId);
      if (index == -1) return false;
      
      final currentProduct = _productsNotifier.value[index];
      if (currentProduct.stock < quantity) return false;
      
      final updatedProduct = currentProduct.copyWith(
        stock: currentProduct.stock - quantity
      );
      
      await updateProduct(productId, updatedProduct);
      return true;
    } catch (e) {
      debugPrint('Error reducing stock: $e');
      return false;
    }
  }

  // Tambah stok
  static Future<void> increaseStock(String productId, int quantity) async {
    try {
      final index = _productsNotifier.value.indexWhere((p) => p.id == productId);
      if (index == -1) return;
      
      final currentProduct = _productsNotifier.value[index];
      final updatedProduct = currentProduct.copyWith(
        stock: currentProduct.stock + quantity
      );
      
      await updateProduct(productId, updatedProduct);
    } catch (e) {
      debugPrint('Error increasing stock: $e');
    }
  }

  // Get produk berdasarkan kategori
  static List<Product> getProductsByCategory(String category) {
    if (category == 'Semua') return _productsNotifier.value;
    return _productsNotifier.value
        .where((product) => product.category == category)
        .toList();
  }

  // Kategori yang tersedia
  static List<String> get categories {
    final allCategories = _productsNotifier.value
        .map((p) => p.category)
        .toSet()
        .toList();
    allCategories.insert(0, 'Semua');
    return allCategories;
  }

  static Future<void> checkout(double totalAmount) async {}
}