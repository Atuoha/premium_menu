import 'package:flutter/material.dart';
import './screens/sleek_menu_screen.dart';
import './utils/app_colors.dart';

void main() {
  runApp(const PremiumMenuApp());
}

class PremiumMenuApp extends StatelessWidget {
  const PremiumMenuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sleek Menu UI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.cream,
        fontFamily: 'Helvetica',
      ),
      home: const SleekMenuScreen(),
    );
  }
}
