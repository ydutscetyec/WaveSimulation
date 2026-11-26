import 'dart:math' as math;

// foundation, not material: this Flutter version does not re-export
// ValueListenable from material.dart.
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme/wave_theme.dart';

/// Shared motion for the app. Three rules hold everywhere here:
///
///  * Motion is short. Nothing takes longer than 420 ms, because a student
///    tapping through six experiments should never wait on an animation.
///  * Motion never moves the simulation. Decoration animates; a wave canvas
///    is driven only by its own solver clock.
///  * Nothing animates on a loop in the background of a screen whose job is
///    measurement. The backdrop is opt-in for exactly that reason.

/// Presses in slightly when touched. Gives every tappable surface the same
/// physical feedback instead of only the ones with ink ripples.
///
/// Uses Listener, not GestureDetector, on purpose. A GestureDetector here
/// would enter the gesture arena against the child's InkWell; exactly one tap
/// recognizer wins, so either the ripple or the scale would be cancelled.
/// Raw pointer events sit outside the arena, so both run.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.scale = 0.972,
    this.enabled = true,
  });

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades and lifts its child into place, staggered by [index].
///
/// Deliberately a one-shot on mount rather than a scroll-position listener:
/// a reveal that re-triggers every time an item scrolls back into view gets
/// irritating fast, and tying opacity to scroll offset means rebuilding the
/// list on every frame of a drag.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 18,
    this.stagger = const Duration(milliseconds: 55),
  });

  final Widget child;
  final int index;
  final double offsetY;
  final Duration stagger;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final Animation<double> _curve =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    final delay = widget.stagger * widget.index;
    if (delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) => Opacity(
        opacity: _curve.value,
        child: Transform.translate(
          offset: Offset(0, (1 - _curve.value) * widget.offsetY),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// Slow layered swell behind a screen, with optional parallax.
///
/// Four sine layers at different wavelengths and rates. It is background
/// texture, not a physics display, and it says so: the layers do not obey
/// v = f lambda and are not meant to be read as a wave.
class OceanBackdrop extends StatefulWidget {
  const OceanBackdrop({
    super.key,
    this.scroll,
    this.opacity = 1.0,
    this.running = true,
  });

  /// Scroll offset in pixels; layers drift at different fractions of it.
  final ValueListenable<double>? scroll;
  final double opacity;
  final bool running;

  @override
  State<OceanBackdrop> createState() => _OceanBackdropState();
}

class _OceanBackdropState extends State<OceanBackdrop>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _phase = ValueNotifier<double>(0);
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    var dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (!widget.running) return;
    if (dt <= 0 || dt > 0.1) dt = 1 / 60;
    _phase.value = (_phase.value + dt * 0.35) % (2 * math.pi);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _phase.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final scroll = widget.scroll;
    return IgnorePointer(
      child: CustomPaint(
        painter: _BackdropPainter(
          repaint: scroll == null
              ? _phase
              : Listenable.merge(<Listenable>[_phase, scroll]),
          phase: _phase,
          scroll: scroll,
          colors: c,
          opacity: widget.opacity,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter({
    required Listenable repaint,
    required this.phase,
    required this.scroll,
    required this.colors,
    required this.opacity,
  }) : super(repaint: repaint);

  final ValueNotifier<double> phase;
  final ValueListenable<double>? scroll;
  final WaveColors colors;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;
    final t = phase.value;
    final off = scroll?.value ?? 0.0;

    for (var layer = 0; layer < 4; layer++) {
      // Each layer drifts at its own fraction of the scroll, which is what
      // reads as depth.
      final parallax = off * (0.10 + layer * 0.07);
      final amp = 20.0 + layer * 13;
      final baseY = h * (0.52 + layer * 0.13) - parallax;
      if (baseY > h + amp) continue;

      final k = 2 * math.pi / (w * (0.85 + layer * 0.4));
      final path = Path()..moveTo(0, baseY);
      for (var x = 0.0; x <= w; x += 8) {
        path.lineTo(x, baseY + amp * math.sin(k * x - t * (1 + layer * 0.35)));
      }
      path
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..color = fade(
            layer.isEven ? colors.accent : colors.blue,
            (0.055 - layer * 0.008) * opacity,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter old) =>
      old.colors != colors || old.opacity != opacity;
}

/// Page transition used for every route: a short fade with a small rise.
/// A horizontal slide would fight the waves, which all travel sideways.
Route<T> wavePageRoute<T>(Widget page, {RouteSettings? settings}) {
  return PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved =
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
