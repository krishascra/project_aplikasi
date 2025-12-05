import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

// BUAT GLOBAL KEY
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toko Elektronik',
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey, // TAMBAHKAN INI
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // ... tema lainnya tetap sama ...
      ),
      home: const HomeScreen(),
    );
  }
}