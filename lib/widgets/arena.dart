import 'dart:math';

import 'package:flutter/material.dart';

import '../logic/battle_controller.dart';
import '../models/game_enums.dart';
import '../models/hero_entity.dart';
import '../theme/app_theme.dart';
import 'archer_sheet.dart';
import 'hero_painter.dart';
import 'knight_sheet.dart';

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0).toDouble();
double _ease(double v) => Curves.easeInOut.transform(v);
double _lerp(double a, double b, double t) => a + (b - a) * t;

/// Zarba animatsiyasining bitta kadri
class _Frame {
  const _Frame(this.forward, this.pose, [this.shot]);

  final double forward; // yetib borish masofasining ulushi (0..1)
  final HeroPose pose;
  final double? shot; // uchib borayotgan o'q/shar: 0..1, yo'q bo'lsa null
}

/// t: 0..1 (butun harakat). attackTimes() dagi payt bilan mos:
/// ritsar 0.57, kamonchi 0.86, sehrgar 0.75 da zarba tegadi.
_Frame _frameFor(HeroType type, double t) {
  if (type == HeroType.knight) {
    final run = _ease(_seg(t, 0.10, 0.50));
    final back = _ease(_seg(t, 0.74, 1.0));
    final fwd = run * (1 - back);
    final raise = _ease(_seg(t, 0.0, 0.16));
    final slash = _seg(t, 0.50, 0.60);
    var sword = -0.9 * raise;
    sword = _lerp(sword, 0.0, Curves.easeIn.transform(slash));
    sword = _lerp(sword, 0.0, _ease(_seg(t, 0.74, 0.95)));
    final moving = (t > 0.10 && t < 0.50) || t > 0.74;
    final bob = moving ? sin(t * pi * 16).abs() * 6 : 0.0;
    final lean = 0.10 * fwd + 0.08 * slash * (1 - _seg(t, 0.74, 0.9)) - 0.06 * raise * (1 - slash);
    final step = moving ? sin(t * pi * 14) : 0.0;
    return _Frame(fwd, HeroPose(sword: sword, lean: lean, bob: bob, step: step));
  }

  if (type == HeroType.archer) {
    final walk = _ease(_seg(t, 0.0, 0.26));
    final back = _ease(_seg(t, 0.86, 1.0));
    final fwd = 0.30 * walk * (1 - back);
    final draw = t < 0.64 ? _ease(_seg(t, 0.28, 0.60)) : 0.0;
    final arrow = t < 0.64 || t > 0.93;
    final moving = t < 0.26 || t > 0.86;
    final bob = moving ? sin(t * pi * 16).abs() * 5 : 0.0;
    final shot = (t >= 0.64 && t <= 0.86) ? _seg(t, 0.64, 0.86) : null;
    final step = moving ? sin(t * pi * 14) : 0.0;
    return _Frame(fwd, HeroPose(draw: draw, arrow: arrow, lean: 0.05 * draw, bob: bob, step: step), shot);
  }

  // sehrgar
  final up = _ease(_seg(t, 0.0, 0.40));
  final down = _ease(_seg(t, 0.80, 1.0));
  final staff = up * (1 - down);
  final shot = (t >= 0.45 && t <= 0.75) ? _seg(t, 0.45, 0.75) : null;
  return _Frame(0, HeroPose(staff: staff, lean: -0.05 * staff), shot);
}

/// Jang maydoni: qahramonlar, zarba harakatlari, o'q va sehrli shar
class Arena extends StatefulWidget {
  const Arena({super.key, required this.b});

  final BattleController b;

  @override
  State<Arena> createState() => _ArenaState();
}

class _ArenaState extends State<Arena> with SingleTickerProviderStateMixin {
  late final AnimationController _ac = AnimationController(vsync: this);
  int _seen = 0;

