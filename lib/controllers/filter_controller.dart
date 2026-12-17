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

  bool _active = false;
  double _filter = 50;
  double _dim = 10;
  bool _hasPermission = true;
  String? _error;

  bool get active => _active;
  double get filter => _filter;
  double get dim => _dim;
  bool get hasPermission => _hasPermission;

  /// Última mensagem de erro; a UI a consome com [clearError].
  String? get error => _error;

  bool isPresetSelected(Preset p) => _filter == p.filter && _dim == p.dim;

  Future<void> init() async {
    final s = _settings.load();
    _active = s.active;
    _filter = s.filter;
    _dim = s.dim;
    await refreshPermission();
    if (_active && _hasPermission) {
      await _sync();
    } else if (_active) {
      _active = false; // sem permissão não há filtro
    }
    notifyListeners();
  }

  Future<void> refreshPermission() async {
    _hasPermission = await _overlay.hasPermission();
    notifyListeners();
  }

  Future<void> requestPermission() => _overlay.requestPermission();

  Future<void> openAppDetails() => _overlay.openAppDetails();

  Future<void> toggle() async {
    if (!_active && !_hasPermission) {
      await _overlay.requestPermission();
      return;
    }
    _active = !_active;
    notifyListeners();
    await _persistAndSync();
  }

  void setFilter(double value) {
    _filter = value;
    notifyListeners();
  }

  void setDim(double value) {
    _dim = value;
    notifyListeners();
  }

  /// Chamado quando o usuário solta o slider.
  Future<void> commit() => _persistAndSync();

  Future<void> selectPreset(Preset p) async {
    _filter = p.filter;
    _dim = p.dim;
    notifyListeners();
    await _persistAndSync();
  }

  void clearError() => _error = null;

  Future<void> _persistAndSync() async {
    await _settings.save(Settings(active: _active, filter: _filter, dim: _dim));
    await _sync();
  }

  Future<void> _sync() async {
    try {
      if (_active) {
        await _overlay.apply(filter: _filter.round(), dim: _dim.round());
      } else {
        await _overlay.stop();
      }
    } on PlatformException catch (e) {
      _error = e.message ?? 'Não foi possível aplicar o filtro.';
      _active = false;
      notifyListeners();
    } on MissingPluginException {
      _error = 'O filtro só funciona no Android.';
      _active = false;
      notifyListeners();
    }
  }
}
