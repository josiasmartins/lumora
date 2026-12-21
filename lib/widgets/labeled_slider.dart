import 'package:flutter/material.dart';

import '../core/theme.dart';

class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.max,
    required this.onChanged,
    required this.onChangeEnd,
    this.sliderKey,
    this.valueKey,
  });

  final String title;
  final IconData icon;
  final double value;
  final double max;
  final ValueChanged<double> onChanged;
  final VoidCallback onChangeEnd;
  final Key? sliderKey;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: LumoraColors.amber),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${value.round()}%',
              key: valueKey,
              style: const TextStyle(
                color: LumoraColors.amber,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ],
        ),
        Slider(
          key: sliderKey,
          value: value,
          max: max,
          semanticFormatterCallback: (v) => '${v.round()} por cento',
          onChanged: onChanged,
          onChangeEnd: (_) => onChangeEnd(),
        ),
      ],
    );
  }
}
