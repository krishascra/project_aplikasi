// lib/services/local_point_service.dart
import 'package:flutter/foundation.dart';

class LocalPointService {
  // Simpan poin ke localStorage (hanya untuk web)
  static void savePoints(int points) {
    if (kIsWeb) {
      try {
        // Simpan ke localStorage
        late final storage = html.window.localStorage;
        storage['user_points'] = points.toString();
        print('💾 Poin disimpan ke localStorage: $points');
        
        // Verifikasi
        final saved = storage['user_points'];
        print('✅ Poin di localStorage: $saved');
      } catch (e) {
        print('❌ Gagal menyimpan poin: $e');
      }
    }
  }

  // Ambil poin dari localStorage (hanya untuk web)
  static int getPoints() {
    if (kIsWeb) {
      try {
        final storage = html.window.localStorage;
        final pointsStr = storage['user_points'];
        
        if (pointsStr == null || pointsStr.isEmpty) {
          return 0;
        }
        
        final points = int.tryParse(pointsStr) ?? 0;
        print('📊 Poin dari localStorage: $points');
        return points;
      } catch (e) {
        print('❌ Gagal mengambil poin: $e');
        return 0;
      }
    }
    return 0;
  }

  // Tambah poin
  static void addPoints(int points) {
    final current = getPoints();
    final newPoints = current + points;
    savePoints(newPoints);
    print('➕ Menambah $points poin. Total: $newPoints');
  }
}

class html {
  static get window => null;
}