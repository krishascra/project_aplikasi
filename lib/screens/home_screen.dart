// ignore_for_file: unused_element

import 'dart:io';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/cart_item.dart';
import 'profile_screen.dart';
import 'crud_product_screen.dart';
import '../widgets/product_card.dart';
import '../services/product_service.dart';
import '../services/auth_service.dart'; // Import untuk fitur poin

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _selectedCategory = 'Semua';
  
  final List<CartItem> _cartItems = [];
  
  // Gunakan ProductService untuk kategori
  List<String> get categories => ProductService.categories;

  // Gunakan ProductService untuk produk
  List<Product> get products => ProductService.products;

  List<Product> get filteredProducts {
    if (_selectedCategory == 'Semua') {
      return products;
    }
    return products.where((product) => product.category == _selectedCategory).toList();
  }

  @override
  void initState() {
    super.initState();
    // Inisialisasi ProductService
    ProductService.initialize();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh produk saat kembali ke home
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {}); // Trigger rebuild dengan data terbaru
    });
  }

  // ========== PERBESAR LAYOUT ==========
  Widget _buildHomeContent() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE3F2FD),
            Colors.white,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER BESAR TANPA TOMBOL CART & PROFILE
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            decoration: BoxDecoration(
              color: const Color(0xFF1E88E5),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E88E5).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Text(
                  'Selamat Datang di',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Toko Elektronik',
                  style: TextStyle(
                    fontSize: 28,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 24),
                
                // SEARCH BAR BESAR
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Cari produk elektronik...',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF1E88E5)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.filter_list, color: Color(0xFF1E88E5)),
                        onPressed: () {},
                      ),
                    ),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),

          // KATEGORI BESAR
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 8, bottom: 12),
                  child: Text(
                    'Kategori',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                SizedBox(
                  height: 55,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: categories.map((category) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        child: ChoiceChip(
                          label: Text(
                            category,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _selectedCategory == category 
                                  ? Colors.white 
                                  : Colors.black87,
                            ),
                          ),
                          selected: _selectedCategory == category,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          selectedColor: const Color(0xFF1E88E5),
                          backgroundColor: Colors.grey[100],
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // PRODUK GRID BESAR
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedCategory == 'Semua' 
                              ? 'Semua Produk' 
                              : 'Produk $_selectedCategory',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        // Badge jumlah produk
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E88E5).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${filteredProducts.length} produk',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E88E5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  Expanded(
                    child: filteredProducts.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined, 
                                  size: 80, 
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'Tidak ada produk dalam kategori ini',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Coba pilih kategori lain',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: () {
                                    // Navigasi ke CRUD screen untuk tambah produk
                                    setState(() {
                                      _selectedIndex = 2;
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E88E5),
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Tambah Produk'),
                                ),
                              ],
                            ),
                          )
                        : GridView.builder(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.75,
                            ),
                            itemCount: filteredProducts.length,
                            itemBuilder: (context, index) {
                              final currentProduct = filteredProducts[index];
                              return ProductCard(
                                product: currentProduct,
                                onAddToCart: currentProduct.stock > 0 
                                    ? () => _addToCart(currentProduct)
                                    : null,
                                onTap: () => _showProductDetail(currentProduct),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _addToCart(Product product) async {
    final productIndex = products.indexWhere((p) => p.id == product.id);
    
    if (productIndex >= 0 && products[productIndex].stock > 0) {
      // Kurangi stok di ProductService
      final updatedProduct = products[productIndex].copyWith(
        stock: products[productIndex].stock - 1
      );
      
      try {
        // Update di ProductService (untuk penyimpanan permanen)
        await ProductService.updateProduct(product.id, updatedProduct);
        
        setState(() {
          // Update local products list
          products[productIndex] = updatedProduct;
          
          // Tambah ke cart
          final existingIndex = _cartItems.indexWhere((item) => item.product.id == product.id);
          
          if (existingIndex >= 0) {
            _cartItems[existingIndex] = CartItem(
              product: updatedProduct,
              quantity: _cartItems[existingIndex].quantity + 1,
            );
          } else {
            _cartItems.add(CartItem(product: updatedProduct));
          }
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${product.name} ditambahkan ke keranjang!'),
            duration: const Duration(seconds: 2),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${product.name} stok habis!'),
          duration: const Duration(seconds: 2),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  void _returnStock(String productId, int quantity) async {
    final productIndex = products.indexWhere((p) => p.id == productId);
    
    if (productIndex >= 0) {
      // Tambah stok di ProductService
      final updatedProduct = products[productIndex].copyWith(
        stock: products[productIndex].stock + quantity
      );
      
      try {
        // Update di ProductService
        await ProductService.updateProduct(productId, updatedProduct);
        
        setState(() {
          // Update local products list
          products[productIndex] = updatedProduct;
          
          // Update cart item jika masih ada di cart
          final cartIndex = _cartItems.indexWhere((item) => item.product.id == productId);
          if (cartIndex >= 0) {
            _cartItems[cartIndex] = CartItem(
              product: updatedProduct,
              quantity: _cartItems[cartIndex].quantity,
            );
          }
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // PERUBAHAN UTAMA: Gunakan IndexedStack untuk navigasi
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          SafeArea(child: _buildHomeContent()),
          const ProfileScreen(),
          const CRUDProductScreen(), // Screen untuk CRUD produk
        ],
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            elevation: 10,
            selectedItemColor: const Color(0xFF1E88E5),
            unselectedItemColor: Colors.grey,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.inventory_outlined),
                activeIcon: Icon(Icons.inventory),
                label: 'Produk Saya',
              ),
            ],
          ),
        ),
      ),

      // FLOATING ACTION BUTTON CART DI KANAN BAWAH
      floatingActionButton: Stack(
        children: [
          FloatingActionButton(
            onPressed: _cartItems.isNotEmpty ? _showCartDetail : () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Keranjang kosong'),
                  backgroundColor: const Color(0xFF1E88E5),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            },
            backgroundColor: const Color(0xFF1E88E5),
            foregroundColor: Colors.white,
            elevation: 5,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
          if (_cartItems.isNotEmpty)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 24,
                  minHeight: 24,
                ),
                child: Text(
                  _cartItems.fold<int>(0, (sum, item) => sum + item.quantity).toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  void _showProductDetail(Product product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 60,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                product.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    'Rp ${_formatPrice(product.price)}',
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: product.stock > 0 ? Colors.green.shade50 : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.stock > 0 ? 'Stok: ${product.stock}' : 'STOK HABIS',
                      style: TextStyle(
                        color: product.stock > 0 ? Colors.green.shade800 : Colors.red.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Kategori: ${product.category}',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF1E88E5),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 20),
                  const SizedBox(width: 5),
                  Text(
                    product.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Tampilkan badge "Produk User" jika bukan produk default
                  if (!['s1', 't1', 'a1', 'l1', 'w1'].contains(product.id))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Produk User',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Deskripsi:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                product.description,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: product.stock > 0 
                      ? () {
                          Navigator.pop(context);
                          _addToCart(product);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: product.stock > 0 ? const Color(0xFF1E88E5) : Colors.grey,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    product.stock > 0 ? 'Tambah ke Keranjang' : 'Stok Habis',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCartDetail() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            double calculateTotal() {
              double total = 0;
              for (var item in _cartItems) {
                total += item.totalPrice;
              }
              return total;
            }

            return Container(
              padding: const EdgeInsets.all(24),
              height: MediaQuery.of(context).size.height * 0.8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Keranjang Belanja',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 10),
                  
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_cartItems.length} items',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E88E5),
                          ),
                        ),
                        Text(
                          'Total: Rp ${_formatPrice(calculateTotal())}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  Expanded(
                    child: _cartItems.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.shopping_cart_outlined, size: 60, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'Keranjang kosong',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _cartItems.length,
                            itemBuilder: (context, index) {
                              final item = _cartItems[index];
                              final productIndex = products.indexWhere((p) => p.id == item.product.id);
                              final currentStock = productIndex >= 0 ? products[productIndex].stock : 0;
                              
                              ImageProvider imageProvider;
                              if (item.product.isAssetImage) {
                                imageProvider = AssetImage(item.product.image);
                              } else {
                                try {
                                  imageProvider = FileImage(File(item.product.image));
                                } catch (e) {
                                  imageProvider = const AssetImage('assets/images/default_product.jpg');
                                }
                              }
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                      image: DecorationImage(
                                        image: imageProvider,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  title: Text(item.product.name),
                                  subtitle: Text('Rp ${_formatPrice(item.product.price)} per item'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove, size: 18),
                                        onPressed: () async {
                                          if (item.quantity > 1) {
                                            // Kembalikan 1 stok
                                            final productToUpdate = products[productIndex].copyWith(
                                              stock: products[productIndex].stock + 1
                                            );
                                            
                                            try {
                                              await ProductService.updateProduct(item.product.id, productToUpdate);
                                              
                                              setModalState(() {
                                                // Update local list
                                                if (productIndex >= 0) {
                                                  products[productIndex] = productToUpdate;
                                                }
                                                
                                                // Update cart item
                                                _cartItems[index] = CartItem(
                                                  product: productToUpdate,
                                                  quantity: item.quantity - 1,
                                                );
                                              });
                                              setState(() {});
                                            } catch (e) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Error: ${e.toString()}'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          } else {
                                            // Kembalikan semua stok
                                            final productToUpdate = products[productIndex].copyWith(
                                              stock: products[productIndex].stock + item.quantity
                                            );
                                            
                                            try {
                                              await ProductService.updateProduct(item.product.id, productToUpdate);
                                              
                                              setModalState(() {
                                                // Update local list
                                                if (productIndex >= 0) {
                                                  products[productIndex] = productToUpdate;
                                                }
                                                
                                                // Hapus dari cart
                                                _cartItems.removeAt(index);
                                              });
                                              setState(() {});
                                            } catch (e) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Error: ${e.toString()}'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
                                          }
                                        },
                                      ),
                                      
                                      Text(
                                        '${item.quantity}',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      
                                      IconButton(
                                        icon: const Icon(Icons.add, size: 18),
                                        onPressed: currentStock > 0
                                            ? () async {
                                                // Kurangi stok
                                                final productToUpdate = products[productIndex].copyWith(
                                                  stock: products[productIndex].stock - 1
                                                );
                                                
                                                try {
                                                  await ProductService.updateProduct(item.product.id, productToUpdate);
                                                  
                                                  setModalState(() {
                                                    // Update local list
                                                    if (productIndex >= 0) {
                                                      products[productIndex] = productToUpdate;
                                                    }
                                                    
                                                    // Update cart item
                                                    _cartItems[index] = CartItem(
                                                      product: productToUpdate,
                                                      quantity: item.quantity + 1,
                                                    );
                                                  });
                                                  setState(() {});
                                                } catch (e) {
                                                  ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(
                                                      content: Text('Error: ${e.toString()}'),
                                                      backgroundColor: Colors.red,
                                                    ),
                                                  );
                                                }
                                              }
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  if (_cartItems.isNotEmpty)
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'TOTAL PEMBAYARAN:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Rp ${_formatPrice(calculateTotal())}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  try {
                                    // Kembalikan semua stok
                                    for (var item in _cartItems) {
                                      final productIndex = products.indexWhere((p) => p.id == item.product.id);
                                      if (productIndex >= 0) {
                                        final productToUpdate = products[productIndex].copyWith(
                                          stock: products[productIndex].stock + item.quantity
                                        );
                                        await ProductService.updateProduct(item.product.id, productToUpdate);
                                        products[productIndex] = productToUpdate;
                                      }
                                    }
                                    
                                    setModalState(() {
                                      _cartItems.clear();
                                    });
                                    setState(() {});
                                    Navigator.pop(context);
                                    
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Keranjang berhasil dikosongkan'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: ${e.toString()}'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.red),
                                ),
                                child: const Text(
                                  'Kosongkan',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  try {
                                    final total = calculateTotal();
                                    Navigator.pop(context);
                                    
                                    // ========== TAMBAHKAN FITUR POIN ==========
                                    // Hitung poin dari total belanja (1 poin per Rp 10.000)
                                    int pointsEarned = (total ~/ 10000).toInt();
                                    if (pointsEarned < 1) pointsEarned = 1; // Minimal 1 poin
                                    
                                    // Tambahkan poin ke user
                                    await AuthService.addPoints(pointsEarned);
                                    
                                    // Tampilkan snackbar dengan poin
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Checkout berhasil! Total: Rp ${_formatPrice(total)}',
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '🎉 Anda mendapatkan $pointsEarned Poin!',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.amber,
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: Colors.green,
                                        duration: const Duration(seconds: 3),
                                      ),
                                    );
                                    
                                    // Kosongkan keranjang
                                    setState(() {
                                      _cartItems.clear();
                                    });
                                    
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: ${e.toString()}'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('CHECKOUT'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }
}