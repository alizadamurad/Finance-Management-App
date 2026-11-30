import 'package:flutter/material.dart';

import '../core/theme/fino_theme.dart';
import '../core/theme/fino_theme_type.dart';
import '../features/home/presentation/screens/home_screen.dart';

class FinmanageApp extends StatelessWidget {
  const FinmanageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finmanage',
      debugShowCheckedModeBanner: false,
      theme: FinoTheme.build(FinoThemeType.emeraldLight),
      home: const HomeScreen(),
    );
  }
}
