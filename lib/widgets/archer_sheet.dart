import 'package:flutter/material.dart';

/// Kamonchi kadrlari: assets/images/archer_f0.png ... archer_f7.png
/// Hamma kadr bir xil kanvasda, oyoq tagi pastda, oyoqlar o'rtasi kanvas markazida.
const double kArcherCanvasW = 250;
const double kArcherCanvasH = 284;

/// Kamonchi qahramon balandligiga nisbatan qancha katta ko'rinadi.
/// Juda katta/kichik bo'lsa, shu sonni o'zgartiring.
const double kArcherScale = 1.12;

/// O'q kamondan chiqadigan nuqta (kanvas balandligiga nisbatan)
const double kArcherMuzzleDx = 70 / kArcherCanvasH; // markazdan oldinga
const double kArcherMuzzleY = 0.69; // yerdan yuqoriga

const int kArcherFrames = 8;

String archerAsset(int i) => 'assets/images/archer_f$i.png';

/// Arena vaqti t (0..1) bo'yicha kadr raqami.
/// 0 tinch, 1 o'q qo'yish, 2 tortish, 3 to'liq tortilgan, 4 nishon,
/// 5 o'q uchib chiqdi (arena shu paytda o'qni uchiradi, t=0.64),
/// 6 zarbadan keyin, 7 qaytish.
int archerFrameFor(double t) {
  if (t < 0.28) return 0;
  if (t < 0.36) return 1;
  if (t < 0.46) return 2;
  if (t < 0.56) return 3;
  if (t < 0.64) return 4;
  if (t < 0.72) return 5;
  if (t < 0.82) return 6;
  if (t < 0.93) return 7;
  return 0;
}

/// Kamonchining bitta kadri. mirrored = true bo'lsa chapga qaraydi (dushman).
class ArcherFrame extends StatelessWidget {
  const ArcherFrame({
    super.key,
    required this.frame,
    required this.height,
    required this.mirrored,
  });

  final int frame;
  final double height;
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    final h = height * kArcherScale;
    final w = h * kArcherCanvasW / kArcherCanvasH;
    Widget img = Image.asset(
      archerAsset(frame.clamp(0, kArcherFrames - 1).toInt()),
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
      child: img,
    );
  }
}

/// Kadrlarni oldindan yuklaydi (almashganda miltillamasligi uchun)
void precacheArcher(BuildContext context) {
  for (var i = 0; i < kArcherFrames; i++) {
    precacheImage(AssetImage(archerAsset(i)), context);
  }
  precacheImage(const AssetImage('assets/images/arrow.png'), context);
}
