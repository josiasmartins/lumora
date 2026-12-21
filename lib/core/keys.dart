import 'package:flutter/widgets.dart';

/// Chaves dos widgets que os testes de ponta a ponta usam para achar a tela.
///
/// Ficam num lugar só para que a UI e os testes nunca saiam de sincronia.
abstract final class LumoraKeys {
  static const powerButton = Key('power_button');

  // Permissão.
  static const permissionBanner = Key('permission_banner');
  static const permissionAllow = Key('permission_allow');
  static const guideOpenList = Key('guide_open_list');
  static const guideAppDetails = Key('guide_app_details');

  // Ajustes manuais.
  static const filterSlider = Key('filter_slider');
  static const dimSlider = Key('dim_slider');
  static const filterValue = Key('filter_value');
  static const dimValue = Key('dim_value');
  static Key preset(String name) => ValueKey('preset_$name');

  // Horário automático.
  static const autoSwitch = Key('auto_switch');
  static const smartSwitch = Key('smart_switch');
  static const startTile = Key('start_tile');
  static const endTile = Key('end_tile');
  static const smartCard = Key('smart_card');
  static const smartFilterValue = Key('smart_filter_value');
  static const smartDimValue = Key('smart_dim_value');

  // Ciência.
  static const scienceTile = Key('science_tile');
  static const scienceSheet = Key('science_sheet');
}
