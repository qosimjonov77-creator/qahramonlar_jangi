import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game_enums.dart';
import 'sheet_hero.dart';
import 'knight_layers.dart';

/// true = assets/images dagi rasmlar, false = o'zimiz chizgan harakatlanuvchi qahramonlar
const bool kUseImages = true;

/// Qahramonning joriy holati (zarba paytidagi harakatlar).
@immutable
class HeroPose {
  const HeroPose({
    this.sword = 0,
    this.draw = 0,
    this.arrow = true,
    this.staff = 0,
    this.lean = 0,
    this.bob = 0,
    this.step = 0,
    this.phase = -1,
  });

  /// Qilich burchagi (radian): manfiy = ko'tarilgan, musbat = pastga zarba
  final double sword;

  /// Kamon torti tortilishi 0..1
  final double draw;

  /// Kamonda o'q bormi
  final bool arrow;

  /// Tayoq ko'tarilishi 0..1
  final double staff;

  /// Tana og'ishi (radian, musbat = oldinga)
  final double lean;

  /// Yurishdagi tebranish (piksel)
  final double bob;

  /// Oyoqlar fazasi -1..1 (yurganda almashadi)
  final double step;

  /// Hujum vaqti 0..1 (-1 = hujum yo'q)
  final double phase;

  static const rest = HeroPose();

  @override
  bool operator ==(Object other) =>
      other is HeroPose &&
      other.sword == sword &&
      other.draw == draw &&
      other.arrow == arrow &&
      other.staff == staff &&
      other.lean == lean &&
      other.bob == bob &&
      other.step == step &&
      other.phase == phase;

  @override
  int get hashCode => Object.hash(sword, draw, arrow, staff, lean, bob, step, phase);
}

/// Qahramonlarni vektor shaklda chizadi (200 x 260 mantiqiy o'lcham).
/// [mirrored] — chapga qaratadi, [enemy] — qizg'ish tus beradi.
class HeroPainter extends CustomPainter {
  HeroPainter(this.type, {this.mirrored = false, this.enemy = false, this.pose = HeroPose.rest});