  @override
  void didUpdateWidget(covariant Arena oldWidget) {
    super.didUpdateWidget(oldWidget);
    final a = widget.b.attack;
    if (a == null || a.id == _seen) return;
    _seen = a.id;
    final total = attackTimes(a.type).total;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _ac.duration = Duration(milliseconds: total);
      _ac.forward(from: 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheArcher(context);
    precacheKnight(context);
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.b;
    return LayoutBuilder(
      builder: (context, box) {
        final stageW = box.maxWidth;
        final heroH = (box.maxHeight * 0.95).clamp(180.0, 520.0).toDouble();
        final heroW = heroH * 200 / 260;

        final playerBase = stageW * 0.08;
        final enemyBase = stageW - stageW * 0.08 - heroW;
        final reach = max(0.0, enemyBase - playerBase - heroW * 0.7);

        return AnimatedBuilder(
          animation: _ac,
          builder: (context, _) {
            final a = b.attack;
            final t = a == null ? 0.0 : _ac.value;
            final fr = a == null ? null : _frameFor(a.type, t);
            final pAtt = a != null && a.isPlayer;
            final eAtt = a != null && !a.isPlayer;
            final knightFrame = (a != null && a.type == HeroType.knight) ? knightFrameFor(t) : 0;
            final archerFrame = (a != null && a.type == HeroType.archer) ? archerFrameFor(t) : 0;

            final playerLeft = playerBase + (pAtt ? reach * fr!.forward : 0);
            final enemyLeft = enemyBase - (eAtt ? reach * fr!.forward : 0);

            final Widget playerW = Positioned(
              left: playerLeft,
              bottom: 0,
              child: _Fighter(
                hero: b.player,
                height: heroH,
                hit: b.playerHit,
                mirrored: false,
                enemy: false,
                pose: pAtt ? fr!.pose : HeroPose.rest,
                archerFrame: pAtt ? archerFrame : 0,
                knightFrame: pAtt ? knightFrame : 0,
              ),
            );
            final Widget enemyW = Positioned(
              left: enemyLeft,
              bottom: 0,
              child: _Fighter(
                hero: b.enemy,
                height: heroH,
                hit: b.enemyHit,
                mirrored: true,
                enemy: true,
                pose: eAtt ? fr!.pose : HeroPose.rest,
                archerFrame: eAtt ? archerFrame : 0,
                knightFrame: eAtt ? knightFrame : 0,
              ),
            );

            final kids = <Widget>[
              // hujum qilayotgan qahramon ustida turadi
              if (pAtt) ...[enemyW, playerW] else ...[playerW, enemyW],
            ];

            // ritsar zarbasi tegdi (7-kadr): chaqnash va uchqunlar
            if (a != null && a.type == HeroType.knight && t > 0.57 && t < 0.74) {
              final p = _seg(t, 0.57, 0.74);
              final burst = heroH * 0.85;
              final dx = heroH * kKnightScale * kKnightImpactDx;
              final cx = pAtt ? playerLeft + heroW / 2 + dx : enemyLeft + heroW / 2 - dx;
              final cy = heroH * kKnightScale * kKnightImpactY;
              kids.add(Positioned(
                left: cx - burst / 2,
                bottom: cy - burst / 2,
                width: burst,
                height: burst,
                child: ImpactBurst(p: p),
              ));
            }

            // uchib borayotgan o'q yoki sehrli shar
            if (fr != null && fr.shot != null) {
              final p = fr.shot!;
              final isArrow = a!.type == HeroType.archer;
              final muzzleDx = heroH * kArcherScale * kArcherMuzzleDx;
              final fromX = isArrow
                  ? (pAtt ? playerLeft + heroW / 2 + muzzleDx : enemyLeft + heroW / 2 - muzzleDx)
                  : (pAtt ? playerLeft + heroW * 0.82 : enemyLeft + heroW * 0.18);
              final toX = (pAtt ? enemyBase : playerBase) + heroW * 0.5;
              final fromY = heroH * (isArrow ? kArcherScale * kArcherMuzzleY : 0.80);
              final toY = heroH * 0.55;
              final x = _lerp(fromX, toX, p);
              final y = _lerp(fromY, toY, p);
              if (isArrow) {
                final aw = heroH * 0.34;
                final ah = aw * 14 / 180;
                final ang = atan2(fromY - toY, (toX - fromX).abs());
                kids.add(Positioned(
                  left: x - aw / 2,
                  bottom: y - ah / 2,
                  child: IgnorePointer(
                    child: Transform.rotate(
                      angle: pAtt ? ang : -ang,
                      child: Transform.flip(
                        flipX: !pAtt,
                        child: Image.asset('assets/images/arrow.png', width: aw, height: ah, fit: BoxFit.fill),
                      ),
                    ),
                  ),
                ));
              } else {
                kids.add(Positioned(left: x - 18, bottom: y - 18, child: const _Orb()));
              }
            }

            kids.add(Positioned(
              top: 4,
              left: 0,
              right: 0,
              child: Center(child: Text(b.message, style: AppText.subhead)),
            ));

            // uchib chiquvchi matnlar
            for (final p in b.popups) {
              kids.add(Positioned(
                key: ValueKey(p.id),
                left: (p.onEnemy ? enemyBase : playerBase) + heroW / 2 - 80,
                width: 160,
                bottom: heroH * 0.75,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1000),
                  builder: (context, t, _) => Transform.translate(
                    offset: Offset(0, -60 * t),
                    child: Opacity(
                      opacity: (1 - t * t).clamp(0.0, 1.0).toDouble(),
                      child: Text(
                        p.text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          color: Color(p.color),
                          shadows: const [Shadow(color: Colors.black, blurRadius: 8)],
                        ),
                      ),
                    ),
                  ),
                ),
              ));
            }

            return Stack(clipBehavior: Clip.none, children: kids);
          },
        );
      },
    );
  }
}

