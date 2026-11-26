import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/design.dart';
import '../theme/wave_theme.dart';
import 'motion.dart';

/// The dashboard vocabulary: greeting row, hero banner, stat tiles, filter
/// pills, and the card grid. Every screen draws from these, so the look is
/// one decision rather than forty-five.

/// Avatar + greeting + trailing icon buttons.
class GreetingBar extends StatelessWidget {
  const GreetingBar({
    super.key,
    required this.greeting,
    required this.headline,
    this.actions = const [],
  });

  final String greeting;
  final String headline;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [c.heroStart, c.heroEnd],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.waves_rounded, color: c.onAccent, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                greeting,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: c.textTertiary,
                ),
              ),
            ),
            ...actions,
          ],
        ),
        const SizedBox(height: 14),
        Text(
          headline,
          style: TextStyle(
            fontSize: 27,
            height: 1.18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: c.textPrimary,
          ),
        ),
      ],
    );
  }
}

/// Small square icon button used in the top row.
class IconSquare extends StatelessWidget {
  const IconSquare({super.key, required this.icon, required this.onTap, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final button = PressableScale(
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: fade(c.stroke, 0.8)),
            ),
            child: Icon(icon, size: 20, color: c.textSecondary),
          ),
        ),
      ),
    );
    return tooltip == null
        ? button
        : Tooltip(message: tooltip!, child: button);
  }
}

/// The saturated banner. One per screen, at most.
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.badge,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return PressableScale(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(D.rCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(D.rCard),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: D.hero(context),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: fade(c.onAccent, 0.22),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: c.onAccent, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: c.onAccent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: fade(c.onAccent, 0.88),
                        ),
                      ),
                    ],
                  ),
                ),
                if (badge != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: fade(c.onAccent, 0.22),
                      borderRadius: BorderRadius.circular(D.rPill),
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: c.onAccent,
                      ),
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

/// The "5/8 Device Active" tile: one big number, one quiet label.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.unit,
    this.icon,
    this.tone,
  });

  final String value;
  final String label;
  final String? unit;
  final IconData? icon;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final col = tone ?? c.textPrimary;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: D.card(context, radius: D.rTile),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: fade(col, 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: col),
            ),
            const SizedBox(height: 12),
          ],
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: col,
                  ),
                ),
                if (unit != null) ...[
                  const SizedBox(width: 3),
                  Text(
                    unit!,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: fade(col, 0.75),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(fontSize: 13, color: c.textTertiary),
          ),
        ],
      ),
    );
  }
}

