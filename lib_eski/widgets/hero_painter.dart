import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game_enums.dart';

/// Qahramonlarni vektor shaklda chizadi (200 x 260 mantiqiy o'lcham).
/// [mirrored] — chapga qaratadi, [enemy] — qizg'ish tus beradi.
class HeroPainter extends CustomPainter {
  HeroPainter(this.type, {this.mirrored = false, this.enemy = false});

  final HeroType type;
  final bool mirrored;
  final bool enemy;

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
        const Rect.fromLTWH(0, 0, 200, 260),
        Paint()..colorFilter = const ColorFilter.mode(Color(0x66B01020), BlendMode.srcATop),
      );
    }

    // soya
    canvas.drawOval(
      const Rect.fromLTWH(40, 238, 120, 18),
      Paint()..color = Colors.black.withOpacity(0.35),
    );

    switch (type) {
      case HeroType.knight:
        _knight(canvas);
      case HeroType.mage:
        _mage(canvas);
      case HeroType.archer:
        _archer(canvas);
    }

    if (enemy) canvas.restore();
    canvas.restore();
  }

  // ------------------------------------------------------------------ Ritsar
  void _knight(Canvas c) {
    final steel = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFC4D2E4), Color(0xFF5B7499)],
      ).createShader(const Rect.fromLTWH(60, 60, 90, 190));
    final dark = Paint()..color = const Color(0xFF2B3C58);
    final gold = Paint()..color = const Color(0xFFF0B429);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF22324D);

    // oyoqlar va etiklar
    for (final x in [78.0, 102.0]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 192, 20, 48), const Radius.circular(5)), dark);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 4, 230, 28, 14), const Radius.circular(6)), steel);
    }

    // tana
    final torso = RRect.fromRectAndRadius(const Rect.fromLTWH(68, 116, 64, 82), const Radius.circular(14));
    c.drawRRect(torso, steel);
    c.drawRRect(torso, line);
    c.drawRect(const Rect.fromLTWH(68, 186, 64, 8), gold);
    c.drawPath(
      Path()
        ..moveTo(100, 138)
        ..lineTo(108, 152)
        ..lineTo(100, 166)
        ..lineTo(92, 152)
        ..close(),
      gold,
    );

    // qilich
    c.drawPath(
      Path()
        ..moveTo(156, 40)
        ..lineTo(162, 56)
        ..lineTo(154, 170)
        ..lineTo(147, 170)
        ..close(),
      Paint()..color = const Color(0xFFE8EEF7),
    );
    c.drawRect(const Rect.fromLTWH(138, 168, 30, 7), gold);
    c.drawRect(const Rect.fromLTWH(149, 175, 6, 20), Paint()..color = const Color(0xFF6B3F1D));

    // qo'l
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(124, 140, 32, 16), const Radius.circular(8)), steel);

    // qalqon
    final shield = Path()
      ..moveTo(108, 128)
      ..lineTo(148, 128)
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
        ..color = const Color(0xFFF0B429),
    );
    c.drawRect(const Rect.fromLTWH(126, 132, 4, 66), gold);
    c.drawRect(const Rect.fromLTWH(110, 156, 36, 4), gold);

    // dubulg'a
    c.drawPath(
      Path()
        ..moveTo(96, 70)
        ..quadraticBezierTo(122, 36, 142, 62)
        ..quadraticBezierTo(124, 66, 114, 80)
        ..close(),
      Paint()..color = const Color(0xFFD83A3A),
    );
    c.drawCircle(const Offset(100, 94), 26, steel);
    c.drawCircle(const Offset(100, 94), 26, line);
    c.drawRect(const Rect.fromLTWH(84, 90, 34, 8), dark);
    c.drawRect(const Rect.fromLTWH(98, 70, 4, 22), Paint()..color = const Color(0xFF8CA0BD));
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
    // qo'l
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(110, 134, 42, 14), const Radius.circular(7)), robe);
    c.drawCircle(const Offset(152, 141), 6, skin);

    // tayoq
    c.drawLine(
      const Offset(152, 96),
      const Offset(152, 248),
      Paint()
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF7A4A22),
    );
    c.drawCircle(
      const Offset(152, 88),
      22,
      Paint()
        ..color = const Color(0xFF5FD8FF).withOpacity(0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    c.drawCircle(const Offset(152, 88), 11, Paint()..color = const Color(0xFFBFF3FF));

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
    for (final x in [80.0, 102.0]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 226, 18, 20), const Radius.circular(5)), brown);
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
    final bowRect = const Rect.fromLTWH(118, 66, 50, 140);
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
    c.drawLine(const Offset(143, 66), const Offset(143, 206), Paint()..strokeWidth = 1.5..color = const Color(0xFFE8EEF7));
    // o'q
    c.drawLine(const Offset(104, 136), const Offset(176, 136), Paint()..strokeWidth = 3..color = const Color(0xFFD8C7A0));
    c.drawPath(
      Path()
        ..moveTo(176, 130)
        ..lineTo(188, 136)
        ..lineTo(176, 142)
        ..close(),
      Paint()..color = const Color(0xFFC9D4E4),
    );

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
      old.type != type || old.mirrored != mirrored || old.enemy != enemy;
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

/// Qahramon rasmi (kartalar va arena uchun qulay vidjet)
class HeroSprite extends StatelessWidget {
  const HeroSprite({
    super.key,
    required this.type,
    this.height = 200,
    this.mirrored = false,
    this.enemy = false,
  });

  final HeroType type;
  final double height;
  final bool mirrored;
  final bool enemy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * 200 / 260,
      height: height,
      child: CustomPaint(painter: HeroPainter(type, mirrored: mirrored, enemy: enemy)),
    );
  }
}