class _Fighter extends StatelessWidget {
  const _Fighter({
    required this.hero,
    required this.height,
    required this.hit,
    required this.mirrored,
    required this.enemy,
    required this.pose,
    this.archerFrame = 0,
    this.knightFrame = 0,
  });

  final HeroEntity hero;
  final double height;
  final bool hit;
  final bool mirrored;
  final bool enemy;
  final HeroPose pose;
  final int archerFrame;
  final int knightFrame;

  @override
  Widget build(BuildContext context) {
    final w = height * 200 / 260;
    return AnimatedSlide(
      duration: const Duration(milliseconds: 120),
      offset: hit ? Offset(mirrored ? 0.06 : -0.06 , 0) : Offset.zero,
      child: SizedBox(
        width: w,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // sehrgar tayoq ko'targanda atrofi yonadi
            if (hero.type == HeroType.mage && pose.staff > 0.02)
              Container(
                width: w * 1.3,
                height: height * 0.9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    const Color(0xFF5FD8FF).withOpacity(0.38 * pose.staff),
                    const Color(0x005FD8FF),
                  ]),
                ),
              ),
            // qalqon nuri
            AnimatedOpacity(
              opacity: hero.shielded ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              child: Container(
                width: w * 0.95,
                height: height * 0.9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cyan.withOpacity(0.12),
                  border: Border.all(color: AppColors.cyan, width: 3),
                  boxShadow: [BoxShadow(color: AppColors.cyan.withOpacity(0.5), blurRadius: 24)],
                ),
              ),
            ),
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                hit ? const Color(0x88FF2020) : Colors.transparent,
                BlendMode.srcATop,
              ),
              child: hero.type == HeroType.archer
                  ? ArcherFrame(frame: archerFrame, height: height, mirrored: mirrored)
                  : hero.type == HeroType.knight
                      ? KnightFrame(frame: knightFrame, height: height, mirrored: mirrored, bob: pose.bob)
                      : HeroSprite(
                          type: hero.type,
                          height: height,
                          mirrored: mirrored,
                          enemy: enemy,
                          pose: pose,
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlashPainter extends CustomPainter {
  _SlashPainter(this.p, this.fade);

  final double p; // 0..1 siltash
  final double fade; // 1..0 so'nish

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(0, size.height * 0.5);
    final rect = Rect.fromCircle(center: center, radius: size.width * 0.95);
    final sweep = 2.3 * p;
    canvas.drawArc(
      rect,
      -1.2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16 * (1 - 0.4 * p)
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withOpacity(0.85 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawArc(
      rect.deflate(9),
      -1.2,
      sweep * 0.9,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFD27A).withOpacity(0.9 * fade),
    );
  }

  @override
  bool shouldRepaint(covariant _SlashPainter old) => old.p != p || old.fade != fade;
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter({required this.flip});

  final bool flip;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (flip) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    final cy = h / 2;
    canvas.drawLine(
      Offset(2, cy),
      Offset(w - 8, cy),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFD8C7A0),
    );
    final f = Paint()
      ..strokeWidth = 2
      ..color = const Color(0xFFE8EEF7);
    canvas.drawLine(Offset(2, cy), Offset(10, cy - 5), f);
    canvas.drawLine(Offset(2, cy), Offset(10, cy + 5), f);
    canvas.drawPath(
      Path()
        ..moveTo(w - 12, cy - 5)
        ..lineTo(w, cy)
        ..lineTo(w - 12, cy + 5)
        ..close(),
      Paint()..color = const Color(0xFFC9D4E4),
    );
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter old) => old.flip != flip;
}

class _Orb extends StatelessWidget {
  const _Orb();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Colors.white, Color(0xFF5FD8FF), Color(0xFF2A6BD8)]),
        boxShadow: [BoxShadow(color: Color(0xCC5FD8FF), blurRadius: 26, spreadRadius: 5)],
      ),
    );
  }
}