/// Pill filter row, like the Living Room / Kitchen chips.
class FilterPills extends StatelessWidget {
  const FilterPills({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: labels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, i) {
          final sel = i == selected;
          return PressableScale(
            child: Material(
              color: sel ? c.textPrimary : c.surface,
              borderRadius: BorderRadius.circular(D.rPill),
              child: InkWell(
                borderRadius: BorderRadius.circular(D.rPill),
                onTap: () => onSelect(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(D.rPill),
                    border: Border.all(
                      color: sel ? c.textPrimary : fade(c.stroke, 0.9),
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: sel ? c.surface : c.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// What a module card draws in its thumbnail well.
enum ThumbKind { sine, pulse, rings, rays, particles, standing, grid, beam }

/// Grid card: thumbnail well, title, status pill. The device card of the
/// reference, with a wave where the product photo was.
class ModuleCard extends StatelessWidget {
  const ModuleCard({
    super.key,
    required this.title,
    required this.kind,
    required this.onTap,
    this.tag,
    this.accent,
  });

  final String title;
  final ThumbKind kind;
  final VoidCallback onTap;
  final String? tag;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final col = accent ?? c.accent;
    return PressableScale(
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(D.rCard),
        child: InkWell(
          borderRadius: BorderRadius.circular(D.rCard),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: D.card(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                    if (tag != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: fade(col, 0.13),
                          borderRadius: BorderRadius.circular(D.rPill),
                        ),
                        child: Text(
                          tag!,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: col,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(D.rThumb),
                  child: SizedBox(
                    // 64, not 74: a two-line title at the maximum allowed
                    // text scale needs 143 px of the card's 154.
                    height: 64,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: ThumbPainter(kind: kind, colors: c, accent: col),
                    ),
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

/// Small static drawings for the card wells. Deliberately not animated:
/// fifteen running tickers behind a scrolling grid would cost far more than
/// the picture is worth, and these are labels, not instruments.
class ThumbPainter extends CustomPainter {
  const ThumbPainter({
    required this.kind,
    required this.colors,
    required this.accent,
  });

  final ThumbKind kind;
  final WaveColors colors;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = colors.canvasTop,
    );
    final mid = h / 2;
    final stroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final faint = Paint()
      ..color = fade(accent, 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    switch (kind) {
      case ThumbKind.sine:
        _curve(canvas, w, (u) => math.sin(u * 3 * math.pi), mid, h * 0.26, stroke);
      case ThumbKind.pulse:
        _curve(
          canvas,
          w,
          (u) => math.exp(-math.pow(((u - 0.42) * 6), 2).toDouble()) *
              math.sin((u - 0.42) * 14),
          mid,
          h * 0.32,
          stroke,
        );
      case ThumbKind.standing:
        _curve(canvas, w, (u) => math.sin(u * 3 * math.pi), mid, h * 0.26, stroke);
        _curve(canvas, w, (u) => -math.sin(u * 3 * math.pi), mid, h * 0.26, faint);
        for (var i = 0; i <= 3; i++) {
          canvas.drawCircle(
            Offset(i / 3 * w, mid),
            2.6,
            Paint()..color = colors.compression,
          );
        }
      case ThumbKind.rings:
        for (var i = 1; i <= 4; i++) {
          canvas.drawCircle(
            Offset(w * 0.3, mid),
            i * h * 0.17,
            i.isOdd ? stroke : faint,
          );
        }
      case ThumbKind.rays:
        canvas.drawLine(Offset(0, mid), Offset(w, mid), faint);
        canvas.drawLine(Offset(w * 0.18, h * 0.1), Offset(w * 0.5, mid), stroke);
        canvas.drawLine(
          Offset(w * 0.5, mid),
          Offset(w * 0.86, h * 0.92),
          Paint()
            ..color = colors.compression
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round,
        );
      case ThumbKind.beam:
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(
            Offset(0, mid - 9 + i * 9),
            Offset(w, mid - 9 + i * 9),
            i == 1 ? stroke : faint,
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(w * 0.52, h * 0.12, 7, h * 0.76),
          Paint()..color = fade(colors.compression, 0.8),
        );
      case ThumbKind.grid:
        for (var i = 1; i < 5; i++) {
          canvas.drawLine(Offset(i / 5 * w, 6), Offset(i / 5 * w, h - 6), faint);
        }
        _curve(canvas, w, (u) => math.sin(u * 2 * math.pi), mid, h * 0.24, stroke);
      case ThumbKind.particles:
        final k = 2 * math.pi / (w * 0.42);
        for (var row = 0; row < 4; row++) {
          final y = h * 0.22 + row * h * 0.19;
          for (var i = 0; i < 26; i++) {
            final x = i / 25 * w;
            final s = 5.0 * math.sin(k * x);
            final t = (math.cos(k * x) + 1) / 2;
            canvas.drawCircle(
              Offset(x + s, y),
              1.4 + 1.5 * t,
              Paint()
                ..color = Color.lerp(colors.rarefaction, colors.compression, t) ??
                    accent,
            );
          }
        }
    }
  }

  void _curve(Canvas canvas, double w, double Function(double) f, double mid,
      double amp, Paint paint) {
    final path = Path();
    for (var i = 0; i <= w.toInt(); i += 2) {
      final u = i / w;
      final y = mid - f(u) * amp;
      if (i == 0) {
        path.moveTo(0, y);
      } else {
        path.lineTo(i.toDouble(), y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ThumbPainter old) =>
      old.kind != kind || old.colors != colors || old.accent != accent;
}

/// Section heading with an optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: c.textPrimary,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
