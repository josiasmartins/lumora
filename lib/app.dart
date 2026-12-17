import 'package:flutter/material.dart';

import 'controllers/filter_controller.dart';
import 'core/theme.dart';
import 'screens/home_screen.dart';

class LumoraApp extends StatelessWidget {
  const LumoraApp({super.key, required this.controller});

  final FilterController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lumora',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: HomeScreen(controller: controller),
    );
  }
}
