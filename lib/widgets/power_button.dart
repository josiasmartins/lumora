import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/keys.dart';
import '../core/theme.dart';

/// Botão circular grande que liga/desliga o filtro.
class PowerButton extends StatelessWidget {
  const PowerButton({
    super.key,
    required this.active,
    required this.label,
    required this.onTap,
  });

  final bool active;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Semantics(
          button: true,
          toggled: active,
          label: 'Filtro de luz azul',
          child: GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              onTap();
            },
            child: AnimatedContainer(
              key: LumoraKeys.powerButton,
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: active
                    ? LumoraColors.accentGradient
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: .10),
                          Colors.white.withValues(alpha: .04),
                        ],
                      ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: active ? 0 : .15),
                  width: 1.5,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: LumoraColors.orange.withValues(alpha: .55),
                          blurRadius: 60,
                          spreadRadius: 6,
                        ),
                      ]
                    : const [],
              ),
              child: Icon(
                active
                    ? Icons.wb_twilight_rounded
                    : Icons.power_settings_new_rounded,
                size: 72,
                color: active ? Colors.white : Colors.white70,
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            label,
            key: ValueKey(label),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: active ? LumoraColors.amber : Colors.white70,
            ),
          ),
        ),
      ],
    );
  }
}