  final HeroType type;
  final bool mirrored;
  final bool enemy;
  final HeroPose pose;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 260);
    if (mirrored) {
      canvas.translate(200, 0);
      canvas.scale(-1, 1);
    }
    if (enemy) {
      canvas.saveLayer(
        const Rect.fromLTWH(-200, -200, 600, 660),
        Paint()..colorFilter = const ColorFilter.mode(Color(0x66B01020), BlendMode.srcATop),
      );
    }

    // soya (tebranmaydi)
    canvas.drawOval(
      const Rect.fromLTWH(40, 238, 120, 18),
      Paint()..color = Colors.black.withOpacity(0.35),
    );

    canvas.save();
    canvas.translate(0, -pose.bob);
    if (pose.lean != 0) {
      canvas.translate(100, 244);
      canvas.rotate(pose.lean);
      canvas.translate(-100, -244);
    }
    switch (type) {
      case HeroType.knight:
        _knight(canvas);
      case HeroType.mage:
        _mage(canvas);
      case HeroType.archer:
        _archer(canvas);
    }
    canvas.restore();

    if (enemy) canvas.restore();
    canvas.restore();
  }

  // ------------------------------------------------------------------ Ritsar
  void _knight(Canvas c) {
    final steel = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF7F95B6), Color(0xFFE6EEF8), Color(0xFF627B9F)],
      ).createShader(const Rect.fromLTWH(60, 100, 90, 120));
    final steelMid = Paint()..color = const Color(0xFF8CA0BF);
    final steelDark = Paint()..color = const Color(0xFF34455F);
    final gold = Paint()..color = const Color(0xFFE6B430);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF1B2740);
    final st = pose.step;
    final sway = st * 6 - pose.lean * 30;

    // plash
    c.drawPath(
      Path()
        ..moveTo(74, 122)
        ..quadraticBezierTo(40 + sway, 170, 44 + sway * 1.5, 236)
        ..lineTo(92, 228)
        ..lineTo(98, 128)
        ..close(),
      Paint()..color = const Color(0xFF8E1F2A),
    );
    c.drawPath(
      Path()
        ..moveTo(74, 122)
        ..quadraticBezierTo(40 + sway, 170, 44 + sway * 1.5, 236),
      outline,
    );

    // oyoqlar (yurganda almashadi)
    for (var i = 0; i < 2; i++) {
      final s = i == 0 ? st : -st;
      final x = i == 0 ? 80.0 : 104.0;
      c.save();
      c.translate(s * 9, -max(0.0, s) * 8);
      final leg = RRect.fromRectAndRadius(Rect.fromLTWH(x, 186, 20, 52), const Radius.circular(6));
      c.drawRRect(leg, steelDark);
      c.drawRRect(leg, outline);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 2, 196, 16, 14), const Radius.circular(5)), steelMid);
      final boot = RRect.fromRectAndRadius(Rect.fromLTWH(x - 3, 228, 32, 16), const Radius.circular(7));
      c.drawRRect(boot, steelMid);
      c.drawRRect(boot, outline);
      c.restore();
    }

    // tana
    final torso = RRect.fromRectAndRadius(const Rect.fromLTWH(68, 114, 64, 80), const Radius.circular(14));
    c.drawRRect(torso, steel);
    c.drawRRect(torso, outline);
    c.drawLine(const Offset(100, 118), const Offset(100, 186), Paint()..strokeWidth = 2..color = const Color(0xFF5A708F));
    c.drawRect(const Rect.fromLTWH(68, 184, 64, 9), gold);
    c.drawPath(
      Path()
        ..moveTo(70, 193)
        ..lineTo(130, 193)
        ..lineTo(126, 214)
        ..lineTo(74, 214)
        ..close(),
      steelMid,
    );
    c.drawPath(
      Path()
        ..moveTo(70, 193)
        ..lineTo(130, 193)
        ..lineTo(126, 214)
        ..lineTo(74, 214)
        ..close(),
      outline,
    );
    c.drawPath(
      Path()
        ..moveTo(100, 136)
        ..lineTo(108, 150)
        ..lineTo(100, 164)
        ..lineTo(92, 150)
        ..close(),
      gold,
    );

    // orqa yelka zirhi
    c.drawOval(const Rect.fromLTWH(58, 114, 30, 24), steelMid);
    c.drawOval(const Rect.fromLTWH(58, 114, 30, 24), outline);

    // qalqon
    final shield = Path()
      ..moveTo(108, 130)
      ..lineTo(148, 130)
      ..lineTo(148, 166)
      ..quadraticBezierTo(148, 196, 128, 208)
      ..quadraticBezierTo(108, 196, 108, 166)
      ..close();
    c.drawPath(shield, Paint()..color = const Color(0xFF2E6FD0));
    c.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = const Color(0xFFE6B430),
    );
    c.drawRect(const Rect.fromLTWH(126, 134, 4, 64), gold);
    c.drawRect(const Rect.fromLTWH(110, 158, 36, 4), gold);

    // qo'l va qilich: qilich qo'l atrofida aylanadi, ko'tarilganda qo'l ham ko'tariladi
    final raise = (-pose.sword / 0.9).clamp(0.0, 1.0).toDouble();
    final fwd = (pose.sword / 1.8).clamp(0.0, 1.0).toDouble();
    final hand = Offset(150 - 8 * raise + 14 * fwd, 178 - 42 * raise);
    const shoulder = Offset(116, 134);
    final elbow = Offset((shoulder.dx + hand.dx) / 2, (shoulder.dy + hand.dy) / 2 + 12);
    final armPaint = Paint()
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF7C93B3);
    c.drawPath(
      Path()
        ..moveTo(shoulder.dx, shoulder.dy)
        ..lineTo(elbow.dx, elbow.dy)
        ..lineTo(hand.dx, hand.dy),
      armPaint,
    );

    c.save();
    c.translate(hand.dx, hand.dy);
    c.rotate(pose.sword);
    final blade = Path()
      ..moveTo(0, -152)
      ..lineTo(7, -134)
      ..lineTo(6, -10)
      ..lineTo(-6, -10)
      ..lineTo(-7, -134)
      ..close();
    c.drawPath(blade, Paint()..color = const Color(0xFFE9F0FA));
    c.drawPath(blade, outline);
    c.drawLine(const Offset(0, -130), const Offset(0, -14), Paint()..strokeWidth = 2..color = const Color(0xFFB4C3D8));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-18, -11, 36, 8), const Radius.circular(3)), gold);
    c.drawRect(const Rect.fromLTWH(-3, -3, 6, 22), Paint()..color = const Color(0xFF6B3F1D));
    c.drawCircle(const Offset(0, 22), 5, gold);
    c.restore();
    c.drawCircle(hand, 8, Paint()..color = const Color(0xFFB4C6DF));

    // old yelka zirhi
    c.drawOval(const Rect.fromLTWH(104, 114, 30, 24), steelMid);
    c.drawOval(const Rect.fromLTWH(104, 114, 30, 24), outline);

    // dubulg'a patlari (orqaga uchadi)
    c.drawPath(
      Path()
        ..moveTo(98, 72)
        ..cubicTo(82 + sway * 0.5, 40, 54 + sway, 50, 48 + sway, 86)
        ..cubicTo(64 + sway, 66, 84, 78, 102, 82)
        ..close(),
      Paint()..color = const Color(0xFFD83A3A),
    );
    // dubulg'a
    c.drawCircle(const Offset(100, 94), 26, steel);
    c.drawCircle(const Offset(100, 94), 26, outline);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(92, 88, 34, 9), const Radius.circular(3)), steelDark);
    c.drawArc(const Rect.fromLTWH(76, 70, 48, 48), pi * 1.1, pi * 0.8, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 3..color = const Color(0xFFE6B430));
    c.drawRect(const Rect.fromLTWH(98, 68, 4, 20), Paint()..color = const Color(0xFF8CA0BD));
  }

  // ----------------------------------------------------------------- Sehrgar
  void _mage(Canvas c) {
    final robe = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF9B6CFF), Color(0xFF4B2A9A)],
      ).createShader(const Rect.fromLTWH(56, 116, 90, 130));
    final skin = Paint()..color = const Color(0xFFF2C9A0);
    final gold = Paint()..color = const Color(0xFFF0B429);
    final s = pose.staff;
    final lift = 34 * s;

    // kiyim
    c.drawPath(
      Path()
        ..moveTo(78, 118)
        ..lineTo(122, 118)
        ..lineTo(144, 246)
        ..lineTo(56, 246)
        ..close(),
      robe,
    );
    c.drawPath(
      Path()
        ..moveTo(70, 176)
        ..lineTo(130, 176)
        ..lineTo(132, 184)
        ..lineTo(68, 184)
        ..close(),
      gold,
    );

    // tayoq
    c.drawLine(
      Offset(152, 96 - lift),
      Offset(152, 248 - lift),
      Paint()
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF7A4A22),
    );

    // qo'l
    final hand = Offset(152, 141 - lift);
    c.drawLine(
      const Offset(116, 134),
      hand,
      Paint()
        ..strokeWidth = 13
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF6E43D0),
    );
    c.drawCircle(hand, 6.5, skin);

    // sehrli shar (ko'tarilganda kattalashadi va yonadi)
    c.drawCircle(
      Offset(152, 88 - lift),
      22 + 22 * s,
      Paint()
        ..color = const Color(0xFF5FD8FF).withOpacity(0.45 + 0.3 * s)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 8 + 6 * s),
    );
    c.drawCircle(Offset(152, 88 - lift), 11 + 3 * s, Paint()..color = const Color(0xFFBFF3FF));

    // bosh
    c.drawCircle(const Offset(100, 100), 19, skin);
    c.drawPath(
      Path()
        ..moveTo(84, 106)
        ..quadraticBezierTo(100, 146, 116, 106)
        ..close(),
      Paint()..color = const Color(0xFFEDEFF5),
    );
    c.drawCircle(const Offset(94, 98), 2.2, Paint()..color = const Color(0xFF2B1B3A));
    c.drawCircle(const Offset(108, 98), 2.2, Paint()..color = const Color(0xFF2B1B3A));

    // shlyapa
    c.drawPath(
      Path()
        ..moveTo(74, 88)
        ..lineTo(126, 88)
        ..lineTo(112, 36)
        ..quadraticBezierTo(122, 26, 132, 34)
        ..quadraticBezierTo(112, 30, 100, 40)
        ..close(),
      Paint()..color = const Color(0xFF5A35C8),
    );
    c.drawOval(const Rect.fromLTWH(64, 80, 72, 16), Paint()..color = const Color(0xFF3E2490));
    c.drawCircle(const Offset(100, 66), 5, gold);
  }

  // ---------------------------------------------------------------- Kamonchi
  void _archer(Canvas c) {
    final cloak = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF3FAE6A), Color(0xFF1F6B42)],
      ).createShader(const Rect.fromLTWH(60, 110, 80, 130));
    final skin = Paint()..color = const Color(0xFFF2C9A0);
    final brown = Paint()..color = const Color(0xFF7A4A22);
    final nockX = 143 - 32 * pose.draw;

    // sadoq
    c.save();
    c.translate(66, 130);
    c.rotate(-0.3);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-8, 0, 16, 54), const Radius.circular(4)), brown);
    for (final dx in [-5.0, 0.0, 5.0]) {
      c.drawLine(Offset(dx, 0), Offset(dx, -14), Paint()..strokeWidth = 2..color = const Color(0xFFE8EEF7));
    }
    c.restore();

    // oyoq kiyim
    for (var i = 0; i < 2; i++) {
      final sp = i == 0 ? pose.step : -pose.step;
      final x = i == 0 ? 80.0 : 102.0;
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + sp * 9, 226 - max(0.0, sp) * 8, 18, 20), const Radius.circular(5)),
        brown,
      );
    }
    // plash
    c.drawPath(
      Path()
        ..moveTo(76, 112)
        ..lineTo(124, 112)
        ..lineTo(136, 234)
        ..lineTo(64, 234)
        ..close(),
      cloak,
    );
    c.drawRect(const Rect.fromLTWH(72, 176, 56, 7), brown);

    // qo'l (kamonni tutadi)
    c.drawLine(
      const Offset(112, 128),
      const Offset(146, 136),
      Paint()
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF2E8A58),
    );

    // kamon
    const bowRect = Rect.fromLTWH(118, 66, 50, 140);
    c.drawArc(
      bowRect,
      -pi / 2,
      pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF8A5A2B),
    );
    // tori (tortilganda egiladi)
    c.drawPath(
      Path()
        ..moveTo(143, 66)
        ..lineTo(nockX, 136)
        ..lineTo(143, 206),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0xFFE8EEF7),
    );

    // o'q
    if (pose.arrow) {
      c.drawLine(Offset(nockX, 136), const Offset(180, 136), Paint()..strokeWidth = 3..color = const Color(0xFFD8C7A0));
      c.drawLine(Offset(nockX, 136), Offset(nockX + 8, 131), Paint()..strokeWidth = 2..color = const Color(0xFFE8EEF7));
      c.drawLine(Offset(nockX, 136), Offset(nockX + 8, 141), Paint()..strokeWidth = 2..color = const Color(0xFFE8EEF7));
      c.drawPath(
        Path()
          ..moveTo(176, 130)
          ..lineTo(190, 136)
          ..lineTo(176, 142)
          ..close(),
        Paint()..color = const Color(0xFFC9D4E4),
      );
    }

    // tortayotgan qo'l
    if (pose.draw > 0.02) {
      c.drawLine(
        const Offset(106, 130),
        Offset(nockX, 136),
        Paint()
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF2E8A58),
      );
      c.drawCircle(Offset(nockX, 136), 5.5, skin);
    }

    // bosh va qalpoq
    c.drawCircle(const Offset(102, 94), 24, Paint()..color = const Color(0xFF1F6B42));
    c.drawCircle(const Offset(108, 98), 15, skin);
    c.drawPath(
      Path()
        ..moveTo(80, 84)
        ..lineTo(120, 80)
        ..lineTo(98, 52)
        ..close(),
      Paint()..color = const Color(0xFF1F6B42),
    );
    c.drawCircle(const Offset(112, 96), 2.2, Paint()..color = const Color(0xFF2B1B3A));
  }

  @override
  bool shouldRepaint(covariant HeroPainter old) =>
      old.type != type || old.mirrored != mirrored || old.enemy != enemy || old.pose != pose;
}

