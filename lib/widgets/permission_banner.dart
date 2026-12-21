import 'package:flutter/material.dart';

import '../core/keys.dart';
import '../core/theme.dart';
import 'glass_card.dart';

class PermissionBanner extends StatelessWidget {
  const PermissionBanner({super.key, required this.onAllow});

  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      key: LumoraKeys.permissionBanner,
      borderColor: LumoraColors.amber.withValues(alpha: .5),
      child: Row(
        children: [
          const Icon(Icons.lock_open_rounded, color: LumoraColors.amber),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Permita "Exibir sobre outros apps" para o filtro cobrir todo o celular.',
              style: TextStyle(fontSize: 13),
            ),
          ),
          TextButton(
              key: LumoraKeys.permissionAllow,
              onPressed: onAllow, child: const Text('Permitir')),
        ],
      ),
    );
  }
}
