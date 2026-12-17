import 'dart:async';

import 'package:flutter/material.dart';

import '../controllers/filter_controller.dart';
import '../core/theme.dart';
import '../models/preset.dart';
import '../widgets/app_header.dart';
import '../widgets/glass_card.dart';
import '../widgets/labeled_slider.dart';
import '../widgets/permission_banner.dart';
import '../widgets/permission_guide.dart';
import '../widgets/power_button.dart';
import '../widgets/preset_card.dart';
import '../core/time_format.dart';
import '../widgets/schedule_card.dart';
import '../widgets/smart_card.dart';
import 'science_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final FilterController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  FilterController get _c => widget.controller;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _c.addListener(_showErrorIfAny);
    // O horário automático pode virar com o app aberto.
    _clock = Timer.periodic(const Duration(seconds: 20), (_) => _c.refreshState());
  }

  @override
  void dispose() {
    _clock?.cancel();
    _c.removeListener(_showErrorIfAny);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // O usuário pode ter concedido a permissão nas configurações do sistema.
    if (state == AppLifecycleState.resumed) {
      _c.refreshPermission();
      _c.refreshState();
    }
  }

  Future<void> _askPermission() async {
    final choice = await showPermissionGuide(context);
    switch (choice) {
      case PermissionChoice.list:
        await _c.requestPermission();
      case PermissionChoice.appDetails:
        await _c.openAppDetails();
      case null:
        break;
    }
  }

  String _powerLabel() {
    if (!_c.auto) return _c.active ? 'Filtro ativo' : 'Toque para ativar';
    return _c.active
        ? 'Ativo até ${formatMinutes(_c.endMinutes)}'
        : 'Liga às ${formatMinutes(_c.startMinutes)}';
  }

  Future<void> _onPowerTap() async {
    if (!_c.active && !_c.hasPermission) {
      await _askPermission();
    } else {
      await _c.toggle();
    }
  }

  void _showErrorIfAny() {
    final msg = _c.error;
    if (msg == null || !mounted) return;
    _c.clearError();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LumoraColors.backgroundGradient,
        ),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: _c,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                const AppHeader(),
                if (!_c.hasPermission) ...[
                  const SizedBox(height: 16),
                  PermissionBanner(onAllow: _askPermission),
                ],
                const SizedBox(height: 28),
                Center(
                  child: PowerButton(
                    active: _c.active,
                    label: _powerLabel(),
                    onTap: _onPowerTap,
                  ),
                ),
                const SizedBox(height: 32),
                if (!_c.usesSmart) ...[
                  _PresetsSection(controller: _c),
                  const SizedBox(height: 16),
                ],
                if (_c.usesSmart)
                  SmartCard(
                    filter: _c.appliedFilter,
                    dim: _c.appliedDim,
                    showing: _c.active,
                  )
                else
                  _AdjustmentsCard(controller: _c),
                const SizedBox(height: 16),
                ScheduleCard(
                  enabled: _c.auto,
                  startMinutes: _c.startMinutes,
                  endMinutes: _c.endMinutes,
                  smart: _c.smart,
                  onToggle: _c.setAuto,
                  onSmartToggle: _c.setSmart,
                  onStartChanged: _c.setStart,
                  onEndChanged: _c.setEnd,
                ),
                const SizedBox(height: 16),
                _ScienceTile(onTap: () => showScienceSheet(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetsSection extends StatelessWidget {
  const _PresetsSection({required this.controller});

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

class _AdjustmentsCard extends StatelessWidget {
  const _AdjustmentsCard({required this.controller});

  final FilterController controller;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        children: [
          LabeledSlider(
            title: 'Redução de luz azul',
            icon: Icons.filter_drama_rounded,
            value: controller.filter,
            max: 100,
            onChanged: controller.setFilter,
            onChangeEnd: controller.commit,
          ),
          const Divider(height: 28, color: Colors.white12),
          LabeledSlider(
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

class _ScienceTile extends StatelessWidget {
  const _ScienceTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: const GlassCard(
        child: Row(
          children: [
            Icon(Icons.science_rounded, color: LumoraColors.amber),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'O que a ciência diz?',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Sono, olhos e pele — com fontes',
                    style: TextStyle(fontSize: 12, color: Colors.white60),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.white54),
          ],
        ),
      ),
    );
  }
}