/// Splash ekran uchun qalqon + qilich emblemasi
class EmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 160, size.height / 200);

    final shield = Path()
      ..moveTo(20, 30)
      ..lineTo(140, 30)
      ..lineTo(140, 100)
      ..quadraticBezierTo(140, 160, 80, 190)
      ..quadraticBezierTo(20, 160, 20, 100)
      ..close();
    canvas.drawPath(
      shield,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3B6FD0), Color(0xFF16284A)],
        ).createShader(const Rect.fromLTWH(20, 30, 120, 160)),
    );
    canvas.drawPath(
      shield,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = const Color(0xFFF0A30A),
    );

    // qilich
    canvas.drawPath(
      Path()
        ..moveTo(80, 0)
        ..lineTo(90, 20)
        ..lineTo(86, 120)
        ..lineTo(74, 120)
        ..lineTo(70, 20)
        ..close(),
      Paint()..color = const Color(0xFFE8EEF7),
    );
    canvas.drawRect(const Rect.fromLTWH(54, 118, 52, 10), Paint()..color = const Color(0xFFF0A30A));
    canvas.drawRect(const Rect.fromLTWH(75, 128, 10, 26), Paint()..color = const Color(0xFF7A4A22));
    canvas.drawCircle(const Offset(80, 158), 8, Paint()..color = const Color(0xFFF0A30A));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant EmblemPainter old) => false;
}

