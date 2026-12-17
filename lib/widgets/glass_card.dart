import 'package:flutter/material.dart';

/// Cartão translúcido usado como base dos blocos da tela.
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.borderColor});

  final Widget child;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: .06),
        border: Border.all(
          color: borderColor ?? Colors.white.withValues(alpha: .08),
        ),
      ),
      child: child,
    );
  }
}
