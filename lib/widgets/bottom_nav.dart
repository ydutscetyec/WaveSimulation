import 'package:flutter/material.dart';

import '../theme/design.dart';
import '../theme/wave_theme.dart';
import 'motion.dart';

class NavDest {
  const NavDest(this.icon, this.label);
  final IconData icon;
  final String label;
}

/// Floating pill nav. The selected item expands to show its label; the rest
/// stay icon-only, which is what keeps four destinations comfortable at
/// 320 dp without truncating anything.
class WaveBottomNav extends StatelessWidget {
  const WaveBottomNav({
    super.key,
    required this.destinations,
    required this.index,
    required this.onSelect,
  });

  final List<NavDest> destinations;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final b = Theme.of(context).brightness;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(D.rPill),
            border: Border.all(color: fade(c.stroke, 0.9)),
            boxShadow: D.lift(c, b, strength: 1.3),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < destinations.length; i++)
                _Item(
                  dest: destinations[i],
                  selected: i == index,
                  onTap: () => onSelect(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.dest,
    required this.selected,
    required this.onTap,
  });

  final NavDest dest;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return PressableScale(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(D.rPill),
        child: InkWell(
          borderRadius: BorderRadius.circular(D.rPill),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: selected ? 16 : 14,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: selected ? c.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(D.rPill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  dest.icon,
                  size: 21,
                  color: selected ? c.onAccent : c.textTertiary,
                ),
                if (selected) ...[
                  const SizedBox(width: 7),
                  Text(
                    dest.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                      color: c.onAccent,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
