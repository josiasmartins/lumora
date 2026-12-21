/// Ambientes prontos e sliders: aplicam ao vivo e ficam salvos.
library;

import 'support/harness.dart';

void main() {
  initE2E();

  group('presets and sliders', () {
    setUpAll(() => requireOverlayPermission(granted: true));

    testE2E('each preset sets the sliders and the real overlay levels',
        (t) async {
      await openApp(t);
      await tapPower(t);

      const presets = {
        'Entardecer': (25, 0),
        'Leitura': (50, 10),
        'Madrugada': (75, 30),
      };
      for (final MapEntry(key: name, value: (filter, dim)) in presets.entries) {
        await tapKey(t, LumoraKeys.preset(name));
        await reveal(t, find.byKey(LumoraKeys.filterValue));
        expect(percentOf(t, LumoraKeys.filterValue), filter, reason: name);
        expect(percentOf(t, LumoraKeys.dimValue), dim, reason: name);
        final s = await waitNative(
            t, (s) => s.filter == filter && s.dim == dim,
            reason: 'o nativo refletir "$name"');
        expect(s.showing, isTrue, reason: name);
      }
    });

    testE2E('the chosen preset is remembered after reopening', (t) async {
      await openApp(t);
      await tapKey(t, LumoraKeys.preset('Madrugada'));

      await restartApp(t);

      await reveal(t, find.byKey(LumoraKeys.filterValue));
      expect(percentOf(t, LumoraKeys.filterValue), 75);
      expect(percentOf(t, LumoraKeys.dimValue), 30);
    });

    testE2E('dragging a slider changes the overlay live, before letting go',
        (t) async {
      final c = await openApp(t);
      await tapPower(t);
      await reveal(t, find.byKey(LumoraKeys.filterSlider));

      final gesture =
          await t.startGesture(t.getCenter(find.byKey(LumoraKeys.filterSlider)));
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(const Offset(20, 0));
        await t.pump(const Duration(milliseconds: 50));
      }

      // Dedo ainda na tela: a mudança já tem que ter chegado ao nativo.
      expect(c.filter, greaterThan(50));
      final live = await waitNative(t, (s) => s.filter == c.filter.round(),
          reason: 'o nativo acompanhar o slider antes de soltar');
      expect(live.filter, greaterThan(50));
      expect(percentOf(t, LumoraKeys.filterValue), c.filter.round());

      await gesture.up();
      await settle(t);
      final saved = (await SettingsRepository.create()).load();
      expect(saved.filter, c.filter, reason: 'soltar grava a configuração');
    });

    testE2E('the dim slider moves only the dim level', (t) async {
      final c = await openApp(t);
      await tapPower(t);
      await reveal(t, find.byKey(LumoraKeys.dimSlider));

      await t.drag(find.byKey(LumoraKeys.dimSlider), const Offset(120, 0));
      await settle(t);

      expect(c.dim, greaterThan(10));
      expect(c.filter, 50);
      final s = await waitNative(t, (s) => s.dim == c.dim.round());
      expect(s.filter, 50);
    });
  });
}
