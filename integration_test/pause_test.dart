/// Pausa: o filtro some um tempo para deixar tocar em telas do sistema e volta sozinho.
library;

import 'support/harness.dart';

void main() {
  initE2E();

  group('pause', () {
    setUpAll(() => requireOverlayPermission(granted: true));

    testE2E('a pause hides the overlay and it comes back by itself', (t) async {
      await openApp(t);
      await tapPower(t);
      await waitNative(t, (s) => s.showing);

      final paused = await overlay.pause(const Duration(seconds: 4));
      expect(paused.showing, isFalse);
      await waitNative(t, (s) => !s.showing, reason: 'o filtro pausar');

      await waitNative(t, (s) => s.showing,
          reason: 'o filtro voltar após a pausa',
          timeout: const Duration(seconds: 15));
    });

    testE2E('changing a setting ends the pause right away', (t) async {
      await openApp(t);
      await tapPower(t);
      await waitNative(t, (s) => s.showing);
      await overlay.pause(const Duration(minutes: 5));
      await waitNative(t, (s) => !s.showing);

      await tapKey(t, LumoraKeys.preset('Madrugada'));
      await tapPower(t); // desliga
      await tapPower(t); // liga: reconfigura e cancela a pausa

      await waitNative(t, (s) => s.showing, reason: 'a pausa terminar ao mexer no app');
    });

    testE2E('a pause does not turn on a filter that was off', (t) async {
      await openApp(t);

      final s = await overlay.pause(const Duration(seconds: 2));
      expect(s.showing, isFalse);
      await t.pump(const Duration(seconds: 3));
      expect((await overlay.state()).showing, isFalse);
    });
  });
}
