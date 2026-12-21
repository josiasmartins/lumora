import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumora/controllers/filter_controller.dart';
import 'package:lumora/data/overlay_service.dart';
import 'package:lumora/data/settings_repository.dart';
import 'package:lumora/models/preset.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeOverlay extends OverlayService {
  _FakeOverlay({this.permission = true});

  bool permission;
  bool autoShowing = false;
  final calls = <String>[];

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<void> requestPermission() async => calls.add('permission');

  OverlayStatus _state(bool showing) =>
      OverlayStatus(showing: showing, filter: showing ? 55 : 0, dim: showing ? 5 : 0);

  @override
  Future<OverlayStatus> configure({
    required int filter,
    required int dim,
    required bool manual,
    required bool auto,
    required bool smart,
    required int startMinutes,
    required int endMinutes,
  }) async {
    calls.add('configure:manual=$manual:auto=$auto:smart=$smart:$startMinutes-$endMinutes');
    return _state(auto ? autoShowing : manual);
  }

  @override
  Future<OverlayStatus> toggleNow() async {
    calls.add('toggleNow');
    autoShowing = !autoShowing;
    return _state(autoShowing);
  }

  @override
  Future<OverlayStatus> state() async => _state(autoShowing);

  @override
  Future<void> adjust({required int filter, required int dim}) async =>
      calls.add('adjust:$filter:$dim');
}

class _ThrowingOverlay extends _FakeOverlay {
  @override
  Future<OverlayStatus> configure({
    required int filter,
    required int dim,
    required bool manual,
    required bool auto,
    required bool smart,
    required int startMinutes,
    required int endMinutes,
  }) async =>
      throw PlatformException(code: 'x', message: 'falhou');
}

Future<FilterController> _build(_FakeOverlay overlay) async {
  SharedPreferences.setMockInitialValues({});
  final c = FilterController(
    overlay: overlay,
    settings: await SettingsRepository.create(),
  );
  await c.init();
  overlay.calls.clear();
  return c;
}

void main() {
  _smartTests();
  test('toggle liga e desliga o filtro', () async {
    final overlay = _FakeOverlay();
    final c = await _build(overlay);

    await c.toggle();
    expect(c.active, isTrue);
    expect(overlay.calls.last, startsWith('configure:manual=true'));

    await c.toggle();
    expect(c.active, isFalse);
    expect(overlay.calls.last, startsWith('configure:manual=false'));
  });

  test('sem permissão, toggle pede permissão e não ativa', () async {
    final overlay = _FakeOverlay(permission: false);
    final c = await _build(overlay);

    await c.toggle();
    expect(c.active, isFalse);
    expect(overlay.calls, ['permission']);
  });

  test('selecionar ambiente atualiza valores e aplica na hora', () async {
    final overlay = _FakeOverlay();
    final c = await _build(overlay);
    await c.selectPreset(Preset.all.last);
    expect(c.isPresetSelected(Preset.all.last), isTrue);
    expect(c.filter, 75);
    expect(overlay.calls, contains('adjust:75:30'));
  });

  test('slider aplica a cada movimento, sem esperar soltar', () async {
    final overlay = _FakeOverlay();
    final c = await _build(overlay);

    c.setFilter(30);
    c.setFilter(31);
    c.setDim(5);
    expect(overlay.calls, ['adjust:30:10', 'adjust:31:10', 'adjust:31:5']);
  });

  test('erro da plataforma desativa e expõe mensagem', () async {
    final c = await _build(_ThrowingOverlay());
    await c.toggle();
    expect(c.active, isFalse);
    expect(c.error, 'falhou');
  });

  test('modo automático envia horários e botão só ajusta até a virada',
      () async {
    final overlay = _FakeOverlay();
    final c = await _build(overlay);

    expect(await c.setAuto(true), isTrue);
    expect(overlay.calls.last, 'configure:manual=false:auto=true:smart=true:1200-420');

    await c.setStart(22 * 60);
    expect(overlay.calls.last, 'configure:manual=false:auto=true:smart=true:1320-420');

    await c.toggle();
    expect(overlay.calls.last, 'toggleNow');
    expect(c.active, isTrue);

    await c.toggle();
    expect(c.active, isFalse);
  });

  test('automático sem permissão pede permissão e não ativa', () async {
    final overlay = _FakeOverlay(permission: false);
    final c = await _build(overlay);

    expect(await c.setAuto(true), isFalse);
    expect(c.auto, isFalse);
    expect(overlay.calls, ['permission']);
  });

  test('refreshState acompanha a virada de horário', () async {
    final overlay = _FakeOverlay();
    final c = await _build(overlay);
    await c.setAuto(true);
    expect(c.active, isFalse);

    overlay.autoShowing = true; // o horário chegou
    await c.refreshState();
    expect(c.active, isTrue);
  });
}

void _smartTests() {
  test('ajuste inteligente mostra o nível calculado pelo sistema', () async {
    final overlay = _FakeOverlay();
    final c = await _build(overlay);
    await c.setAuto(true);
    overlay.autoShowing = true;
    await c.refreshState();

    expect(c.usesSmart, isTrue);
    expect(c.appliedFilter, 55);
    expect(c.appliedDim, 5);

    await c.setSmart(false);
    expect(c.usesSmart, isFalse);
    expect(c.appliedFilter, 50); // volta a usar os sliders
    expect(overlay.calls.last, contains('smart=false'));
  });
}
