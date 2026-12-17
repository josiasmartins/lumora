import 'package:shared_preferences/shared_preferences.dart';

/// Configurações salvas do usuário.
class Settings {
  const Settings({
    this.active = false,
    this.filter = 50,
    this.dim = 10,
    this.auto = false,
    this.smart = true,
    this.startMinutes = 20 * 60,
    this.endMinutes = 7 * 60,
  });

  /// Estado do botão no modo manual.
  final bool active;
  final double filter;
  final double dim;

  /// Modo automático por horário.
  final bool auto;

  /// No automático, a intensidade é calculada pela hora.
  final bool smart;
  final int startMinutes;
  final int endMinutes;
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
        auto: _prefs.getBool('auto') ?? false,
        smart: _prefs.getBool('smart') ?? true,
        startMinutes: _prefs.getInt('start') ?? 20 * 60,
        endMinutes: _prefs.getInt('end') ?? 7 * 60,
      );

  Future<void> save(Settings s) async {
    await _prefs.setBool('active', s.active);
    await _prefs.setDouble('filter', s.filter);
    await _prefs.setDouble('dim', s.dim);
    await _prefs.setBool('auto', s.auto);
    await _prefs.setBool('smart', s.smart);
    await _prefs.setInt('start', s.startMinutes);
    await _prefs.setInt('end', s.endMinutes);
  }
}
