/// Apoio dos testes de ponta a ponta: abre o Lumora de verdade (UI + ponte nativa +
/// serviço Android) com dados isolados e dá ferramentas para dirigir a tela e
/// conferir o que o lado nativo realmente está fazendo.
///
/// Nada aqui usa fakes: o `OverlayService` conversa com o `MainActivity` e o
/// `OverlayService.kt` do aparelho.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lumora/app.dart';
import 'package:lumora/controllers/filter_controller.dart';
import 'package:lumora/core/keys.dart';
import 'package:lumora/data/overlay_service.dart';
import 'package:lumora/data/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

export 'package:flutter_test/flutter_test.dart';
export 'package:lumora/controllers/filter_controller.dart';
export 'package:lumora/core/keys.dart';
export 'package:lumora/data/overlay_service.dart';
export 'package:lumora/data/settings_repository.dart';

/// Ponte nativa usada pelo app e pelos testes (a mesma, sem fake).
final overlay = OverlayService();

/// Inicializa o binding. Chame no começo de todo `main()` de teste.
void initE2E() => IntegrationTestWidgetsFlutterBinding.ensureInitialized();

/// Estado de fábrica: sem preferências, filtro desligado e sem agenda no nativo.
Future<void> resetDevice() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  await overlay.configure(
    filter: 50,
    dim: 10,
    manual: false,
    auto: false,
    smart: true,
    startMinutes: 20 * 60,
    endMinutes: 7 * 60,
  );
}

/// Como `testWidgets`, mas começa e termina com o aparelho limpo, para que um
/// teste nunca dependa de outro (e nunca deixe o filtro ligado no aparelho).
void testE2E(String description, Future<void> Function(WidgetTester t) body) {
  testWidgets(description, (t) async {
    await resetDevice();
    try {
      await body(t);
    } finally {
      await t.pumpWidget(const SizedBox.shrink());
      await resetDevice();
    }
  });
}

/// Falha com instrução clara se o aparelho não está como o teste precisa.
Future<void> requireOverlayPermission({required bool granted}) async {
  final has = await overlay.hasPermission();
  if (has != granted) {
    throw TestFailure(
      granted
          ? 'Este teste precisa da permissão "Exibir sobre outros apps". No '
              'emulador: adb shell appops set com.lumora.lumora SYSTEM_ALERT_WINDOW allow '
              '(ou rode tool/e2e.ps1, que faz isso).'
          : 'Este teste precisa que a permissão "Exibir sobre outros apps" '
              'esteja negada. No emulador: adb shell appops set '
              'com.lumora.lumora SYSTEM_ALERT_WINDOW deny (tool/e2e.ps1 faz isso).',
    );
  }
}

// ---------------------------------------------------------------------------
// Abrir, reiniciar e esperar
// ---------------------------------------------------------------------------

/// Abre o app como o `main()` faz: lê o que está salvo, sincroniza com o nativo
/// e mostra a tela inicial.
Future<FilterController> openApp(WidgetTester t) async {
  final controller = FilterController(
    overlay: overlay,
    settings: await SettingsRepository.create(),
  );
  await controller.init();
  await t.pumpWidget(LumoraApp(controller: controller));
  await settle(t);
  return controller;
}

/// "Fecha e abre o app": descarta a UI e o controlador e sobe tudo de novo a
/// partir do que ficou salvo.
Future<FilterController> restartApp(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  return openApp(t);
}

/// Deixa animações terminarem e respostas da ponte nativa chegarem.
Future<void> settle(WidgetTester t) async {
  await t.pump(const Duration(milliseconds: 400));
  await t.pumpAndSettle();
}

/// Repete [check] (a cada 150 ms, até [timeout]) até ele devolver `true`.
/// [detail] acrescenta contexto à mensagem de falha.
Future<void> waitFor(
  WidgetTester t,
  Future<bool> Function() check, {
  String reason = 'a condição esperada',
  String Function()? detail,
  Duration timeout = const Duration(seconds: 10),
}) async {
  final end = DateTime.now().add(timeout);
  while (true) {
    if (await check()) return;
    if (DateTime.now().isAfter(end)) {
      throw TestFailure(
          'Tempo esgotado esperando $reason.${detail == null ? '' : ' ${detail()}'}');
    }
    await t.pump(const Duration(milliseconds: 150));
  }
}

/// Espera o estado nativo satisfazer [test] e o devolve.
Future<OverlayStatus> waitNative(
  WidgetTester t,
  bool Function(OverlayStatus s) test, {
  String reason = 'o estado nativo esperado',
  Duration timeout = const Duration(seconds: 10),
}) async {
  var last = const OverlayStatus.off();
  await waitFor(
    t,
    () async {
      last = await overlay.state();
      return test(last);
    },
    reason: reason,
    detail: () =>
        'Último estado: showing=${last.showing} filtro=${last.filter}% escurecer=${last.dim}%.',
    timeout: timeout,
  );
  return last;
}

// ---------------------------------------------------------------------------
// Dirigir a tela
// ---------------------------------------------------------------------------

/// Rola a tela inicial até [finder] ficar visível (para cima ou para baixo).
Future<void> reveal(WidgetTester t, Finder finder) async {
  if (finder.hitTestable().evaluate().isNotEmpty) return;
  final list = find.byType(Scrollable).first;
  for (final delta in [300.0, -300.0]) {
    try {
      await t.scrollUntilVisible(finder, delta,
          scrollable: list, maxScrolls: 15);
      await t.pumpAndSettle();
      return;
    } on StateError {
      continue;
    }
  }
  throw TestFailure('Não achei $finder na tela inicial.');
}

/// Toca no widget com [key], rolando até ele se preciso.
Future<void> tapKey(WidgetTester t, Key key) async {
  final f = find.byKey(key);
  await reveal(t, f);
  await t.tap(f);
  await settle(t);
}

/// Toca no botão grande de ligar/desligar.
Future<void> tapPower(WidgetTester t) => tapKey(t, LumoraKeys.powerButton);

/// Texto do widget com [key] (por exemplo "42%").
String textOf(WidgetTester t, Key key) =>
    t.widget<Text>(find.byKey(key)).data ?? '';

/// Valor inteiro de um texto "42%".
int percentOf(WidgetTester t, Key key) =>
    int.parse(textOf(t, key).replaceAll('%', ''));

/// Valor atual de um slider da tela.
double sliderValue(WidgetTester t, Key key) =>
    t.widget<Slider>(find.byKey(key)).value;

// ---------------------------------------------------------------------------
// Horários relativos a "agora" (o aparelho não deixa mudar o relógio)
// ---------------------------------------------------------------------------

int nowMinutes() {
  final n = DateTime.now();
  return n.hour * 60 + n.minute;
}

int wrapDay(int minutes) => ((minutes % 1440) + 1440) % 1440;

/// Define a janela do automático como [before] minutos atrás até [after] à
/// frente (ou o contrário, para ficar fora da janela, com valores negativos).
Future<({int start, int end})> setWindow(
  FilterController c, {
  required int before,
  required int after,
}) async {
  final start = wrapDay(nowMinutes() - before);
  final end = wrapDay(nowMinutes() + after);
  await c.setStart(start);
  await c.setEnd(end);
  return (start: start, end: end);
}

String hhmm(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
