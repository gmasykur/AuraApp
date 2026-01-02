// ==========================================
// FILE: lib/main.dart
// ==========================================
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const AuraApp());
}

class AuraApp extends StatelessWidget {
  const AuraApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return MaterialApp(
      title: 'AURA',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF05070A),
        fontFamily: 'Inter',
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}


