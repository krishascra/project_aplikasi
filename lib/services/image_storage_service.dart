import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart'; // PERBAIKAN IMPORT

class ImageStorageService {
  static final ImagePicker _picker = ImagePicker();

  // Ambil direktori dokumen aplikasi
  static Future<Directory> getAppDirectory() async {
    return await getApplicationDocumentsDirectory(); // PERBAIKAN
  }

  // Pilih gambar dari galeri
  static Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error picking image: $e'); // Ganti print dengan debugPrint
      return null;
    }
  }

  // Ambil foto dari kamera
  static Future<File?> takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      debugPrint('Error taking photo: $e'); // Ganti print dengan debugPrint
      return null;
    }
  }

  // Simpan gambar ke direktori aplikasi
  static Future<String> saveImageToAppDirectory(File imageFile) async {
    try {
      final Directory appDir = await getAppDirectory();
      final String fileName = 'product_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String path = '${appDir.path}/$fileName';
      
      await imageFile.copy(path);
      return path;
    } catch (e) {
      debugPrint('Error saving image: $e'); // Ganti print dengan debugPrint
      return '';
    }
  }

  // Hapus gambar dari direktori
  static Future<void> deleteImage(String imagePath) async {
    try {
      if (imagePath.startsWith('assets/')) {
        return; // Jangan hapus asset
      }
      
      final File imageFile = File(imagePath);
      if (await imageFile.exists()) {
        await imageFile.delete();
      }
    } catch (e) {
      debugPrint('Error deleting image: $e'); // Ganti print dengan debugPrint
    }
  }

  // Tampilkan dialog untuk memilih sumber gambar
  static Future<File?> showImagePickerDialog(BuildContext context) async {
    File? selectedImage;
    
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Pilih Gambar'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Dari Galeri'),
                onTap: () async {
                  selectedImage = await pickImageFromGallery();
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Ambil Foto'),
                onTap: () async {
                  selectedImage = await takePhoto();
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
    
    return selectedImage;
  }

  // Cek apakah file gambar ada
  static Future<bool> imageExists(String imagePath) async {
    try {
      if (imagePath.startsWith('assets/')) {
        return true; // Asset selalu ada
      }
      
      final File imageFile = File(imagePath);
      return await imageFile.exists();
    } catch (e) {
      debugPrint('Error checking image: $e'); // Ganti print dengan debugPrint
      return false;
    }
  }
}