
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/app_controller.dart';
import '../logic/battle_controller.dart';
import '../models/game_enums.dart';
import '../models/hero_entity.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'arena.dart';
import 'hero_painter.dart';

/// Jang arenasi: portretli HUD, yuradigan qahramonlar, dumaloq tugmalar
class BattleScreen extends StatelessWidget {
  const BattleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final battle = context.select<AppController, BattleController?>((a) => a.battle);
    if (battle == null) return const SizedBox.shrink();
    return ChangeNotifierProvider<BattleController>.value(value: battle, child: const _BattleView());
  }
}

class _BattleView extends StatelessWidget {
  const _BattleView();

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BattleController>();
    return FantasyBackground(
      castle: false,
      child: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _Hud(hero: b.player)),
                    SizedBox(
                      width: 190,
                      child: Column(
                        children: [
                          const TitleText('VS', size: 34),
                          Badge11('TURN ${b.turn}', color: AppColors.text),
                          const SizedBox(height: 6),
                          _Round(icon: Icons.pause, size: 42, onTap: b.canPause ? b.togglePause : null),
                        ],
                      ),
                    ),
                    Expanded(child: _Hud(hero: b.enemy, right: true)),
                  ],
                ),
              ),
              Expanded(child: Arena(b: b)),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final a in AbilityType.values)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          children: [
                            _Round(
                              icon: a.icon,
                              size: 68,
                              color: a.color,
                              badge: a.key,
                              onTap: b.canUse(a) ? () => b.playerAct(a) : null,
                            ),
                            const SizedBox(height: 4),
                            Badge11(a.label, color: AppColors.text),
                            Badge11(a.cost == 0 ? '+5 MP' : '-${a.cost} MP'),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (b.paused) _PauseOverlay(b: b),
          if (b.showResult && b.result != null) _ResultOverlay(b: b),
        ],
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({required this.icon, required this.size, required this.onTap, this.color = AppColors.panel, this.badge});
  final IconData icon;
  final double size;
  final VoidCallback? onTap;
  final Color color;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold, width: 3),
              gradient: RadialGradient(colors: [color, Color.lerp(color, Colors.black, 0.75)!]),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 14)],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: Colors.white, size: size * 0.45),
                if (badge != null) Positioned(bottom: 3, child: Badge11(badge!, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _picture(HeroType type, bool mirrored, {BoxFit fit = BoxFit.contain, Alignment at = Alignment.bottomCenter}) =>
    Directionality(
      textDirection: mirrored ? TextDirection.rtl : TextDirection.ltr,
      child: Image.asset(
        'assets/images/${type.name}.png',
        fit: fit,
        alignment: at,
        matchTextDirection: true,
        errorBuilder: (_, __, ___) => HeroSprite(type: type, mirrored: mirrored),
      ),
    );

class _Hud extends StatelessWidget {
  const _Hud({required this.hero, this.right = false});
  final HeroEntity hero;
  final bool right;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      width: 70,
      height: 70,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.panel,
        border: Border.all(color: AppColors.gold, width: 3),
      ),
      child: _picture(hero.type, right, fit: BoxFit.cover, at: Alignment.topCenter),
    );
    final bars = Expanded(
      child: Column(
        crossAxisAlignment: right ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(hero.name, style: AppText.subhead),
          const SizedBox(height: 4),
          AnimatedBar(
            fraction: hero.hpFraction,
            color: right ? AppColors.crimson : AppColors.emerald,
            height: 20,
            label: '${hero.hp} / ${hero.maxHp}',
          ),
          const SizedBox(height: 3),
          AnimatedBar(fraction: hero.mpFraction, color: AppColors.cyan, height: 12),
        ],
      ),
    );
    return Row(children: right ? [bars, const SizedBox(width: 8), face] : [face, const SizedBox(width: 8), bars]);
  }
}

class _PauseOverlay extends StatelessWidget {
  const _PauseOverlay({required this.b});

  final BattleController b;

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppController>();
    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.6),
        child: Center(
          child: SizedBox(
            width: 340,
            child: GamePanel(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('PAUZA', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.cyan, letterSpacing: 4)),
                  const SizedBox(height: 18),
                  GameButton(label: 'DAVOM ETISH', icon: Icons.play_arrow, color: AppColors.emerald, width: 260, onPressed: b.togglePause),
                  const SizedBox(height: 10),
                  GameButton(label: 'QAYTA BOSHLASH', icon: Icons.refresh, width: 260, onPressed: app.rematch),
                  const SizedBox(height: 10),
                  GameButton(label: 'BOSH MENYU', icon: Icons.home, ghost: true, width: 260, onPressed: app.goHub),
                  const SizedBox(height: 10),
                  const Badge11('ESC — DAVOM ETISH'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================ natija oynasi
class _ResultOverlay extends StatelessWidget {
  const _ResultOverlay({required this.b});

  final BattleController b;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final r = b.result!;
    final win = r.win;
    final accent = win ? AppColors.gold : AppColors.crimson;

    return Positioned.fill(
      child: Container(
        color: Colors.black.withOpacity(0.62),
        child: Center(
          child: SizedBox(
            width: 400,
            child: GamePanel(
              borderColor: accent,
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(win ? Icons.workspace_premium : Icons.sentiment_very_dissatisfied, size: 54, color: accent),
                  const SizedBox(height: 6),
                  TitleText(win ? "G'ALABA!" : "MAG'LUBIYAT", size: 38),
                  const SizedBox(height: 16),
                  _row('QOLGAN HP', '${r.hpLeft}/${r.maxHp}', Colors.white),
                  _row('NAVBATLAR', '${r.turns}', Colors.white),
                  _row('OLINGAN XP', '+${r.xp}', AppColors.emerald),
                  _row('OLINGAN TILLA', '+${r.gold}', AppColors.gold),
                  _row("JAMI G'ALABALAR", '${app.stats.wins}', AppColors.cyan),
                  const SizedBox(height: 18),
                  GameButton(
                    label: "YANA O'YNASH",
                    icon: Icons.refresh,
                    color: AppColors.emerald,
                    width: double.infinity,
                    onPressed: app.rematch,
                  ),
                  const SizedBox(height: 10),
                  GameButton(
                    label: 'BOSH MENYU',
                    icon: Icons.home,
                    ghost: true,
                    width: double.infinity,
                    onPressed: app.goHub,
                  ),
                  const SizedBox(height: 10),
                  const Badge11('ENTER — YANA O\'YNASH   •   ESC — MENYU'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v, Color c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: AppText.badge.copyWith(fontSize: 13)),
            Text(v, style: AppText.subhead.copyWith(color: c, fontWeight: FontWeight.w800)),
          ],
        ),
      );
}
