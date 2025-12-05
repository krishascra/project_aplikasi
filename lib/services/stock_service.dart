import 'dart:async';
import 'package:flutter/material.dart';
import 'product_service.dart';

class StockService {
  static final StreamController<Map<String, int>> _stockController = 
      StreamController<Map<String, int>>.broadcast();
  
  static Stream<Map<String, int>> get stockStream => _stockController.stream;
  
  // Update stok dan notify listeners
  static Future<void> updateStock(String productId, int newStock) async {
    try {
      final product = ProductService.getProductById(productId);
      if (product != null) {
        final updatedProduct = product.copyWith(stock: newStock);
        await ProductService.updateProduct(productId, updatedProduct);
        
        // Notify listeners
        _stockController.add({productId: newStock});
      }
    } catch (e) {
      debugPrint('Error updating stock: $e');
    }
  }
  
  // Kurangi stok
  static Future<bool> reduceStock(String productId, int quantity) async {
    final product = ProductService.getProductById(productId);
    if (product == null || product.stock < quantity) {
      return false;
    }
    
    final newStock = product.stock - quantity;
    await updateStock(productId, newStock);
    return true;
  }
  
  // Tambah stok
  static Future<void> increaseStock(String productId, int quantity) async {
    final product = ProductService.getProductById(productId);
    if (product != null) {
      final newStock = product.stock + quantity;
      await updateStock(productId, newStock);
    }
  }
  
  static void dispose() {
    _stockController.close();
  }
}