/// Automático por horário: liga e desliga sozinho, botão temporário, edição de horário.
library;

import 'package:flutter/material.dart';
import 'support/harness.dart';

void main() {
  initE2E();

  group('automatic schedule', () {
    setUpAll(() => requireOverlayPermission(granted: true));

    testE2E('inside the window the overlay turns on by itself', (t) async {
      final c = await openApp(t);
      final w = await setWindow(c, before: 60, after: 120);

      await tapKey(t, LumoraKeys.autoSwitch);

      expect(find.text('Ativo até ${hhmm(w.end)}'), findsOneWidget);
      await waitNative(t, (s) => s.showing, reason: 'o filtro ligar dentro da janela');
    });

    testE2E('outside the window it stays off and says when it turns on',
        (t) async {
      final c = await openApp(t);
      final w = await setWindow(c, before: -60, after: 120);

      await tapKey(t, LumoraKeys.autoSwitch);

      expect(find.text('Liga às ${hhmm(w.start)}'), findsOneWidget);
      expect((await overlay.state()).showing, isFalse);
    });

    testE2E('a window that crosses midnight works', (t) async {
      final c = await openApp(t);
      // Começou há 10 min e vai até 6 h depois: cruza a meia-noite conforme o horário.
      await setWindow(c, before: 10, after: 350);
      await tapKey(t, LumoraKeys.autoSwitch);
      await waitNative(t, (s) => s.showing);

      // E a janela de 10 min atrás... de 20 min atrás: já terminou.
      await setWindow(c, before: 30, after: -20);
      await settle(t);
      await waitNative(t, (s) => !s.showing, reason: 'a janela vencida desligar');
    });

    testE2E('the power button overrides until the next schedule change',
        (t) async {
      final c = await openApp(t);
      final w = await setWindow(c, before: 60, after: 120);
      await tapKey(t, LumoraKeys.autoSwitch);
      await waitNative(t, (s) => s.showing);

      await tapPower(t); // desliga só por agora
      await waitNative(t, (s) => !s.showing, reason: 'o botão desligar o automático');
      expect(find.text('Liga às ${hhmm(w.start)}'), findsOneWidget);

      await tapPower(t); // liga de novo
      await waitNative(t, (s) => s.showing, reason: 'o botão religar');
      expect(find.text('Ativo até ${hhmm(w.end)}'), findsOneWidget);
    });

    testE2E('turning the automatic mode off removes the overlay', (t) async {
      final c = await openApp(t);
      await setWindow(c, before: 60, after: 120);
      await tapKey(t, LumoraKeys.autoSwitch);
      await waitNative(t, (s) => s.showing);

      await tapKey(t, LumoraKeys.autoSwitch);

      await waitNative(t, (s) => !s.showing, reason: 'o filtro sumir sem automático');
      expect(find.text('Toque para ativar'), findsOneWidget);
    });

    testE2E('the schedule is remembered and keeps running after reopening',
        (t) async {
      final c = await openApp(t);
      final w = await setWindow(c, before: 60, after: 120);
      await tapKey(t, LumoraKeys.autoSwitch);
      await waitNative(t, (s) => s.showing);

      await restartApp(t);

      expect(find.text('Ativo até ${hhmm(w.end)}'), findsOneWidget);
      await reveal(t, find.byKey(LumoraKeys.autoSwitch));
      expect(t.widget<Switch>(find.byKey(LumoraKeys.autoSwitch)).value, isTrue);
      await waitNative(t, (s) => s.showing);
    });

    testE2E('the time picker edits the start and end times', (t) async {
      await openApp(t);

      Future<void> pick(Key tile, String hour, String minute) async {
        await tapKey(t, tile);
        await t.tap(find.byIcon(Icons.keyboard_outlined));
        await settle(t);
        final fields = find.byType(TextField);
        await t.enterText(fields.at(0), hour);
        await t.enterText(fields.at(1), minute);
        await t.tap(find.text('OK'));
        await settle(t);
      }

      await pick(LumoraKeys.startTile, '21', '30');
      expect(find.text('21:30'), findsOneWidget);
      await pick(LumoraKeys.endTile, '06', '15');
      expect(find.text('06:15'), findsOneWidget);

      await restartApp(t);
      await reveal(t, find.byKey(LumoraKeys.startTile));
      expect(find.text('21:30'), findsOneWidget);
      expect(find.text('06:15'), findsOneWidget);
    });
  });
}
