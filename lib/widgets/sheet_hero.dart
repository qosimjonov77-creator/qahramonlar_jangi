import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../models/game_enums.dart';
import 'hero_painter.dart';

/// Sprite-sheet'dan kesilgan kadrlar bilan ritsar va kamonchini jonlantiradi.
/// Kadrlar: assets/images/knight_s0..s7.png (8 kadr), archer_f0..f3.png, arrow.png
///
/// Ritsar kadri arena beradigan [HeroPose.phase] (0..1) bo'yicha tanlanadi.
/// Kamonchi kadri [HeroPose.draw] / [HeroPose.arrow] o'zgarishidan aniqlanadi.
class SheetHero extends StatefulWidget {
  const SheetHero({
    super.key,
    required this.type,
    required this.height,
    required this.mirrored,
    required this.enemy,
    required this.pose,
    required this.fallback,
    this.shotDistance,
    this.onHit,
  });

  final HeroType type;
  final double height;
  final bool mirrored;
  final bool enemy;
  final HeroPose pose;
  final Widget fallback;

  /// O'q uchadigan masofa (piksel). Berilmasa ekran kengligining 42% i.
  final double? shotDistance;

  /// Ritsar zarbasining 7-kadrida (zarba tekkan paytda) bir marta chaqiriladi.
  final VoidCallback? onHit;

  @override
  State<SheetHero> createState() => _SheetHeroState();
}

class _SheetHeroState extends State<SheetHero> with TickerProviderStateMixin {
  // ---- kanvas o'lchamlari (kesilgan kadrlar shu o'lchamda)
  static const _kw = 340.0, _kh = 318.0, _kHip = 140.0, _kBase = 302.0;
  static const _aw = 340.0, _ah = 310.0, _aHip = 150.0, _aBase = 298.0;
  // ritsar zarbasi tekkan nuqta (7-kadr, kanvas koordinatasi)
  static const _impact = Offset(292, 178);
  static const _windFps = 12.0; // tayyorlanish kadrlari (1-4)
  static const _strikeFps = 15.0; // zarba kadrlari (5-7)
  // sehrgar kanvasi va shar chiqadigan nuqta
  static const _mw = 317.0, _mh = 287.0, _mHip = 126.0, _mBase = 274.0;
  static const _orbStart = Offset(252, 125);
  // sehrgar kadrlari vaqti (ms): 2-kadr tayoq, 3 energiya, 4 shar, 5 nishon, 6 otish (shar uchadi), 7 portlash, 8 qaytish
  static const _mCuts = [0, 120, 300, 480, 600, 760, 880, 1250];
  // kamon: o'q chiqadigan joy
  static const _muzzle = Offset(232, 122);

  late final AnimationController _shot =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  late final AnimationController _wind = AnimationController(
      vsync: this, duration: Duration(milliseconds: (4 / _windFps * 1000).round()));
  late final AnimationController _strike = AnimationController(
      vsync: this, duration: Duration(milliseconds: (3 / _strikeFps * 1000).round()));
  bool _active = false; // ritsar hujumi ketyapti
  bool _struck = false; // zarba kadrlari boshlangan
  bool _hitFired = false;

