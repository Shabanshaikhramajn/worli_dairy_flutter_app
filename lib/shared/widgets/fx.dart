import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/money.dart';

/// Reusable animation + illustration widgets. Only Flutter's built-in animation classes are used.

/// Fades and slides a child in when it first appears. Use [delayMs] to stagger a list.
class FadeSlide extends StatelessWidget {
  const FadeSlide({super.key, required this.child, this.delayMs = 0, this.dy = 22});
  final Widget child;
  final int delayMs;
  final double dy;

  @override
  Widget build(BuildContext context) {
    final total = 450 + delayMs;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delayMs / total, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, (1 - t) * dy), child: child)),
      child: child,
    );
  }
}

/// Counts a rupee amount up (or down) smoothly whenever the value changes. [paise] is the real value.
class CountUpRupees extends StatelessWidget {
  const CountUpRupees({super.key, required this.paise, this.style});
  final int paise;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: paise.toDouble()),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Text(rupees(v.round()), style: style),
      );
}

class CountUpInt extends StatelessWidget {
  const CountUpInt({super.key, required this.value, this.style});
  final int value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.toDouble()),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Text('${v.round()}', style: style),
      );
}

/// Gives anything a springy press effect.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  final ValueNotifier<bool> _down = ValueNotifier(false);

  @override
  void dispose() {
    _down.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _down.value = true,
        onTapCancel: () => _down.value = false,
        onTapUp: (_) => _down.value = false,
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: ValueListenableBuilder<bool>(
          valueListenable: _down,
          child: widget.child,
          builder: (context, down, child) => AnimatedScale(scale: down ? 0.96 : 1, duration: const Duration(milliseconds: 120), curve: Curves.easeOut, child: child),
        ),
      );
}

/// Pulses a child gently, forever (used for the streak flame).
class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child});
  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: Tween(begin: 0.92, end: 1.1).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)), child: widget.child);
}

/// The streak flame: a warm gradient icon.
class FlameIcon extends StatelessWidget {
  const FlameIcon({super.key, this.size = 32, this.animate = true});
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final icon = ShaderMask(
      shaderCallback: (r) => const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFFFDE047)]).createShader(r),
      child: Icon(Icons.local_fire_department_rounded, size: size, color: Colors.white),
    );
    return animate ? Pulse(child: icon) : icon;
  }
}

// ───────────────────────── Illustrations (drawn in code) ─────────────────────────

/// A milk bottle that bobs up and down. Drawn with a CustomPainter, so it is sharp at any size and needs no asset.
class FloatingBottle extends StatefulWidget {
  const FloatingBottle({super.key, this.size = 120});
  final double size;

  @override
  State<FloatingBottle> createState() => _FloatingBottleState();
}

class _FloatingBottleState extends State<FloatingBottle> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 2 * math.pi;
          return Transform.translate(
            offset: Offset(0, math.sin(t) * 6),
            child: Transform.rotate(angle: math.sin(t) * 0.04, child: CustomPaint(size: Size(widget.size * 0.62, widget.size), painter: BottlePainter(phase: t))),
          );
        },
      );
}

/// Paints a milk bottle. Also used (static, small) as the milk product picture.
class BottlePainter extends CustomPainter {
  BottlePainter({this.phase = 0, this.cap = kBrand, this.shadow = true});
  final double phase;
  final Color cap;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final neckW = w * 0.46;
    final bodyTop = h * 0.30;
    final outline = Path()
      ..moveTo((w - neckW) / 2, h * 0.10)
      ..lineTo((w + neckW) / 2, h * 0.10)
      ..lineTo((w + neckW) / 2, bodyTop - 4)
      ..quadraticBezierTo(w, bodyTop, w, bodyTop + h * 0.14)
      ..lineTo(w, h - 14)
      ..quadraticBezierTo(w, h, w - 14, h)
      ..lineTo(14, h)
      ..quadraticBezierTo(0, h, 0, h - 14)
      ..lineTo(0, bodyTop + h * 0.14)
      ..quadraticBezierTo(0, bodyTop, (w - neckW) / 2, bodyTop - 4)
      ..close();

    if (shadow) canvas.drawShadow(outline, const Color(0x55000000), 6, false);
    canvas.drawPath(outline, Paint()..color = const Color(0xFFF1F8FF));

    canvas.save();
    canvas.clipPath(outline);
    final level = h * 0.46;
    final milk = Path()..moveTo(0, level);
    for (double x = 0; x <= w; x += 2) {
      milk.lineTo(x, level + math.sin((x / w) * 2 * math.pi + phase * 2) * 3);
    }
    milk
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(milk, Paint()..color = Colors.white);
    canvas.restore();

    canvas.drawPath(outline, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFBFDBFE));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH((w - neckW) / 2 - 3, 0, neckW + 6, h * 0.12), const Radius.circular(8)), Paint()..color = cap);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.16, h * 0.58, w * 0.68, h * 0.20), const Radius.circular(10)), Paint()..color = cap.withAlpha(30));
    canvas.drawCircle(Offset(w / 2, h * 0.68), w * 0.09, Paint()..color = cap);
  }

  @override
  bool shouldRepaint(BottlePainter old) => old.phase != phase || old.cap != cap;
}

/// Soft moving waves behind a coloured header.
class WaveBackground extends StatefulWidget {
  const WaveBackground({super.key, required this.child, this.height = 260});
  final Widget child;
  final double height;

  @override
  State<WaveBackground> createState() => _WaveBackgroundState();
}

class _WaveBackgroundState extends State<WaveBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = context.colors.background;
    return SizedBox(
      height: widget.height,
      child: Stack(children: [
        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: brandGradient()))),
        Positioned.fill(child: AnimatedBuilder(animation: _c, builder: (_, __) => CustomPaint(painter: _WavePainter(_c.value * 2 * math.pi, bg)))),
        Positioned.fill(child: widget.child),
      ]),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.phase, this.fill);
  final double phase;
  final Color fill;

  @override
  void paint(Canvas canvas, Size s) {
    void wave(double base, double amp, double shift, Color color) {
      final p = Path()..moveTo(0, s.height);
      for (double x = 0; x <= s.width; x += 3) {
        p.lineTo(x, s.height - base + math.sin((x / s.width) * 2 * math.pi + phase + shift) * amp);
      }
      p
        ..lineTo(s.width, s.height)
        ..close();
      canvas.drawPath(p, Paint()..color = color);
    }

    wave(34, 8, 0, Colors.white.withAlpha(60));
    wave(22, 7, 2, fill);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.phase != phase || old.fill != fill;
}

/// A ring that fills smoothly to [progress] (0..1) with [center] inside.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.progress, required this.center, this.size = 140, this.color = const Color(0xFFF59E0B)});
  final double progress;
  final Widget center;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final track = context.colors.border;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: Stack(alignment: Alignment.center, children: [
          CustomPaint(size: Size(size, size), painter: _RingPainter(v, color, track)),
          center,
        ]),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track);
  final double value;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size s) {
    final rect = Rect.fromLTWH(8, 8, s.width - 16, s.height - 16);
    canvas.drawArc(rect, 0, 2 * math.pi, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 12..color = track);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 12..strokeCap = StrokeCap.round..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.color != color || old.track != track;
}
