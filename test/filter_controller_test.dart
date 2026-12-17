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
  final calls = <String>[];

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<void> requestPermission() async => calls.add('permission');

  @override
  Future<void> apply({required int filter, required int dim}) async =>
      calls.add('apply:$filter:$dim');

  @override
  Future<void> stop() async => calls.add('stop');
}

Future<FilterController> _build(_FakeOverlay overlay) async {
  SharedPreferences.setMockInitialValues({});
  final c = FilterController(
    overlay: overlay,
    settings: await SettingsRepository.create(),
  );
  await c.init();
  return c;
}

void main() {
  test('toggle liga e desliga o filtro', () async {
    final overlay = _FakeOverlay();
    final c = await _build(overlay);

    await c.toggle();
    expect(c.active, isTrue);
    expect(overlay.calls.last, 'apply:50:10');

    await c.toggle();
    expect(c.active, isFalse);
    expect(overlay.calls.last, 'stop');
  });

  test('sem permissão, toggle pede permissão e não ativa', () async {
    final overlay = _FakeOverlay(permission: false);
    final c = await _build(overlay);

    await c.toggle();
    expect(c.active, isFalse);
    expect(overlay.calls, ['permission']);
  });

  test('selecionar ambiente atualiza valores', () async {
    final c = await _build(_FakeOverlay());
    await c.selectPreset(Preset.all.last);
    expect(c.isPresetSelected(Preset.all.last), isTrue);
    expect(c.filter, 75);
  });

  test('erro da plataforma desativa e expõe mensagem', () async {
    final overlay = _ThrowingOverlay();
    final c = await _build(overlay);
    await c.toggle();
    expect(c.active, isFalse);
    expect(c.error, 'falhou');
  });
}

class _ThrowingOverlay extends _FakeOverlay {
  @override
  Future<void> apply({required int filter, required int dim}) async =>
      throw PlatformException(code: 'x', message: 'falhou');
}
