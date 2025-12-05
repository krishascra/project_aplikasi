// lib/services/auth_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('User logged out and data cleared');
  }

  // Mendapatkan poin user
  static Future<int> getUserPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userPoints') ?? 0;
  }

  // Menambah poin user
  static Future<void> addUserPoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    int currentPoints = await getUserPoints();
    await prefs.setInt('userPoints', currentPoints + points);
  }

  // Mengatur ulang poin (jika diperlukan)
  static Future<void> resetUserPoints() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userPoints', 0);
  }

  static Future<void> addPoints(int i) async {}
}