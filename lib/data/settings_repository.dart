import 'package:shared_preferences/shared_preferences.dart';

/// Configurações salvas do usuário.
class Settings {
  const Settings({this.active = false, this.filter = 50, this.dim = 10});

  final bool active;
  final double filter;
  final double dim;
}

class SettingsRepository {
  SettingsRepository._(this._prefs);

  final SharedPreferences _prefs;

  static Future<SettingsRepository> create() async =>
      SettingsRepository._(await SharedPreferences.getInstance());

  Settings load() => Settings(
        active: _prefs.getBool('active') ?? false,
        filter: _prefs.getDouble('filter') ?? 50,
        dim: _prefs.getDouble('dim') ?? 10,
      );

  Future<void> save(Settings s) async {
    await _prefs.setBool('active', s.active);
    await _prefs.setDouble('filter', s.filter);
    await _prefs.setDouble('dim', s.dim);
  }
}
