import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'controllers/filter_controller.dart';
import 'data/overlay_service.dart';
import 'data/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  final controller = FilterController(
    overlay: OverlayService(),
    settings: await SettingsRepository.create(),
  );
  await controller.init();

  runApp(LumoraApp(controller: controller));
}
