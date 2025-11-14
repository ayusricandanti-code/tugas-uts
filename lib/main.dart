import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';  // Import splash screen
import 'package:pbmcoffe/services/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // PushService.initialize is a no-op in this workspace (Firebase disabled),
  // but we keep the call so startup code that awaited it remains correct.
  await PushService.initialize();
  runApp(const CoffeeShopApp());
}

class CoffeeShopApp extends StatelessWidget {
  const CoffeeShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coffee Shop Menu',
      theme: ThemeData(
        primarySwatch: Colors.brown,  // Tema coklat
      ),
      home: const SplashScreen(),  // Mulai dari splash screen
    );
  }
}