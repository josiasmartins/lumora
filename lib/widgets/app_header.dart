import 'package:flutter/material.dart';

import '../core/theme.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LumoraColors.accentGradient,
          ),
          child: const Icon(Icons.wb_sunny_rounded, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lumora',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .5,
                ),
              ),
              Text(
                'Noites mais confortáveis para os seus olhos',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Colors.white.withValues(alpha: .6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
