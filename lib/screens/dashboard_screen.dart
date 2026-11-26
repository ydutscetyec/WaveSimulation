import 'package:flutter/material.dart';

import '../models/simulation_state.dart';
import '../theme/design.dart';
import '../theme/wave_theme.dart';
import '../widgets/dashboard.dart';
import '../widgets/motion.dart';
import 'about_screen.dart';
import 'challenge_screen.dart';
import 'concepts_screen.dart';
import 'experiments/diffraction_screen.dart';
import 'experiments/doppler_screen.dart';
import 'experiments/echo_screen.dart';
import 'experiments/em_wave_screen.dart';
import 'experiments/fundamentals_screen.dart';
import 'experiments/interference_screen.dart';
import 'experiments/optics_screen.dart';
import 'experiments/polarization_screen.dart';
import 'experiments/reflection_screen.dart';
import 'experiments/resonance_screen.dart';
import 'experiments/standing_wave_screen.dart';
import 'experiments/string_wave_screen.dart';
import 'experiments/transverse_longitudinal_screen.dart';
import 'experiments/vacuum_screen.dart';
import 'experiments/wave_speed_screen.dart';
import 'materials_screen.dart';
import 'simulation_screen.dart';

/// One experiment, as the grid sees it.
class _Module {
  const _Module(this.title, this.kind, this.group, this.builder, {this.tag});

  final String title;
  final ThumbKind kind;
  final String group;
  final Widget Function() builder;
  final String? tag;
}

final List<_Module> _modules = [
  _Module('Wave fundamentals', ThumbKind.sine, 'Basics',
      () => const FundamentalsScreen(), tag: 'START'),
  _Module('Transverse and longitudinal', ThumbKind.particles, 'Basics',
      () => const TransverseLongitudinalScreen()),
  _Module('Wave speed and the medium', ThumbKind.grid, 'Basics',
      () => const WaveSpeedScreen()),
  _Module('Sound simulation', ThumbKind.particles, 'Sound',
      () => const SimulationScreen(), tag: 'LIVE'),
  _Module('Wave on a string', ThumbKind.pulse, 'Strings',
      () => const StringWaveScreen()),
  _Module('Standing waves', ThumbKind.standing, 'Strings',
      () => const StandingWaveScreen()),
  _Module('Resonance', ThumbKind.sine, 'Strings',
      () => const ResonanceScreen()),
  _Module('Reflection', ThumbKind.pulse, 'Sound',
      () => const ReflectionScreen()),
  _Module('Echo', ThumbKind.rings, 'Sound', () => const EchoScreen()),
  _Module('Doppler effect', ThumbKind.rings, 'Sound',
      () => const DopplerScreen()),
  _Module('Interference', ThumbKind.rings, 'Sound',
      () => const InterferenceScreen()),
  _Module('Vacuum chamber', ThumbKind.grid, 'Sound',
      () => const VacuumScreen()),
  _Module('Refraction', ThumbKind.rays, 'Light', () => const OpticsScreen()),
  _Module('Diffraction', ThumbKind.beam, 'Light',
      () => const DiffractionScreen()),
  _Module('Electromagnetic waves', ThumbKind.sine, 'Light',
      () => const EmWaveScreen()),
  _Module('Polarisation', ThumbKind.beam, 'Light',
      () => const PolarizationScreen()),
];

const List<String> _groups = ['All', 'Basics', 'Sound', 'Strings', 'Light'];

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _group = 0;

  List<_Module> get _visible => _group == 0
      ? _modules
      : _modules.where((m) => m.group == _groups[_group]).toList();

  void _open(Widget screen) =>
      Navigator.push(context, wavePageRoute<void>(screen));

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final state = SimScope.of(context);

    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final lambda = state.wavelengthM;
        final visible = _visible;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
              D.screenPad, 8, D.screenPad, 108),
          children: [
            GreetingBar(
              greeting: 'Wave Lab',
              headline: 'See Sound.\nControl Waves.',
              actions: [
                IconSquare(
                  icon: Icons.palette_outlined,
                  tooltip: 'Change theme',
                  onTap: state.toggleTheme,
                ),
                const SizedBox(width: 8),
                IconSquare(
                  icon: Icons.info_outline,
                  tooltip: 'About',
                  onTap: () => _open(const AboutScreen()),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Live readouts from the simulation state, the way a smart-home
            // dashboard shows the current temperature.
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    value: state.frequency.toStringAsFixed(0),
                    unit: 'Hz',
                    label: 'Frequency',
                    icon: Icons.graphic_eq_rounded,
                    tone: c.accent,
                  ),
                ),
                const SizedBox(width: D.gap),
                Expanded(
                  child: StatTile(
                    value: lambda < 1
                        ? (lambda * 100).toStringAsFixed(0)
                        : lambda.toStringAsFixed(2),
                    unit: lambda < 1 ? 'cm' : 'm',
                    label: 'Wavelength',
                    icon: Icons.straighten_rounded,
                    tone: c.blue,
                  ),
                ),
                const SizedBox(width: D.gap),
                Expanded(
                  child: StatTile(
                    value: state.medium.speedMs.toStringAsFixed(0),
                    unit: 'm/s',
                    label: state.medium.name,
                    icon: Icons.speed_rounded,
                    tone: c.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: D.gap),

            HeroBanner(
              title: '${_modules.length} experiments',
              subtitle: 'Measure, compare, and see why',
              icon: Icons.science_rounded,
              badge: 'OPEN',
              onTap: () => _open(const SimulationScreen()),
            ),
            const SizedBox(height: D.gapLg),

            FilterPills(
              labels: _groups,
              selected: _group,
              onSelect: (i) => setState(() => _group = i),
            ),
            const SizedBox(height: D.gapLg),

            SectionHeader(
              visible.length == _modules.length
                  ? 'All experiments'
                  : '${_groups[_group]} experiments',
              trailing: Text(
                '${visible.length}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: c.textTertiary,
                ),
              ),
            ),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visible.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: D.gap,
                crossAxisSpacing: D.gap,
                mainAxisExtent: 154,
              ),
              itemBuilder: (context, i) {
                final m = visible[i];
                return Reveal(
                  index: i.clamp(0, 8),
                  child: ModuleCard(
                    title: m.title,
                    kind: m.kind,
                    tag: m.tag,
                    onTap: () => _open(m.builder()),
                  ),
                );
              },
            ),

            const SizedBox(height: D.gapLg),
            SectionHeader(
              'Reference',
              trailing: Text(
                'Materials and terms',
                style: TextStyle(fontSize: 13, color: c.textTertiary),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: ModuleCard(
                    title: 'Materials',
                    kind: ThumbKind.grid,
                    accent: c.blue,
                    onTap: () => _open(const MaterialsScreen()),
                  ),
                ),
                const SizedBox(width: D.gap),
                Expanded(
                  child: ModuleCard(
                    title: 'Concepts',
                    kind: ThumbKind.sine,
                    accent: c.blue,
                    onTap: () => _open(const ConceptsScreen()),
                  ),
                ),
                const SizedBox(width: D.gap),
                Expanded(
                  child: ModuleCard(
                    title: 'Challenges',
                    kind: ThumbKind.standing,
                    accent: c.amber,
                    onTap: () => _open(const ChallengeScreen()),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
