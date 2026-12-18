import 'package:flutter/material.dart';

import 'hero_painter.dart';

/// Rasmli ritsar: tana, qilich va musht alohida qatlamlar.
/// Qilich musht atrofida aylanadi (ko'tariladi, pastga siltanadi).
class KnightLayered extends StatelessWidget {
  const KnightLayered({
    super.key,
    required this.height,
    required this.mirrored,
    required this.pose,
    required this.fallback,
  });

  final double height;
  final bool mirrored;
  final HeroPose pose;
  final Widget fallback;

  static const double _w = 499;
  static const double _h = 900;
  static const Offset _pivot = Offset(62, 478); // musht (qilich aylanadigan nuqta)

  /// pose.sword: manfiy = ko'tarilgan, musbat = pastga zarba
  double _swordAngle() {
    // 0 = qilich o'z joyida (pastga-oldinga). Manfiy = ko'tarilgan (yelka balandligi).
    final s = pose.sword.clamp(-0.9, 0.0).toDouble();
    return 2.2 * s; // 0 .. -1.98
  }

  Widget _layer(String name) => Image.asset(
        'assets/images/$name.png',
        width: _w,
        height: _h,
        fit: BoxFit.fill,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );

  @override
  Widget build(BuildContext context) {
    final u = height / 260;
    final stack = SizedBox(
      width: _w,
      height: _h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _layer('knight_body'),
          Transform.rotate(
            angle: _swordAngle(),
            origin: _pivot,
            child: _layer('knight_sword'),
          ),
          _layer('knight_fist'),
        ],
      ),
    );
    return SizedBox(
      width: height * 200 / 260,
      height: height,
      child: Transform.flip(
        flipX: mirrored,
        child: Transform.translate(
          offset: Offset(0, -pose.bob * u),
          child: Transform.rotate(
            angle: pose.lean,
            alignment: Alignment.bottomCenter,
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              child: stack,
            ),
          ),
        ),
      ),
    );
  }
}
