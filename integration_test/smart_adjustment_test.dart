/// Ajuste inteligente: a curva da noite no aparelho e o que a tela mostra.
library;

import 'support/expected_curve.dart';
import 'support/harness.dart';

void main() {
  initE2E();

  /// Liga o automático numa janela [before] min atrás até [after] à frente e
  /// confere nativo e tela contra a curva esperada (±1 pelo relógio andar).
  Future<void> expectCurve(
    WidgetTester t, {
    required int before,
    required int after,
    required String where,
  }) async {
    final c = await openApp(t);
    final w = await setWindow(c, before: before, after: after);
    await tapKey(t, LumoraKeys.autoSwitch);

    final want = expectedSmartLevels(
        startMinutes: w.start, endMinutes: w.end, nowMinutes: nowMinutes());
    final got = await waitNative(t, (s) => s.showing, reason: 'o filtro ligar ($where)');

    expect(got.filter, closeTo(want.filter, 1), reason: 'luz azul $where');
    expect(got.dim, closeTo(want.dim, 1), reason: 'escurecimento $where');

    await reveal(t, find.byKey(LumoraKeys.smartFilterValue));
    expect(percentOf(t, LumoraKeys.smartFilterValue), closeTo(got.filter, 1),
        reason: 'a tela mostra o mesmo valor do nativo ($where)');
    expect(percentOf(t, LumoraKeys.smartDimValue), closeTo(got.dim, 1));
  }

  group('smart adjustment', () {
    setUpAll(() => requireOverlayPermission(granted: true));

    testE2E('at the start of the evening it is gentle (about 20% / 0%)', (t) async {
      await expectCurve(t, before: 0, after: 600, where: 'no começo da noite');
    });

    testE2E('while ramping up it is between the start and the peak', (t) async {
      await expectCurve(t, before: 30, after: 570, where: 'na subida');
    });

    testE2E('in the middle of the night it peaks at 70% / 20%', (t) async {
      await expectCurve(t, before: 400, after: 200, where: 'no pico');
      expect((await overlay.state()).filter, 70);
      expect((await overlay.state()).dim, 20);
    });

    testE2E('in the last hour it fades down', (t) async {
      await expectCurve(t, before: 570, after: 30, where: 'no amanhecer');
      expect((await overlay.state()).filter, lessThan(70));
    });

    testE2E('it never exceeds the safe ceiling at any point of the window',
        (t) async {
      final c = await openApp(t);
      await tapKey(t, LumoraKeys.autoSwitch);
      for (final before in [0, 60, 150, 300, 450, 540, 590, 599]) {
        await setWindow(c, before: before, after: 600 - before);
        final s = await waitNative(t, (s) => s.showing);
        expect(s.filter, inInclusiveRange(15, 70), reason: '$before min depois do início');
        expect(s.dim, inInclusiveRange(0, 20), reason: '$before min depois do início');
      }
    });

    testE2E('turning it off hands control back to the sliders', (t) async {
      final c = await openApp(t);
      await setWindow(c, before: 400, after: 200);
      await tapKey(t, LumoraKeys.autoSwitch);
      await waitNative(t, (s) => s.showing && s.filter == 70);
      expect(find.byKey(LumoraKeys.smartCard), findsOneWidget);
      expect(find.byKey(LumoraKeys.preset('Leitura')), findsNothing);

      await tapKey(t, LumoraKeys.smartSwitch);

      expect(c.smart, isFalse);
      expect(find.byKey(LumoraKeys.smartCard), findsNothing);
      expect(find.byKey(LumoraKeys.preset('Leitura')), findsOneWidget);
      final s = await waitNative(t, (s) => s.filter == 50 && s.dim == 10,
          reason: 'o nativo voltar aos sliders');
      expect(s.showing, isTrue, reason: 'continua ligado pela janela');
    });
  });
}
