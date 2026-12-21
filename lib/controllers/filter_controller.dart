import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/overlay_service.dart';
import '../data/settings_repository.dart';
import '../models/preset.dart';

/// Estado e regras do filtro. A UI apenas observa e chama métodos.
class FilterController extends ChangeNotifier {
  FilterController({
    required OverlayService overlay,
    required SettingsRepository settings,
  })  : _overlay = overlay,
        _settings = settings;

  final OverlayService _overlay;
  final SettingsRepository _settings;

  bool _manualOn = false;
  bool _auto = false;
  bool _showing = false;
  bool _smart = true;
  int _liveFilter = 0;
  int _liveDim = 0;
  double _filter = 50;
  double _dim = 10;
  int _start = 20 * 60;
  int _end = 7 * 60;
  bool _hasPermission = true;
  String? _error;

  /// Se o filtro está aparecendo agora.
  bool get active => _auto ? _showing : _manualOn;
  bool get auto => _auto;
  bool get smart => _smart;

  /// `true` quando a intensidade vem da curva automática, não dos sliders.
  bool get usesSmart => _auto && _smart;

  /// Intensidade aplicada agora (na curva inteligente muda ao longo da noite).
  int get appliedFilter => usesSmart ? _liveFilter : _filter.round();
  int get appliedDim => usesSmart ? _liveDim : _dim.round();
  double get filter => _filter;
  double get dim => _dim;
  int get startMinutes => _start;
  int get endMinutes => _end;
  bool get hasPermission => _hasPermission;

  /// Última mensagem de erro; a UI a consome com [clearError].
  String? get error => _error;

  bool isPresetSelected(Preset p) => _filter == p.filter && _dim == p.dim;

  Future<void> init() async {
    final s = _settings.load();
    _manualOn = s.active;
    _auto = s.auto;
    _smart = s.smart;
    _filter = s.filter;
    _dim = s.dim;
    _start = s.startMinutes;
    _end = s.endMinutes;
    _hasPermission = await _overlay.hasPermission();
    if (_hasPermission) {
      await _sync();
    } else {
      _manualOn = false; // sem permissão não há filtro
    }
    notifyListeners();
  }

  Future<void> refreshPermission() async {
    _hasPermission = await _overlay.hasPermission();
    notifyListeners();
  }

  /// Relê do sistema se o filtro está aparecendo (o horário pode ter virado).
  Future<void> refreshState() async {
    if (!_auto) return;
    final s = await _overlay.state();
    if (s.showing != _showing || s.filter != _liveFilter || s.dim != _liveDim) {
      _apply(s);
      notifyListeners();
    }
  }

  Future<void> requestPermission() => _overlay.requestPermission();

  Future<void> openAppDetails() => _overlay.openAppDetails();

  Future<void> toggle() async {
    if (!active && !_hasPermission) {
      await _overlay.requestPermission();
      return;
    }
    if (_auto) {
      // No automático o botão só ajusta até a próxima virada de horário.
      _apply(await _overlay.toggleNow());
      notifyListeners();
      return;
    }
    _manualOn = !_manualOn;
    notifyListeners();
    await _persistAndSync();
  }

  /// Liga ou desliga o modo automático. Devolve `false` se faltou permissão.
  Future<bool> setAuto(bool value) async {
    if (value && !_hasPermission) {
      await _overlay.requestPermission();
      return false;
    }
    _auto = value;
    notifyListeners();
    await _persistAndSync();
    return true;
  }

  /// Liga ou desliga o ajuste inteligente (curva automática da noite).
  Future<void> setSmart(bool value) async {
    _smart = value;
    notifyListeners();
    await _persistAndSync();
  }

  Future<void> setStart(int minutes) async {
    _start = minutes;
    notifyListeners();
    await _persistAndSync();
  }

  Future<void> setEnd(int minutes) async {
    _end = minutes;
    notifyListeners();
    await _persistAndSync();
  }

  /// Aplica na hora, enquanto o slider se move.
  void setFilter(double value) {
    _filter = value;
    notifyListeners();
    _applyLive();
  }

  void setDim(double value) {
    _dim = value;
    notifyListeners();
    _applyLive();
  }

  /// Chamado quando o usuário solta o slider: só salva.
  Future<void> commit() => _save();

  Future<void> selectPreset(Preset p) async {
    _filter = p.filter;
    _dim = p.dim;
    notifyListeners();
    _applyLive();
    await _save();
  }

  void clearError() => _error = null;

  void _applyLive() {
    _overlay
        .adjust(filter: _filter.round(), dim: _dim.round())
        .catchError((Object _) {});
  }

  Future<void> _save() => _settings.save(Settings(
        active: _manualOn,
        filter: _filter,
        dim: _dim,
        auto: _auto,
        smart: _smart,
        startMinutes: _start,
        endMinutes: _end,
      ));

  Future<void> _persistAndSync() async {
    await _save();
    await _sync();
  }

  Future<void> _sync() async {
    try {
      _apply(await _overlay.configure(
        filter: _filter.round(),
        dim: _dim.round(),
        manual: _manualOn,
        auto: _auto,
        smart: _smart,
        startMinutes: _start,
        endMinutes: _end,
      ));
    } on PlatformException catch (e) {
      _fail(e.message ?? 'Não foi possível aplicar o filtro.');
    } on MissingPluginException {
      _fail('O filtro só funciona no Android.');
    }
    notifyListeners();
  }

  void _apply(OverlayStatus s) {
    _showing = s.showing;
    _liveFilter = s.filter;
    _liveDim = s.dim;
  }

  void _fail(String message) {
    _error = message;
    _manualOn = false;
    _auto = false;
    _showing = false;
  }
}
