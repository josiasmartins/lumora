import 'package:flutter/services.dart';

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

  /// Envia toda a configuração e devolve se o filtro está aparecendo agora.
  Future<bool> configure({
    required int filter,
    required int dim,
    required bool manual,
    required bool auto,
    required int startMinutes,
    required int endMinutes,
  }) async {
    final showing = await _channel.invokeMethod<bool>('configurar', {
      'filtro': filter,
      'escurecer': dim,
      'manual': manual,
      'auto': auto,
      'inicio': startMinutes,
      'fim': endMinutes,
    });
    return showing ?? false;
  }

  /// No modo automático: liga ou desliga só até a próxima virada de horário.
  Future<bool> toggleNow() async =>
      await _channel.invokeMethod<bool>('alternarAgora') ?? false;

  /// Se o filtro está aparecendo agora (considera o horário automático).
  Future<bool> isShowing() async {
    try {
      return await _channel.invokeMethod<bool>('estado') ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Ajuste ao vivo enquanto o slider se move.
  Future<void> adjust({required int filter, required int dim}) =>
      _channel.invokeMethod('ajustar', {'filtro': filter, 'escurecer': dim});
}
