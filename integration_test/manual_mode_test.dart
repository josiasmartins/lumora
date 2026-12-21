/// Modo manual: ligar, desligar e lembrar do estado depois de reabrir o app.
library;

import 'support/harness.dart';

void main() {
  initE2E();

  group('manual mode', () {
    setUpAll(() => requireOverlayPermission(granted: true));

    testE2E('the power button turns the real overlay on and off', (t) async {
      await openApp(t);

      await tapPower(t);
      expect(find.text('Filtro ativo'), findsOneWidget);
      final on = await waitNative(t, (s) => s.showing, reason: 'o filtro aparecer');
      expect((on.filter, on.dim), (50, 10), reason: 'valores de fábrica');

      await tapPower(t);
      expect(find.text('Toque para ativar'), findsOneWidget);
      await waitNative(t, (s) => !s.showing, reason: 'o filtro sumir');
    });

    testE2E('an active filter is still active after reopening the app',
        (t) async {
      await openApp(t);
      await tapPower(t);
      await waitNative(t, (s) => s.showing);

      await restartApp(t);

      expect(find.text('Filtro ativo'), findsOneWidget);
      await waitNative(t, (s) => s.showing, reason: 'o filtro continuar ligado');
    });

    testE2E('an inactive filter stays off after reopening the app', (t) async {
      await openApp(t);
      await tapPower(t);
      await tapPower(t);

      await restartApp(t);

      expect(find.text('Toque para ativar'), findsOneWidget);
      expect((await overlay.state()).showing, isFalse);
    });
  });
}
