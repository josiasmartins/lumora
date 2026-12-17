import 'package:flutter/material.dart';

/// Combinação pré-definida de intensidade do filtro e escurecimento.
class Preset {
  const Preset({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.filter,
    required this.dim,
  });

  final String name;
  final String subtitle;
  final IconData icon;

  /// Redução de luz azul, de 0 a 100.
  final double filter;

  /// Escurecimento extra da tela, de 0 a 80.
  final double dim;

  static const all = [
    Preset(
      name: 'Entardecer',
      subtitle: 'Suave',
      icon: Icons.wb_twilight_rounded,
      filter: 25,
      dim: 0,
    ),
    Preset(
      name: 'Leitura',
      subtitle: 'Equilibrado',
      icon: Icons.menu_book_rounded,
      filter: 50,
      dim: 10,
    ),
    Preset(
      name: 'Madrugada',
      subtitle: 'Intenso',
      icon: Icons.bedtime_rounded,
      filter: 75,
      dim: 30,
    ),
  ];
}
