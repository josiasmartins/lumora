import 'package:flutter/services.dart';

/// Ponte com o código nativo Android que desenha o filtro sobre a tela.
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

  /// Abre a tela de informacoes do app (caminho alternativo para a permissao).
  Future<void> openAppDetails() => _channel.invokeMethod('abrirDetalhesApp');

  Future<void> apply({required int filter, required int dim}) =>
      _channel.invokeMethod('aplicar', {'filtro': filter, 'escurecer': dim});

  Future<void> stop() => _channel.invokeMethod('parar');
}
