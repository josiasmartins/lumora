import 'package:flutter/material.dart';

import '../core/keys.dart';
import '../core/theme.dart';
import '../core/time_format.dart';
import 'glass_card.dart';

/// Cartão do modo automático: liga e desliga o filtro por horário.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    super.key,
    required this.enabled,
    required this.smart,
    required this.startMinutes,
    required this.endMinutes,
    required this.onToggle,
    required this.onSmartToggle,
    required this.onStartChanged,
    required this.onEndChanged,
  });

  final bool enabled;
  final bool smart;
  final int startMinutes;
  final int endMinutes;
  final ValueChanged<bool> onToggle;
  final ValueChanged<bool> onSmartToggle;
  final ValueChanged<int> onStartChanged;
  final ValueChanged<int> onEndChanged;

  Future<void> _pick(
    BuildContext context,
    int current,
    ValueChanged<int> onChanged,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) onChanged(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_rounded, color: LumoraColors.amber),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Automático por horário',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    SizedBox(height: 2),
                    Text('Liga e desliga sozinho',
                        style: TextStyle(fontSize: 12, color: Colors.white60)),
                  ],
                ),
              ),
              Switch(
                key: LumoraKeys.autoSwitch,
                value: enabled,
                onChanged: onToggle,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _TimeTile(
                  key: LumoraKeys.startTile,
                  label: 'Liga às',
                  minutes: startMinutes,
                  enabled: enabled,
                  onTap: () => _pick(context, startMinutes, onStartChanged),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TimeTile(
                  key: LumoraKeys.endTile,
                  label: 'Desliga às',
                  minutes: endMinutes,
                  enabled: enabled,
                  onTap: () => _pick(context, endMinutes, onEndChanged),
                ),
              ),
            ],
          ),
          const Divider(height: 28, color: Colors.white12),
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: LumoraColors.amber),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ajuste inteligente',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    SizedBox(height: 2),
                    Text('Intensidade sobe aos poucos e desce ao amanhecer',
                        style: TextStyle(fontSize: 12, color: Colors.white60)),
                  ],
                ),
              ),
              Switch(
                key: LumoraKeys.smartSwitch,
                value: smart,
                onChanged: enabled ? onSmartToggle : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    super.key,
    required this.label,
    required this.minutes,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final int minutes;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label ${formatMinutes(minutes)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Opacity(
          opacity: enabled ? 1 : .5,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withValues(alpha: .06),
              border: Border.all(color: Colors.white.withValues(alpha: .08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 12, color: Colors.white60)),
                const SizedBox(height: 2),
                Text(
                  formatMinutes(minutes),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: LumoraColors.amber,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
