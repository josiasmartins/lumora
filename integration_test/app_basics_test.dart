/// Abrir o app: tela inicial, valores de fábrica e a folha "O que a ciência diz?".
library;

import 'package:flutter/material.dart';
import 'support/harness.dart';

void main() {
  initE2E();

  group('app basics', () {
    setUpAll(() => requireOverlayPermission(granted: true));

    testE2E('opens on the home screen with the filter off', (t) async {
      await openApp(t);

      expect(find.text('Lumora'), findsOneWidget);
      expect(find.byKey(LumoraKeys.powerButton), findsOneWidget);
      expect(find.text('Toque para ativar'), findsOneWidget);
      expect(find.byKey(LumoraKeys.permissionBanner), findsNothing);
      expect((await overlay.state()).showing, isFalse);
    });

    testE2E('shows factory defaults: presets, sliders and the 20:00-07:00 schedule',
        (t) async {
      await openApp(t);

      for (final name in ['Entardecer', 'Leitura', 'Madrugada']) {
        expect(find.byKey(LumoraKeys.preset(name)), findsOneWidget, reason: name);
      }
      await reveal(t, find.byKey(LumoraKeys.filterSlider));
      expect(percentOf(t, LumoraKeys.filterValue), 50);
      expect(percentOf(t, LumoraKeys.dimValue), 10);

      await reveal(t, find.byKey(LumoraKeys.startTile));
      expect(find.text('20:00'), findsOneWidget);
      expect(find.text('07:00'), findsOneWidget);
      expect(t.widget<Switch>(find.byKey(LumoraKeys.autoSwitch)).value, isFalse);
      expect(t.widget<Switch>(find.byKey(LumoraKeys.smartSwitch)).value, isTrue);
    });

    testE2E('the science sheet lists the topics and the sources', (t) async {
      await openApp(t);

      await tapKey(t, LumoraKeys.scienceTile);
      expect(find.byKey(LumoraKeys.scienceSheet), findsOneWidget);
      expect(find.text('O que a ciência diz'), findsOneWidget);
      for (final topic in ['Sono', 'Olhos', 'Pele', 'Olheiras']) {
        expect(find.text(topic), findsOneWidget, reason: topic);
      }

      // A folha é uma lista preguiçosa: rola até o fim para montar as fontes.
      await t.scrollUntilVisible(
        find.textContaining('não um dispositivo médico'),
        200,
        scrollable: find.descendant(
          of: find.byKey(LumoraKeys.scienceSheet),
          matching: find.byType(Scrollable),
        ).first,
      );
      expect(find.textContaining('Cochrane CD013244', skipOffstage: false),
          findsOneWidget);
      expect(find.textContaining('pubmed.ncbi.nlm.nih.gov/36854795',
          skipOffstage: false), findsOneWidget);

      // Toque fora da folha fecha.
      await t.tapAt(const Offset(20, 5));
      await settle(t);
      expect(find.byKey(LumoraKeys.scienceSheet), findsNothing);
    });
  });
}
