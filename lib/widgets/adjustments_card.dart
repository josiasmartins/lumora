import 'package:flutter/material.dart';

import '../controllers/filter_controller.dart';
import '../core/keys.dart';
import 'glass_card.dart';
import 'labeled_slider.dart';

/// Sliders manuais de luz azul e escurecimento (aplicam ao vivo).
class AdjustmentsCard extends StatelessWidget {
  const AdjustmentsCard({super.key, required this.controller});

  final FilterController controller;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          LabeledSlider(
            sliderKey: LumoraKeys.filterSlider,
            valueKey: LumoraKeys.filterValue,
            title: 'Redução de luz azul',
            icon: Icons.filter_drama_rounded,
            value: controller.filter,
            max: 100,
            onChanged: controller.setFilter,
            onChangeEnd: controller.commit,
          ),
          const Divider(height: 28, color: Colors.white12),
          LabeledSlider(
            sliderKey: LumoraKeys.dimSlider,
            valueKey: LumoraKeys.dimValue,
            title: 'Escurecer tela',
            icon: Icons.brightness_4_rounded,
            value: controller.dim,
            max: 80,
            onChanged: controller.setDim,
            onChangeEnd: controller.commit,
          ),
        ],
      ),
    );
  }
}
