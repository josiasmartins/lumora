import 'package:flutter/material.dart';

import '../core/keys.dart';

import '../core/theme.dart';

enum PermissionChoice { list, appDetails }

/// Explica, passo a passo, como liberar "Exibir sobre outros apps".
/// Em alguns aparelhos (como Xiaomi) o sistema abre uma lista com todos os
/// apps, e não existe "selecionar todos": é preciso ativar só o Lumora.
Future<PermissionChoice?> showPermissionGuide(BuildContext context) {
  return showDialog<PermissionChoice>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: LumoraColors.sheet,
      title: const Text('Liberar o filtro na tela'),
      content: const Text(
        'O Android pede essa permissão uma vez, e só para o Lumora.\n\n'
        '1. Toque em "Abrir lista".\n'
        '2. Procure por Lumora e toque nele.\n'
        '3. Ative "Permitir exibição sobre outros apps".\n'
        '4. Volte ao Lumora.\n\n'
        'Se a lista não mostrar o Lumora, use "Detalhes do app" e procure '
        'em Permissões, Outras permissões.',
        style: TextStyle(height: 1.4),
      ),
      actions: [
        TextButton(
          key: LumoraKeys.guideAppDetails,
          onPressed: () => Navigator.pop(context, PermissionChoice.appDetails),
          child: const Text('Detalhes do app'),
        ),
        FilledButton(
          key: LumoraKeys.guideOpenList,
          onPressed: () => Navigator.pop(context, PermissionChoice.list),
          child: const Text('Abrir lista'),
        ),
      ],
    ),
  );
}
