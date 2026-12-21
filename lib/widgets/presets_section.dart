import 'package:flutter/material.dart';

import '../controllers/filter_controller.dart';
import '../core/keys.dart';
import '../models/preset.dart';
import 'preset_card.dart';

/// Linha com os ambientes prontos (Entardecer, Leitura, Madrugada).
class PresetsSection extends StatelessWidget {
  const PresetsSection({super.key, required this.controller});

  final FilterController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ambientes',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final p in Preset.all) ...[
              Expanded(
                child: PresetCard(
                  key: LumoraKeys.preset(p.name),
                  preset: p,
                  selected: controller.isPresetSelected(p),
                  onTap: () => controller.selectPreset(p),
                ),
              ),
              if (p != Preset.all.last) const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    );
  }
}
