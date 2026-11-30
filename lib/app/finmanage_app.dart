import 'package:flutter/material.dart';

import '../features/bootstrap/presentation/finmanage_placeholder_screen.dart';

class FinmanageApp extends StatelessWidget {
  const FinmanageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finmanage',
      debugShowCheckedModeBanner: false,
      home: const FinmanagePlaceholderScreen(),
    );
  }
}
