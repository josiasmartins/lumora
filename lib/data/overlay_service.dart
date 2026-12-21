import 'package:flutter/services.dart';

/// Situação atual do filtro, informada pelo lado nativo.
class OverlayStatus {
  const OverlayStatus({
    required this.showing,
    required this.filter,
    required this.dim,
  });

  const OverlayStatus.off()
      : showing = false,
        filter = 0,
        dim = 0;

  final bool showing;

  /// Redução de luz azul aplicada agora, de 0 a 100.
  final int filter;

  /// Escurecimento aplicado agora, de 0 a 80.
  final int dim;

  factory OverlayStatus.fromMap(Map<Object?, Object?>? map) {
    if (map == null) return const OverlayStatus.off();
    return OverlayStatus(
      showing: map['mostrando'] as bool? ?? false,
      filter: map['filtro'] as int? ?? 0,
      dim: map['escurecer'] as int? ?? 0,
    );
  }
}

/// Ponte com o código nativo Android que desenha o filtro sobre a tela
/// e executa o horário automático.
class OverlayService {
  OverlayService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('lumora/overlay');

  final MethodChannel _channel;

  /// `true` se o app pode exibir sobre outros apps.
  /// Fora do Android (sem implementação nativa) retorna `false`.
  Future<bool> hasPermission() async {
    try {
      return await _channel.invokeMethod<bool>('temPermissao') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> requestPermission() => _channel.invokeMethod('pedirPermissao');

  /// Abre a tela de informações do app (caminho alternativo para a permissão).
  Future<void> openAppDetails() => _channel.invokeMethod('abrirDetalhesApp');

  /// Envia toda a configuração e devolve a situação atual.
  Future<OverlayStatus> configure({
    required int filter,
    required int dim,
    required bool manual,
    required bool auto,
    required bool smart,
    required int startMinutes,
    required int endMinutes,
  }) async {
    final map = await _channel.invokeMethod<Map<Object?, Object?>>(
      'configurar',
      {
        'filtro': filter,
        'escurecer': dim,
        'manual': manual,
        'auto': auto,
        'inteligente': smart,
        'inicio': startMinutes,
        'fim': endMinutes,
      },
    );
    return OverlayStatus.fromMap(map);
  }

  /// No modo automático: liga ou desliga só até a próxima virada de horário.
  Future<OverlayStatus> toggleNow() async => OverlayStatus.fromMap(
      await _channel.invokeMethod<Map<Object?, Object?>>('alternarAgora'));

  /// Situação atual (considera o horário automático).
  Future<OverlayStatus> state() async {
    try {
      return OverlayStatus.fromMap(
          await _channel.invokeMethod<Map<Object?, Object?>>('estado'));
    } on MissingPluginException {
      return const OverlayStatus.off();
    }
  }

  /// Esconde o filtro por [duration] (ele volta sozinho). Usado ao abrir telas
  /// do sistema que recusam toques com um overlay por cima.
  Future<OverlayStatus> pause(Duration duration) async => OverlayStatus.fromMap(
      await _channel.invokeMethod<Map<Object?, Object?>>(
          'pausar', {'ms': duration.inMilliseconds}));

  /// Ajuste ao vivo enquanto o slider se move.
  Future<void> adjust({required int filter, required int dim}) =>
      _channel.invokeMethod('ajustar', {'filtro': filter, 'escurecer': dim});
}
