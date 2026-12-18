import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fon: rasm (bo'lsa) yoki chizilgan qal'a + tuman va uchqunlar
class FantasyBackground extends StatefulWidget {
  const FantasyBackground({super.key, required this.child, this.castle = true});
  final Widget child;
  final bool castle;

  @override
  State<FantasyBackground> createState() => _FantasyBackgroundState();
}

class _FantasyBackgroundState extends State<FantasyBackground> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drawn = CustomPaint(painter: _CastlePainter(widget.castle), size: Size.infinite);
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            widget.castle ? 'assets/images/menu_bg.png' : 'assets/images/arena_bg.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => drawn,
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(radius: 1.1, colors: [Color(0x00000000), Color(0xCC000000)]),
            ),
          ),
          IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _FxPainter(_c)))),
          widget.child,
        ],
      ),
    );
  }
}

class _CastlePainter extends CustomPainter {
  _CastlePainter(this.castle);
  final bool castle;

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
          colors: [Color(0xFF04060D), Color(0xFF17203A), Color(0xFF4A2A1C)],
        ).createShader(rect),
    );
    final moon = Offset(w * 0.78, h * 0.18);
    canvas.drawCircle(moon, 110,
        Paint()
          ..color = const Color(0x33C9D6FF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50));
    canvas.drawCircle(moon, 30, Paint()..color = const Color(0xFFD9DEEA));

    // uzoq va yaqin devorlar
    final r = Random(7);
    for (var layer = 0; layer < 2; layer++) {
      final color = layer == 0 ? const Color(0xFF111828) : const Color(0xFF07090F);
      final p = Paint()..color = color;
      final wall = h * (layer == 0 ? 0.30 : 0.16);
      canvas.drawRect(Rect.fromLTWH(0, h - wall, w, wall), p);
      for (var i = 0; i < 7; i++) {
        if (!castle && i > 1 && i < 5) continue;
        final x = w * (i / 7 + layer * 0.05);
        final tw = w * 0.065;
        final th = wall + h * (0.08 + r.nextDouble() * 0.2);
        canvas.drawRect(Rect.fromLTWH(x, h - th, tw, th), p);
        canvas.drawPath(
          Path()
            ..moveTo(x - 6, h - th)
            ..lineTo(x + tw / 2, h - th - tw)
            ..lineTo(x + tw + 6, h - th)
            ..close(),
          p,
        );
        canvas.drawRect(
          Rect.fromLTWH(x + tw / 2 - 3, h - th + 24, 6, 16),
          Paint()
            ..color = const Color(0xFFFF9A3C)
            ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 6),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CastlePainter old) => old.castle != castle;
}

class _FxPainter extends CustomPainter {
  _FxPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value;
    final fog = Paint()
      ..color = const Color(0x1AB8C4D8)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    for (var i = 0; i < 4; i++) {
      final x = ((v * (i.isEven ? 1 : -1) + i * 0.27) % 1) * (size.width + 500) - 250;
      canvas.drawOval(Rect.fromCenter(center: Offset(x, size.height * (0.78 + i * 0.05)), width: 500, height: 90), fog);
    }
    final r = Random(3);
    for (var i = 0; i < 55; i++) {
      final life = (r.nextDouble() + v * (2 + r.nextInt(3))) % 1;
      final x = r.nextDouble() * size.width + sin(life * 2 * pi + i) * 18;
      final y = size.height * (1 - life * 0.9);
      canvas.drawCircle(
        Offset(x, y),
        0.8 + r.nextDouble() * 1.8,
        Paint()..color = const Color(0xFFFFA048).withValues(alpha: (1 - life) * 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FxPainter old) => false;
}

/// Bronza-oltin ramkali panel
class GamePanel extends StatelessWidget {
  const GamePanel({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.borderColor, this.radius = 8});
  final Widget child;
  final EdgeInsets padding;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final bc = borderColor ?? AppColors.gold;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bc, AppColors.bronze, const Color(0xFF2A1C10), bc],
        ),
        boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius - 2),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.panel.withValues(alpha: 0.95), AppColors.darker.withValues(alpha: 0.95)],
          ),
        ),
        child: child,
      ),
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
  final VoidCallback? onPressed;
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
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.onPressed != null;
    final hot = on && _hover;
    final base = widget.ghost ? AppColors.panel : widget.color;
    return MouseRegion(
      cursor: on ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = _down = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _down && on ? 0.96 : 1,
          duration: const Duration(milliseconds: 90),
          child: Opacity(
            opacity: on ? 1 : 0.4,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: widget.width,
              height: widget.height,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: hot ? const Color(0xFFFFE3A0) : AppColors.gold, width: 1.8),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(base, Colors.white, hot ? 0.22 : 0.08)!, Color.lerp(base, Colors.black, 0.6)!],
                ),
                boxShadow: [BoxShadow(color: AppColors.gold.withValues(alpha: hot ? 0.6 : 0.15), blurRadius: hot ? 20 : 8)],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.icon != null) ...[
                    Icon(widget.icon, size: widget.fontSize + 4, color: AppColors.text),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: widget.fontSize,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          shadows: const [Shadow(color: Colors.black, blurRadius: 4)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnimatedBar extends StatelessWidget {
  const AnimatedBar({super.key, required this.fraction, required this.color, this.height = 16, this.label});
  final double fraction;
  final Color color;
  final double height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.bronze),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(end: fraction.clamp(0.0, 1.0).toDouble()),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: v,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color.lerp(color, Colors.white, 0.35)!, color, Color.lerp(color, Colors.black, 0.45)!],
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
                style: TextStyle(fontSize: height - 6, height: 1, fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
        ],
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
  Widget build(BuildContext context) => Text(text, style: AppText.badge.copyWith(color: color));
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
        colors: [Color(0xFFFFF0C2), Color(0xFFD4A84F), Color(0xFF8A5A22)],
      ).createShader(r),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: size, height: 1.1, fontWeight: FontWeight.w700, letterSpacing: 3, color: Colors.white),
      ),
    );
  }
}
