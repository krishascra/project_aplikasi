import 'package:flutter/material.dart';
import 'dart:io';
import '../models/product_model.dart';
import '../services/product_service.dart';
import '../services/image_storage_service.dart';

class AdminProductScreen extends StatefulWidget {
  const AdminProductScreen({super.key});

  @override
  State<AdminProductScreen> createState() => _AdminProductScreenState();
}

class _AdminProductScreenState extends State<AdminProductScreen> {
  List<Product> get products => ProductService.products;
  
  final List<String> categories = [
    'Smartphone',
    'Laptop',
    'Audio',
    'Tablet',
    'Smartwatch',
    'Aksesoris',
  ];

  // VARIABEL UNTUK GAMBAR YANG DIPILIH
  File? _selectedImageFile;

  // METHOD UNTUK TAMBAH PRODUK DENGAN UPLOAD GAMBAR
  void _addProduct() {
    _selectedImageFile = null;

    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController nameController = TextEditingController();
        final TextEditingController descController = TextEditingController();
        final TextEditingController priceController = TextEditingController();
        final TextEditingController stockController = TextEditingController();
        String selectedCategory = categories.first;
        double rating = 4.0;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Tambah Produk Baru'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // AREA UPLOAD GAMBAR
                    GestureDetector(
                      onTap: () async {
                        final image = await ImageStorageService.showImagePickerDialog(context);
                        if (image != null) {
                          _selectedImageFile = image;
                          setState(() {});
                        }
                      },
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.blue,
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: _selectedImageFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  _selectedImageFile!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.camera_alt,
                                    size: 40,
                                    color: Colors.blue,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Tap untuk upload gambar',
                                    style: TextStyle(
                                      color: Colors.blue,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Rekomendasi: 800x800 px',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // NAMA PRODUK
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Produk *',
                        prefixIcon: Icon(Icons.shopping_bag),
                        border: OutlineInputBorder(),
                        hintText: 'Contoh: iPhone 15 Pro',
                      ),
                    ),
                    const SizedBox(height: 12),

                    // DESKRIPSI
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi *',
                        prefixIcon: Icon(Icons.description),
                        border: OutlineInputBorder(),
                        hintText: 'Deskripsi lengkap produk',
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),

