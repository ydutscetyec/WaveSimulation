import 'package:flutter/material.dart';

import 'wave_theme.dart';

/// Shape, depth and spacing tokens for the dashboard look.
///
/// Colour lives in WaveColors; everything that is not colour lives here, so
/// a card drawn on any of the four skins has the same geometry and only its
/// palette changes.
class D {
  const D._();

  // Radii. Large and consistent is the whole character of this design: a
  // 10 px corner anywhere would read as a different app.
  static const double rCard = 26;
  static const double rTile = 22;
  static const double rPill = 999;
  static const double rThumb = 18;

  // Spacing scale. Everything is a multiple of 4; gaps below 10 look
  // cramped at this radius.
  static const double gap = 12;
  static const double gapLg = 18;
  static const double pad = 18;
  static const double screenPad = 18;

  /// Soft lift under cards. Shadows only exist on light surfaces — on a navy
  /// background a drop shadow is invisible, so dark skins separate cards with
  /// a hairline border instead.
  static List<BoxShadow> lift(WaveColors c, Brightness b, {double strength = 1}) {
    if (b == Brightness.dark) return const [];
    return [
      BoxShadow(
        color: fade(const Color(0xFF0B2B45), 0.07 * strength),
        blurRadius: 22 * strength,
        offset: Offset(0, 8 * strength),
      ),
      BoxShadow(
        color: fade(const Color(0xFF0B2B45), 0.04 * strength),
        blurRadius: 4,
        offset: const Offset(0, 1),
      ),
    ];
  }

  /// The standard card surface.
  static BoxDecoration card(
    BuildContext context, {
    Color? color,
    double radius = rCard,
    Color? border,
    double strength = 1,
  }) {
    final c = context.c;
    final b = Theme.of(context).brightness;
    return BoxDecoration(
      color: color ?? c.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: border ?? (b == Brightness.dark ? c.stroke : fade(c.stroke, 0.5)),
        width: 1,
      ),
      boxShadow: lift(c, b, strength: strength),
    );
  }

  /// The saturated hero band — the one place a gradient is allowed.
  static BoxDecoration hero(BuildContext context) {
    final c = context.c;
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [c.heroStart, c.heroEnd],
      ),
      borderRadius: BorderRadius.circular(rCard),
      boxShadow: [
        BoxShadow(
          color: fade(c.heroStart, 0.35),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  /// Tinted inset panel used behind thumbnails and icons.
  static BoxDecoration inset(BuildContext context, {double radius = rThumb}) {
    final c = context.c;
    return BoxDecoration(
      color: c.surfaceAlt,
      borderRadius: BorderRadius.circular(radius),
    );
  }
}