  late final AnimationController _mSeq =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1250));
  int _mState = 0; // 0 tinch, 1 o'ynayapti
  bool _mArmed = true;
  bool _mFired = false;

  late final AnimationController _hit =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 480));

  // kamonchi holati: 0 tinch, 1 tortyapti, 2 otdi, 3 tiklanyapti
  int _aState = 0;
  double _peak = 0;
  bool _armed = true;
  final List<Timer> _timers = [];

  bool get _isKnight => widget.type == HeroType.knight;
  bool get _isMage => widget.type == HeroType.mage;

  @override
  void initState() {
    super.initState();
    _shot.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        _hit.forward(from: 0);
        if (!_isKnight) widget.onHit?.call(); // o'q / shar nishonga tekkan payt
      }
    });
    _mSeq.addListener(() {
      final ms = _mSeq.value * 1250;
      if (_mState == 1 && !_mFired && ms >= _mCuts[4]) {
        _mFired = true;
        _shot.forward(from: 0); // haqiqiy sehrli shar uchadi
      }
    });
    _mSeq.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _mState = 0);
    });
    _strike.addListener(() {
      // 7-kadr: zarba tekkan payt
      if (!_hitFired && _strike.value >= 2 / 3) {
        _hitFired = true;
        _hit.forward(from: 0);
        widget.onHit?.call();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isMage) {
      for (var i = 0; i < 8; i++) {
        precacheImage(AssetImage('assets/images/mage_s$i.png'), context);
      }
    } else if (_isKnight) {
      for (var i = 0; i < 8; i++) {
        precacheImage(AssetImage('assets/images/knight_s$i.png'), context);
      }
    } else {
      for (var i = 0; i < 4; i++) {
        precacheImage(AssetImage('assets/images/archer_f$i.png'), context);
      }
    }
    if (!_isKnight) precacheImage(const AssetImage('assets/images/arrow.png'), context);
  }

  @override
  void didUpdateWidget(covariant SheetHero old) {
    super.didUpdateWidget(old);
    if (_isMage) {
      _trackMage();
    } else if (_isKnight) {
      _syncKnight();
    } else {
      _trackArcher();
    }
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _shot.dispose();
    _wind.dispose();
    _mSeq.dispose();
    _strike.dispose();
    _hit.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ kamonchi
  void _trackArcher() {
    final d = widget.pose.draw;
    if (_aState == 0) {
      if (!_armed) {
        if (d < 0.03) _armed = true;
      } else if (d > 0.04) {
        _aState = 1;
        _peak = d;
      }
    } else if (_aState == 1) {
      if (d > _peak) _peak = d;
      final released =
          (_peak > 0.75 && d < _peak - 0.08) || (!widget.pose.arrow && _peak > 0.4);
      if (released) {
        _release();
      } else if (d < 0.02) {
        _aState = 0;
      }
    }
  }

  void _release() {
    _aState = 2;
    _armed = false;
    _peak = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _shot.forward(from: 0);
    });
    _timers.add(Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      setState(() => _aState = 3);
      _timers.add(Timer(const Duration(milliseconds: 320), () {
        if (!mounted) return;
        setState(() => _aState = 0);
      }));
    }));
  }

  int _archerFrame() {
    switch (_aState) {
      case 1:
        return widget.pose.draw > 0.15 ? 1 : 0;
      case 2:
        return 2;
      case 3:
        return 3;
      default:
        return 0;
    }
  }

  // ------------------------------------------------------------- sehrgar
  void _trackMage() {
    final s = widget.pose.staff;
    if (_mState == 0) {
      if (!_mArmed) {
        if (s < 0.03) _mArmed = true;
      } else if (s > 0.04) {
        _mState = 1;
        _mArmed = false;
        _mFired = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _mState == 1) _mSeq.forward(from: 0);
        });
      }
    }
  }

  int _mageFrame() {
    if (_mState != 1) return 0;
    final ms = _mSeq.value * 1250;
    for (var i = 0; i < 7; i++) {
      if (ms < _mCuts[i + 1]) return i + 1;
    }
    return 7;
  }

  // -------------------------------------------------------------- ritsar
  /// Hujum vaqti (phase) bo'yicha animatsiyani ishga tushiradi.
  /// 1-4 kadr: tayyorlanish (12 FPS), 5-7 kadr: zarba (15 FPS), 8-kadr: qaytish.
  /// Animatsiya bir marta o'ynaydi va tugagach tinch holatga qaytadi.
  void _syncKnight() {
    final t = widget.pose.phase;
    if (t < 0.02 || t >= 0.97) {
      if (_active) {
        _active = false;
        _struck = false;
        _hitFired = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _active) return;
          _wind.value = 0;
          _strike.value = 0;
        });
      }
      return;
    }
    if (!_active) {
      _active = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _active) _wind.forward(from: 0);
      });
    }
    if (t >= 0.50 && !_struck) {
      _struck = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _struck) _strike.forward(from: 0);
      });
    }
  }

  int _knightFrame(double t) {
    if (!_active) return 0; // tinch turish
    if (!_struck) return min(3, (_wind.value * 4).floor()); // 0..3
    if (_strike.status != AnimationStatus.completed) {
      return 4 + min(2, (_strike.value * 3).floor()); // 4..6
    }
    return t < 0.66 ? 6 : 7; // 7-kadrda turadi, keyin 8-kadr
  }

  // --------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) {
    final pose = widget.pose;
    final knight = _isKnight;
    final mage = _isMage;
    final cw = mage ? _mw : knight ? _kw : _aw;
    final ch = mage ? _mh : knight ? _kh : _ah;
    final hip = mage ? _mHip : knight ? _kHip : _aHip;
    final base = mage ? _mBase : knight ? _kBase : _aBase;
    final s = widget.height / 260;
    final t = pose.phase;
    String nameNow() {
      if (mage) return 'mage_s${_mageFrame()}';
      final frame = knight ? _knightFrame(t) : _archerFrame();
      return knight ? 'knight_s$frame' : 'archer_f$frame';
    }

    Widget buildSprite() => Image.asset(
      'assets/images/${nameNow()}.png',
      width: cw,
      height: ch,
      fit: BoxFit.fill,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => SizedBox(width: cw, height: ch, child: widget.fallback),
    );
    Widget sprite = mage
        ? AnimatedBuilder(animation: _mSeq, builder: (_, __) => buildSprite())
        : knight
            ? AnimatedBuilder(animation: Listenable.merge([_wind, _strike]), builder: (_, __) => buildSprite())
            : buildSprite();
    if (widget.enemy) {
      sprite = ColorFiltered(
        colorFilter: const ColorFilter.mode(Color(0x4DB01020), BlendMode.srcATop),
        child: sprite,
      );
    }

    final effects = <Widget>[];
    if (knight) {
      effects.add(Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: _hit,
            builder: (_, __) => _hit.isAnimating
                ? CustomPaint(painter: _BurstPainter(_hit.value, _impact))
                : const SizedBox.shrink(),
          ),
        ),
      ));
    } else if (!mage) {
      final travel =
          (widget.shotDistance ?? MediaQuery.sizeOf(context).width * 0.42) / s;
      effects.add(Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: Listenable.merge([_shot, _hit]),
            builder: (_, __) {
              final kids = <Widget>[];
              if (_shot.isAnimating) {
                final v = Curves.easeIn.transform(_shot.value);
                const w = 104.0 * 0.85, h = 34.0 * 0.85;
                kids.add(Positioned(
                  left: _muzzle.dx - 6 + travel * v,
                  top: _muzzle.dy - h / 2,
                  width: w,
                  height: h,
                  child: Image.asset('assets/images/arrow.png', fit: BoxFit.fill),
                ));
              }
              if (_hit.isAnimating) {
                kids.add(Positioned.fill(
                  child: CustomPaint(
                    painter: _BurstPainter(
                      _hit.value,
                      Offset(_muzzle.dx + travel + 70, _muzzle.dy),
                      small: true,
                    ),
                  ),
                ));
              }
              return Stack(clipBehavior: Clip.none, children: kids);
            },
          ),
        ),
      ));
    }

    if (mage) {
      final travel = (widget.shotDistance ?? MediaQuery.sizeOf(context).width * 0.42) / s;
      effects.add(Positioned.fill(
        child: IgnorePointer(
          child: AnimatedBuilder(
            animation: Listenable.merge([_shot, _hit]),
            builder: (_, __) {
              final kids = <Widget>[];
              if (_shot.isAnimating) {
                final v = Curves.easeIn.transform(_shot.value);
                kids.add(Positioned.fill(
                  child: CustomPaint(painter: _OrbPainter(_orbStart + Offset(travel * v, 0), v)),
                ));
              }
              if (_hit.isAnimating) {
                kids.add(Positioned.fill(
                  child: CustomPaint(
                    painter: _BurstPainter(_hit.value, Offset(_orbStart.dx + travel + 20, _orbStart.dy), blue: true),
                  ),
                ));
              }
              return Stack(clipBehavior: Clip.none, children: kids);
            },
          ),
        ),
      ));
    }

    final canvas = SizedBox(
      width: cw,
      height: ch,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: hip - 55,
            top: base - 8,
            width: 110,
            height: 14,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0x59000000),
                borderRadius: BorderRadius.all(Radius.elliptical(55, 7)),
              ),
            ),
          ),
          sprite,
          ...effects,
        ],
      ),
    );

    return SizedBox(
      width: widget.height * 200 / 260,
      height: widget.height,
      child: Transform.flip(
        flipX: widget.mirrored,
        child: Transform.translate(
          offset: Offset((cw / 2 - hip) * s, -pose.bob * s),
          child: Transform.rotate(
            angle: pose.lean,
            alignment: Alignment.bottomCenter,
            child: OverflowBox(
              alignment: Alignment.bottomCenter,
              minWidth: 0,
              minHeight: 0,
              maxWidth: double.infinity,
              maxHeight: double.infinity,
              child: SizedBox(
                width: cw * s,
                height: ch * s,
                child: FittedBox(fit: BoxFit.fill, clipBehavior: Clip.none, child: canvas),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================ zarba zarralari (uchqun)
class _BurstPainter extends CustomPainter {
  _BurstPainter(this.p, this.center, {this.small = false, this.blue = false});
  final double p;
  final Offset center;
  final bool small;
  final bool blue;

  @override
  void paint(Canvas canvas, Size size) {
    final k = small ? 0.6 : 1.0;
    final out = Curves.easeOut.transform(p);
    final a = (1 - p).clamp(0.0, 1.0).toDouble();

    // yorug' chaqnash
    canvas.drawCircle(
      center,
      (14 + 46 * out) * k,
      Paint()
        ..shader = RadialGradient(colors: [
          Colors.white.withOpacity(0.9 * a * a),
          (blue ? const Color(0xFF7FA8FF) : const Color(0xFFFFB347)).withOpacity(0.55 * a * a),
          blue ? const Color(0x005A6CFF) : const Color(0x00FF8A00),
        ]).createShader(Rect.fromCircle(center: center, radius: (14 + 46 * out) * k)),
    );
    // zarba halqasi
    canvas.drawCircle(
      center,
      (8 + 64 * out) * k,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4 * a
        ..color = Colors.white.withOpacity(0.8 * a),
    );
    // uchqunlar
    final r = Random(11);
    for (var i = 0; i < 20; i++) {
      final ang = r.nextDouble() * 2 * pi;
      final speed = (50 + r.nextDouble() * 120) * k;
      final len = (6 + r.nextDouble() * 12) * k * a;
      final dir = Offset(cos(ang), sin(ang));
      final pos = center + dir * (speed * out) + Offset(0, 70 * p * p * k);
      canvas.drawLine(
        pos - dir * len,
        pos,
        Paint()
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = Color.lerp(blue ? const Color(0xFFDDEEFF) : const Color(0xFFFFF3C4), blue ? const Color(0xFF7A5CFF) : const Color(0xFFFF9A2E), r.nextDouble())!
              .withOpacity(a),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => old.p != p || old.center != center;
}

// ===================================================== uchuvchi sehrli shar
class _OrbPainter extends CustomPainter {
  _OrbPainter(this.pos, this.v);
  final Offset pos;
  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    // iz
    for (var i = 6; i >= 1; i--) {
      final o = pos - Offset(i * 13.0, 0);
      canvas.drawCircle(
        o,
        14 - i * 1.6,
        Paint()
          ..color = const Color(0xFF6FA0FF).withOpacity(0.38 - i * 0.05)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    canvas.drawCircle(
      pos,
      26,
      Paint()
        ..color = const Color(0xFF6A7CFF).withOpacity(0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(pos, 14, Paint()..color = const Color(0xFF8FB4FF));
    canvas.drawCircle(pos, 8, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _OrbPainter old) => old.pos != pos;
}
