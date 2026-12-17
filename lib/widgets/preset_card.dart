import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme.dart';
import '../models/preset.dart';

class PresetCard extends StatelessWidget {
  const PresetCard({
    super.key,
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final Preset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Ambiente ${preset.name}',
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: selected
                ? LumoraColors.amber.withValues(alpha: .18)
                : Colors.white.withValues(alpha: .06),
            border: Border.all(
              color: selected
                  ? LumoraColors.amber
                  : Colors.white.withValues(alpha: .08),
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                preset.icon,
                size: 28,
                color: selected ? LumoraColors.amber : Colors.white70,
              ),
              const SizedBox(height: 8),
              Text(
                preset.name,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                preset.subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: .55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
