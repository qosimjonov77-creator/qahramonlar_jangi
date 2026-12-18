import 'dart:math';

import 'package:flutter/material.dart';

/// Ritsar kadrlari: assets/images/knight_f0.png ... knight_f7.png
/// Hamma kadr bir xil kanvasda, oyoq tagi pastda.
const double kKnightCanvasW = 335;
const double kKnightCanvasH = 291;
const double kKnightAnchorX = 131; // oyoqlar o'rtasi (kanvas chapidan)

/// Ritsar qahramon balandligiga nisbatan qancha katta ko'rinadi.
/// Juda katta/kichik bo'lsa, shu sonni o'zgartiring.
const double kKnightScale = 1.12;

/// Qilich zarbasi tegadigan nuqta (kanvas balandligiga nisbatan)
const double kKnightImpactDx = 159.6 / kKnightCanvasH; // oyoqlardan oldinga
const double kKnightImpactY = 123.2 / kKnightCanvasH; // yerdan yuqoriga

const int kKnightFrames = 8;

String knightAsset(int i) => 'assets/images/knight_f$i.png';

/// Arena vaqti t (0..1) bo'yicha kadr raqami.
/// 0 tinch, 1-2 qilich ko'tariladi, 3 qilich tepada (yugurish shu kadrda),
/// 4-5 zarba, 6 ZARBA TEGDI (t=0.57, shu paytda zarar beriladi), 7 qaytish.
int knightFrameFor(double t) {
  if (t < 0.04) return 0;
  if (t < 0.08) return 1;
  if (t < 0.12) return 2;
  if (t < 0.50) return 3;
  if (t < 0.54) return 4;
  if (t < 0.57) return 5;
  if (t < 0.68) return 6;
  return 7;
}

/// Ritsarning bitta kadri. mirrored = true bo'lsa chapga qaraydi (dushman).
class KnightFrame extends StatelessWidget {
  const KnightFrame({
    super.key,
    required this.frame,
    required this.height,
    required this.mirrored,
    this.bob = 0,
  });

  final int frame;
  final double height;
  final bool mirrored;
  final double bob; // yugurganda ko'tarilib-tushish (piksel)

  @override
  Widget build(BuildContext context) {
    final h = height * kKnightScale;
    final w = h * kKnightCanvasW / kKnightCanvasH;
    // oyoqlar o'rtasi qahramon qutisining markaziga tushishi uchun siljitish
    final d = (kKnightCanvasW / 2 - kKnightAnchorX) * h / kKnightCanvasH;
    Widget img = Image.asset(
      knightAsset(frame.clamp(0, kKnightFrames - 1).toInt()),
      width: w,
      height: h,
      fit: BoxFit.fill,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
    if (mirrored) img = Transform.flip(flipX: true, child: img);
    return OverflowBox(
      minWidth: 0,
      minHeight: 0,
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      alignment: Alignment.bottomCenter,
      child: Transform.translate(offset: Offset(mirrored ? -d : d, -bob), child: img),
    );
  }
}

/// Qilich tekkanda: halqa, chaqnash va uchqunlar. p: 0..1
class ImpactBurst extends StatelessWidget {
  const ImpactBurst({super.key, required this.p});

  final double p;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _BurstPainter(p)));
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.p);

  final double p;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final s = size.width;
    final fade = (1 - p).clamp(0.0, 1.0).toDouble();
    final e = Curves.easeOut.transform(p);

    // yorug' chaqnash
    final fr = s * 0.30 * (1 - 0.5 * p);
    canvas.drawCircle(
      c,
      fr,
      Paint()
        ..shader = RadialGradient(colors: [
          Colors.white.withOpacity(0.95 * fade),
          const Color(0xFFFFB347).withOpacity(0.55 * fade),
          const Color(0x00FFB347),
        ]).createShader(Rect.fromCircle(center: c, radius: fr)),
    );

    // kengayuvchi halqa
    canvas.drawCircle(
      c,
      s * 0.10 + s * 0.36 * e,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1 + 6 * (1 - p)
        ..color = Colors.white.withOpacity(0.8 * fade),
    );

    // uchqunlar
    const n = 16;
    for (var i = 0; i < n; i++) {
      final ang = i * 2 * pi / n + (i % 3) * 0.12;
      final reach = s * (0.10 + 0.36 * e) * (0.6 + 0.4 * ((i * 7) % 5) / 4);
      final dir = Offset(cos(ang), sin(ang));
      canvas.drawLine(
        c + dir * (reach * 0.55),
        c + dir * reach,
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = (i.isEven ? const Color(0xFFFFD27A) : Colors.white).withOpacity(0.9 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.p != p;
}

/// Kadrlarni oldindan yuklaydi (almashganda miltillamasligi uchun)
void precacheKnight(BuildContext context) {
  for (var i = 0; i < kKnightFrames; i++) {
    precacheImage(AssetImage(knightAsset(i)), context);
  }
}
