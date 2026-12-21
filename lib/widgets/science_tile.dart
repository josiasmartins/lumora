import 'package:flutter/material.dart';

import '../core/keys.dart';
import '../core/theme.dart';
import 'glass_card.dart';

/// Atalho para a folha "O que a ciência diz?".
class ScienceTile extends StatelessWidget {
  const ScienceTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: LumoraKeys.scienceTile,
      onTap: onTap,
      child: const GlassCard(
        child: Row(
          children: [
            Icon(Icons.science_rounded, color: LumoraColors.amber),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'O que a ciência diz?',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Sono, olhos e pele — com fontes',
                    style: TextStyle(fontSize: 12, color: Colors.white60),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}