/// Qahramon rasmi: avval assets/images/<nom>.png, topilmasa chizma qahramon.
/// [pose] zarba harakatlari uchun; [hit] va [attack] eski kod bilan moslik uchun.
class HeroSprite extends StatelessWidget {
  const HeroSprite({
    super.key,
    required this.type,
    this.height = 200,
    this.mirrored = false,
    this.enemy = false,
    this.pose = HeroPose.rest,
    this.hit = false,
    this.attack = false,
  });

  final HeroType type;
  final double height;
  final bool mirrored;
  final bool enemy;
  final HeroPose pose;
  final bool hit;
  final bool attack;

  /// Rasm uchun harakat: butun tana egiladi, ko'tariladi, tebranadi.
  Widget _posed(Widget img) {
    final u = height / 260; // 200x260 mantiqiy birlikdan pikselga
    var rot = pose.lean;
    var dx = 0.0;
    var dy = -pose.bob;
    var scale = 1.0;
    switch (type) {
      case HeroType.knight:
        rot += pose.sword < 0 ? pose.sword * 0.35 : pose.sword * 0.2;
      case HeroType.archer:
        rot -= 0.07 * pose.draw;
        dx -= 8 * pose.draw;
      case HeroType.mage:
        dy -= 18 * pose.staff;
        scale = 1 + 0.07 * pose.staff;
    }
    return Transform.translate(
      offset: Offset(dx * u, dy * u),
      child: Transform.rotate(
        angle: rot,
        alignment: Alignment.bottomCenter,
        child: Transform.scale(scale: scale, alignment: Alignment.bottomCenter, child: img),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vector = CustomPaint(painter: HeroPainter(type, mirrored: mirrored, enemy: enemy, pose: pose));
    if (type == HeroType.knight || type == HeroType.archer || type == HeroType.mage) return SheetHero(type: type, height: height, mirrored: mirrored, enemy: enemy, pose: pose, fallback: vector);
    if (!kUseImages) return SizedBox(width: height * 200 / 260, height: height, child: vector);
    if (type == HeroType.knight) return KnightLayered(height: height, mirrored: mirrored, pose: pose, fallback: vector);
    return SizedBox(
      width: height * 200 / 260,
      height: height,
      child: Image.asset(
        'assets/images/${type.name}.png',
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        frameBuilder: (context, child, frame, sync) =>
            Transform.flip(flipX: mirrored, child: _posed(child)),
        errorBuilder: (_, __, ___) => vector,
      ),
    );
  }
}
