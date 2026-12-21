import 'package:flutter/material.dart';

import '../core/keys.dart';
import '../core/theme.dart';
import 'glass_card.dart';

/// Mostra o nível calculado agora pelo ajuste inteligente.
class SmartCard extends StatelessWidget {
  const SmartCard({
    super.key,
    required this.filter,
    required this.dim,
    required this.showing,
  });

  final int filter;
  final int dim;
  final bool showing;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      key: LumoraKeys.smartCard,
      borderColor: LumoraColors.amber.withValues(alpha: .35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: LumoraColors.amber),
              SizedBox(width: 10),
              Text('Ajuste inteligente',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: _Stat(
                      valueKey: LumoraKeys.smartFilterValue,
                      label: 'Luz azul reduzida',
                      value: showing ? '$filter%' : '—')),
              Expanded(
                  child: _Stat(
                      valueKey: LumoraKeys.smartDimValue,
                      label: 'Tela escurecida',
                      value: showing ? '$dim%' : '—')),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Começa suave ao entardecer, aumenta até a madrugada e desce na '
            'última hora. Reduz cor e brilho juntos, que é o que mostra '
            'efeito no sono, sem passar do ponto em que a leitura cansa.',
            style: TextStyle(fontSize: 12.5, color: Colors.white60, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.valueKey});

  final Key? valueKey;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white60)),
        const SizedBox(height: 2),
        Text(
          value,
          key: valueKey,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: LumoraColors.amber,
          ),
        ),
      ],
    );
  }
}