                    // HARGA DAN STOK
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceController,
                            decoration: const InputDecoration(
                              labelText: 'Harga *',
                              prefixIcon: Icon(Icons.attach_money),
                              border: OutlineInputBorder(),
                              hintText: 'Contoh: 19999000',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: stockController,
                            decoration: const InputDecoration(
                              labelText: 'Stok *',
                              prefixIcon: Icon(Icons.inventory),
                              border: OutlineInputBorder(),
                              hintText: 'Contoh: 10',
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // KATEGORI DROPDOWN
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Kategori *',
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    // RATING SLIDER
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 8),
                        const Text('Rating:'),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Slider(
                            value: rating,
                            min: 1,
                            max: 5,
                            divisions: 8,
                            label: rating.toStringAsFixed(1),
                            onChanged: (value) {
                              setState(() {
                                rating = value;
                              });
                            },
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            rating.toStringAsFixed(1),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // VALIDASI INPUT
                    if (nameController.text.isEmpty) {
                      _showErrorSnackbar(context, 'Nama produk harus diisi!');
                      return;
                    }
                    if (descController.text.isEmpty) {
                      _showErrorSnackbar(context, 'Deskripsi harus diisi!');
                      return;
                    }
                    if (priceController.text.isEmpty) {
                      _showErrorSnackbar(context, 'Harga harus diisi!');
                      return;
                    }
                    if (stockController.text.isEmpty) {
                      _showErrorSnackbar(context, 'Stok harus diisi!');
                      return;
                    }
                    if (_selectedImageFile == null) {
                      _showErrorSnackbar(context, 'Gambar produk harus diupload!');
                      return;
                    }

                    try {
                      // SIMPAN GAMBAR KE DIRECTORY
                      final imagePath = await ImageStorageService.saveImageToAppDirectory(
                        _selectedImageFile!,
                      );

                      // BUAT PRODUK BARU
                      final newProduct = Product(
                        id: 'p${DateTime.now().millisecondsSinceEpoch}',
                        name: nameController.text.trim(),
                        description: descController.text.trim(),
                        price: double.tryParse(priceController.text) ?? 0.0,
                        image: imagePath,
                        rating: rating,
                        stock: int.tryParse(stockController.text) ?? 0,
                        category: selectedCategory,
                      );

                      // TAMBAH KE PRODUCT SERVICE
                      ProductService.addProduct(newProduct);
                      
                      Navigator.pop(context);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('✅ ${newProduct.name} berhasil ditambahkan!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      _showErrorSnackbar(context, 'Error: $e');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Simpan Produk'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // METHOD UNTUK EDIT PRODUK
  void _editProduct(Product product) async {
    // Load gambar jika ada
    File? currentImageFile;
    if (!product.isAssetImage) {  // INI AKAN BERFUNGSI SETELAH DITAMBAHKAN GETTER
      try {
        currentImageFile = File(product.image);
        if (!await currentImageFile.exists()) {
          currentImageFile = null;
        }
      } catch (e) {
        currentImageFile = null;
      }
    }

    _selectedImageFile = currentImageFile;

    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController nameController =
            TextEditingController(text: product.name);
        final TextEditingController descController =
            TextEditingController(text: product.description);
        final TextEditingController priceController =
            TextEditingController(text: product.price.toStringAsFixed(0));
        final TextEditingController stockController =
            TextEditingController(text: product.stock.toString());
        String selectedCategory = product.category;
        double rating = product.rating;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Edit Produk'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // PREVIEW GAMBAR
                    GestureDetector(
                      onTap: () async {
                        final image = await ImageStorageService.showImagePickerDialog(context);
                        if (image != null) {
                          _selectedImageFile = image;
                          setState(() {});
                        }
                      },
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.blue,
                            width: 2,
                          ),
                        ),
                        child: _selectedImageFile != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  _selectedImageFile!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : (product.isAssetImage  // INI AKAN BERFUNGSI
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.asset(
                                      product.image,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.camera_alt,
                                        size: 40,
                                        color: Colors.blue,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Tap untuk ganti gambar',
                                        style: TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  )),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // FORM INPUT
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Produk',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceController,
                            decoration: const InputDecoration(
                              labelText: 'Harga',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: stockController,
                            decoration: const InputDecoration(
                              labelText: 'Stok',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCategory = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 20),
                        const SizedBox(width: 8),
                        const Text('Rating:'),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Slider(
                            value: rating,
                            min: 1,
                            max: 5,
                            divisions: 8,
                            label: rating.toStringAsFixed(1),
                            onChanged: (value) {
                              setState(() {
                                rating = value;
                              });
                            },
                          ),
                        ),
                        Text(
                          rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    String imagePath = product.image;
                    
                    // Jika ada gambar baru yang dipilih
                    if (_selectedImageFile != null && _selectedImageFile != currentImageFile) {
                      try {
                        // Simpan gambar baru
                        imagePath = await ImageStorageService.saveImageToAppDirectory(
                          _selectedImageFile!,
                        );
                        
                        // Hapus gambar lama jika bukan asset
                        if (!product.isAssetImage) {  // INI AKAN BERFUNGSI
                          await ImageStorageService.deleteImage(product.image);
                        }
                      } catch (e) {
                        _showErrorSnackbar(context, 'Error upload gambar: $e');
                        return;
                      }
                    }

                    final updatedProduct = product.copyWith(
                      name: nameController.text.trim(),
                      description: descController.text.trim(),
                      price: double.tryParse(priceController.text) ?? product.price,
                      image: imagePath,
                      rating: rating,
                      stock: int.tryParse(stockController.text) ?? product.stock,
                      category: selectedCategory,
                    );

                    ProductService.updateProduct(product.id, updatedProduct);
                    setState(() {});

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('✅ ${updatedProduct.name} berhasil diperbarui!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // METHOD UNTUK HAPUS PRODUK
  void _deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text('Yakin ingin menghapus produk "${product.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Hapus gambar jika bukan asset
                if (!product.isAssetImage) {  // INI AKAN BERFUNGSI
                  await ImageStorageService.deleteImage(product.image);
                }

                ProductService.deleteProduct(product.id);
                setState(() {});

                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('🗑️ ${product.name} berhasil dihapus!'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // HELPER METHOD
  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ $message'),
        backgroundColor: Colors.red,
      ),
    );
  }

  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Produk'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _addProduct,
            tooltip: 'Tambah Produk',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: products.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada produk',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  Text(
                    'Tap + untuk menambah produk',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(8),
                        image: product.isAssetImage  // INI AKAN BERFUNGSI
                            ? DecorationImage(
                                image: AssetImage(product.image),
                                fit: BoxFit.cover,
                              )
                            : DecorationImage(
                                image: FileImage(File(product.image)),
                                fit: BoxFit.cover,
                                onError: (exception, stackTrace) {
                                  // Jika gambar tidak ditemukan, tampilkan placeholder
                                  return;
                                },
                              ),
                      ),
                    ),
                    title: Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rp ${_formatPrice(product.price)}',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: product.stock > 0
                                    ? Colors.green[50]
                                    : Colors.red[50],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                product.stock > 0
                                    ? 'Stok: ${product.stock}'
                                    : 'Stok Habis',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: product.stock > 0
                                      ? Colors.green[800]
                                      : Colors.red[800],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  size: 14,
                                  color: Colors.amber,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  product.rating.toStringAsFixed(1),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(
                            product.category,
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: Colors.blue[50],
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20),
                          color: Colors.blue,
                          onPressed: () => _editProduct(product),
                          tooltip: 'Edit',
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20),
                          color: Colors.red,
                          onPressed: () => _deleteProduct(product),
                          tooltip: 'Hapus',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProduct,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}