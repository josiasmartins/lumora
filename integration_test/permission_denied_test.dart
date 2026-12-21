/// Sem a permissão "Exibir sobre outros apps". Rode com a permissão negada
/// (tool/e2e.ps1 faz isso): `flutter test integration_test/permission_denied_test.dart`.
library;

import 'support/harness.dart';

void main() {
  initE2E();

  group('permission denied', () {
    setUpAll(() => requireOverlayPermission(granted: false));

    testE2E('shows the banner and no filter', (t) async {
      await openApp(t);

      expect(find.byKey(LumoraKeys.permissionBanner), findsOneWidget);
      expect(find.text('Toque para ativar'), findsOneWidget);
      expect((await overlay.state()).showing, isFalse);
    });

    testE2E('the power button explains how to grant it instead of turning on',
        (t) async {
      await openApp(t);

      await tapPower(t);

      expect(find.text('Liberar o filtro na tela'), findsOneWidget);
      expect(find.byKey(LumoraKeys.guideOpenList), findsOneWidget);
      expect(find.byKey(LumoraKeys.guideAppDetails), findsOneWidget);

      await t.tapAt(const Offset(8, 8)); // toque fora fecha, sem escolher
      await settle(t);
      expect(find.text('Liberar o filtro na tela'), findsNothing);
      expect(find.text('Toque para ativar'), findsOneWidget);
      expect((await overlay.state()).showing, isFalse);
    });

    testE2E('the banner button opens the same guide', (t) async {
      await openApp(t);

      await t.tap(find.byKey(LumoraKeys.permissionAllow));
      await settle(t);

      expect(find.text('Liberar o filtro na tela'), findsOneWidget);
      await t.tapAt(const Offset(8, 8));
      await settle(t);
    });
  });
}
