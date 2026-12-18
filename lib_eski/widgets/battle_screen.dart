import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/app_controller.dart';
import '../logic/battle_controller.dart';
import '../models/game_enums.dart';
import '../models/hero_entity.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'hero_painter.dart';

/// Ekran 5: Jang arenasi (+ pauza va natija oynasi)
class BattleScreen extends StatelessWidget {
  const BattleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final battle = context.select<AppController, BattleController?>((a) => a.battle);
    if (battle == null) return const SizedBox.shrink();
    return ChangeNotifierProvider<BattleController>.value(
      value: battle,
      child: const _BattleView(),
    );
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
              _TopBar(b: b),
              Expanded(child: _Arena(b: b)),
              _AbilityBar(b: b),
            ],
          ),
          if (b.paused) _PauseOverlay(b: b),
          if (b.showResult && b.result != null) _ResultOverlay(b: b),
        ],
      ),
    );
  }
}

// ======================================================================== top
class _TopBar extends StatelessWidget {
  const _TopBar({required this.b});

  final BattleController b;

  @override
  Widget build(BuildContext context) {
    final yourTurn = b.phase == BattlePhase.playerTurn;
    final finished = b.phase == BattlePhase.finished;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _FighterPanel(hero: b.player, label: 'PLAYER')),
          SizedBox(
            width: 200,
            child: Column(
              children: [
                const Text('VS', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: AppColors.gold)),
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.dark.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: finished ? AppColors.dim : (yourTurn ? AppColors.emerald : AppColors.crimson),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    'TURN ${b.turn}',
                    style: AppText.subhead.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 4),
                Badge11(
                  finished ? 'JANG TUGADI' : (yourTurn ? 'SIZNING NAVBATINGIZ' : 'DUSHMAN NAVBATI'),
                  color: yourTurn ? AppColors.emerald : AppColors.crimson,
                ),
              ],
            ),
          ),
          Expanded(child: _FighterPanel(hero: b.enemy, label: 'DUSHMAN', right: true)),
        ],
      ),
    );
  }
}

class _FighterPanel extends StatelessWidget {
  const _FighterPanel({required this.hero, required this.label, this.right = false});

  final HeroEntity hero;
  final String label;
  final bool right;

  @override
  Widget build(BuildContext context) {
    return GamePanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderColor: right ? AppColors.crimson.withOpacity(0.6) : AppColors.cyan.withOpacity(0.6),
      radius: 12,
      child: Column(
        crossAxisAlignment: right ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: right ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              Text(hero.name, style: AppText.subhead.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Badge11(label),
            ],
          ),
          const SizedBox(height: 6),
          AnimatedBar(
            fraction: hero.hpFraction,
            color: hpColor(hero.hpFraction),
            height: 18,
            label: 'HP  ${hero.hp}/${hero.maxHp}',
          ),
          const SizedBox(height: 5),
          AnimatedBar(
            fraction: hero.mpFraction,
            color: AppColors.cyan,
            height: 14,
            label: 'MP  ${hero.mp}/${hero.maxMp}',
          ),
        ],
      ),
    );
  }
}

// ===================================================================== arena
class _Arena extends StatelessWidget {
  const _Arena({required this.b});

  final BattleController b;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final stageW = box.maxWidth;
        final stageH = box.maxHeight;
        final heroH = (stageH * 0.78).clamp(170.0, 340.0).toDouble();
        final heroW = heroH * 200 / 260;
        final bottom = stageH * 0.06;

        final playerBase = stageW * 0.16;
        final enemyBase = stageW - stageW * 0.16 - heroW;
        final lunge = stageW * 0.17;

        final playerLeft = playerBase + (b.playerLunging ? lunge : 0);
        final enemyLeft = enemyBase - (b.enemyLunging ? lunge : 0);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // zamin
            Positioned(
              left: stageW * 0.06,
              right: stageW * 0.06,
              bottom: bottom - 6,
              height: 26,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  gradient: RadialGradient(
                    colors: [Colors.white.withOpacity(0.10), Colors.transparent],
                  ),
                ),
              ),
            ),
            // xabar
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    key: ValueKey(b.message),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(b.message, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ),
            // o'yinchi
            AnimatedPositioned(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              left: playerLeft,
              bottom: bottom,
              child: _Fighter(
                hero: b.player,
                height: heroH,
                hit: b.playerHit,
                mirrored: false,
                enemy: false,
              ),
            ),
            // dushman
            AnimatedPositioned(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              left: enemyLeft,
              bottom: bottom,
              child: _Fighter(
                hero: b.enemy,
                height: heroH,
                hit: b.enemyHit,
                mirrored: true,
                enemy: true,
              ),
            ),
            // uchib chiquvchi matnlar
            for (final p in b.popups)
              Positioned(
                key: ValueKey(p.id),
                left: (p.onEnemy ? enemyBase : playerBase) + heroW / 2 - 70,
                width: 140,
                bottom: bottom + heroH * 0.85,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeOut,
                  builder: (context, t, _) => Transform.translate(
                    offset: Offset(0, -56 * t),
                    child: Opacity(
                      opacity: (1 - t * t).clamp(0.0, 1.0).toDouble(),
                      child: Text(
                        p.text,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Color(p.color),
                          shadows: const [Shadow(color: Colors.black, blurRadius: 6)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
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
  });

  final HeroEntity hero;
  final double height;
  final bool hit;
  final bool mirrored;
  final bool enemy;

  @override
  Widget build(BuildContext context) {
    final w = height * 200 / 260;
    return AnimatedSlide(
      duration: const Duration(milliseconds: 120),
      offset: hit ? Offset(mirrored ? 0.06 : -0.06, 0) : Offset.zero,
      child: SizedBox(
        width: w,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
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
              child: HeroSprite(type: hero.type, height: height, mirrored: mirrored, enemy: enemy),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================ qobiliyat tugmalari
class _AbilityBar extends StatelessWidget {
  const _AbilityBar({required this.b});

  final BattleController b;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, AppColors.darker.withOpacity(0.9)],
        ),
      ),
      child: Row(
        children: [
          for (final a in AbilityType.values) ...[
            Expanded(
              child: _AbilityButton(
                ability: a,
                enabled: b.canUse(a),
                onTap: () => b.playerAct(a),
              ),
            ),
            const SizedBox(width: 12),
          ],
          SizedBox(
            width: 130,
            child: GameButton(
              label: 'PAUZA',
              icon: Icons.pause,
              ghost: true,
              height: 64,
              fontSize: 14,
              onPressed: b.canPause ? b.togglePause : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _AbilityButton extends StatefulWidget {
  const _AbilityButton({required this.ability, required this.enabled, required this.onTap});

  final AbilityType ability;
  final bool enabled;
  final VoidCallback onTap;

  @override
  State<_AbilityButton> createState() => _AbilityButtonState();
}

class _AbilityButtonState extends State<_AbilityButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final a = widget.ability;
    final en = widget.enabled;
    return MouseRegion(
      cursor: en ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: en ? widget.onTap : null,
        child: Opacity(
          opacity: en ? 1 : 0.4,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(a.color, Colors.white, _hover && en ? 0.28 : 0.12)!,
                  a.color.withOpacity(0.85),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.5),
              boxShadow: [BoxShadow(color: a.color.withOpacity(0.35), blurRadius: 12)],
            ),
            child: Row(
              children: [
                Icon(a.icon, color: Colors.white, size: 26),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          a.label,
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      Text(
                        a.cost == 0 ? '0 MP  (+5 MP)' : '-${a.cost} MP',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(a.key, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ================================================================== pauza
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
