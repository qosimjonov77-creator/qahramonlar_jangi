import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fantastik qal manzarali fon (gradient, oy, yulduzlar, qal siluyeti)
class FantasyBackground extends StatelessWidget {
  const FantasyBackground({super.key, required this.child, this.castle = true});

  final Widget child;
  final bool castle;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _BgPainter(castle), child: child),
    );
  }
}

class _BgPainter extends CustomPainter {
  _BgPainter(this.castle);

  final bool castle;

  static final List<Offset> _stars = () {
    final r = Random(5);
    return List.generate(90, (_) => Offset(r.nextDouble(), r.nextDouble() * 0.7));
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF070D1E), Color(0xFF152447), Color(0xFF22345E)],
        ).createShader(rect),
    );

    // yulduzlar
    final sp = Paint()..color = Colors.white.withOpacity(0.55);
    for (int i = 0; i < _stars.length; i++) {
      canvas.drawCircle(Offset(_stars[i].dx * w, _stars[i].dy * h), i % 7 == 0 ? 1.8 : 1.0, sp);
    }

    // oy
    final moon = Offset(w * 0.82, h * 0.2);
    canvas.drawCircle(
      moon,
      90,
      Paint()
        ..shader = RadialGradient(colors: [
          const Color(0xFFFFE9A8).withOpacity(0.35),
          const Color(0x00FFE9A8),
        ]).createShader(Rect.fromCircle(center: moon, radius: 90)),
    );
    canvas.drawCircle(moon, 26, Paint()..color = const Color(0xFFFFF3CC));

    if (!castle) return;

    // qal siluyeti
    final cp = Paint()..color = const Color(0xFF0A1226).withOpacity(0.92);
    final base = h;
    final towers = <List<double>>[
      [0.04, 0.09, 0.26],
      [0.15, 0.07, 0.18],
      [0.27, 0.10, 0.30],
      [0.62, 0.10, 0.28],
      [0.76, 0.07, 0.19],
      [0.88, 0.09, 0.25],
    ];
    for (final t in towers) {
      final x = w * t[0], tw = w * t[1], th = h * t[2];
      canvas.drawRect(Rect.fromLTWH(x, base - th, tw, th), cp);
      // tish-tish
      final m = tw / 5;
      for (int i = 0; i < 3; i++) {
        canvas.drawRect(Rect.fromLTWH(x + i * 2 * m, base - th - m, m, m), cp);
      }
      // derazalar
      canvas.drawRect(
        Rect.fromLTWH(x + tw / 2 - 3, base - th * 0.7, 6, 12),
        Paint()..color = const Color(0xFFF0A30A).withOpacity(0.55),
      );
    }
    canvas.drawRect(Rect.fromLTWH(0, base - h * 0.07, w, h * 0.07), cp);
  }

  @override
  bool shouldRepaint(covariant _BgPainter old) => old.castle != castle;
}

/// Figma uslubidagi panel
class GamePanel extends StatelessWidget {
  const GamePanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.radius = 16,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bc = borderColor ?? AppColors.gold.withOpacity(0.45);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.panel.withOpacity(0.96), AppColors.dark.withOpacity(0.96)],
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: bc, width: 2),
        boxShadow: [BoxShadow(color: bc.withOpacity(0.25), blurRadius: 22)],
      ),
      child: child,
    );
  }
}

class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.gold,
    this.ghost = false,
    this.height = 50,
    this.width,
    this.fontSize = 16,
  });

  final String label;
  final VoidCallback? onPressed; // null = o'chirilgan
  final IconData? icon;
  final Color color;
  final bool ghost;
  final double height;
  final double? width;
  final double fontSize;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final c = widget.color;
    final fg = (!widget.ghost && c == AppColors.gold) ? const Color(0xFF2A1A00) : Colors.white;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Opacity(
          opacity: enabled ? 1 : 0.4,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: widget.width,
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: widget.ghost
                  ? null
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.lerp(c, Colors.white, _hover && enabled ? 0.30 : 0.15)!,
                        c,
                      ],
                    ),
              color: widget.ghost ? Colors.white.withOpacity(_hover && enabled ? 0.12 : 0.05) : null,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: widget.ghost ? AppColors.dim.withOpacity(0.7) : c, width: 2),
              boxShadow: widget.ghost ? null : [BoxShadow(color: c.withOpacity(0.35), blurRadius: 14)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: widget.fontSize + 4, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      style: TextStyle(
                        color: fg,
                        fontSize: widget.fontSize,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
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

/// Silliq o'zgaradigan HP/MP chizig'i
class AnimatedBar extends StatelessWidget {
  const AnimatedBar({
    super.key,
    required this.fraction,
    required this.color,
    this.height = 16,
    this.label,
  });

  final double fraction;
  final Color color;
  final double height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: Container(
        height: height,
        color: Colors.black.withOpacity(0.45),
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(end: fraction.clamp(0.0, 1.0).toDouble()),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOut,
              builder: (context, v, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: v,
                  heightFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color.lerp(color, Colors.white, 0.3)!, color],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (label != null)
              Center(
                child: Text(
                  label!,
                  style: TextStyle(
                    fontSize: height - 5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Color hpColor(double f) {
  if (f > 0.55) return AppColors.emerald;
  if (f > 0.30) return AppColors.gold;
  return AppColors.crimson;
}

class Badge11 extends StatelessWidget {
  const Badge11(this.text, {super.key, this.color = AppColors.dim});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppText.badge.copyWith(color: color));
}

class TitleText extends StatelessWidget {
  const TitleText(this.text, {super.key, this.size = 24});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFE08A), Color(0xFFF0A30A)],
      ).createShader(r),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: size,
          height: 1.0,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          color: Colors.white,
          shadows: const [Shadow(color: Color(0xFF5A3300), offset: Offset(0, 3))],
        ),
      ),
    );
  }
}
