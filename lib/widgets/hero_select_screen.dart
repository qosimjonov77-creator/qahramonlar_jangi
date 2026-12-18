import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/app_controller.dart';
import '../models/game_enums.dart';
import '../models/hero_entity.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'hero_painter.dart';

/// Ekran 4: Qahramonni tanlash + qiyinlik + rekord
class HeroSelectScreen extends StatelessWidget {
  const HeroSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = app.stats;

    return FantasyBackground(
      castle: false,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 20, 32, 22),
          child: Column(
            children: [
              Row(
                children: [
                  GameButton(
                    label: 'ORQAGA',
                    icon: Icons.arrow_back,
                    ghost: true,
                    height: 40,
                    fontSize: 13,
                    onPressed: app.goHub,
                  ),
                  const Spacer(),
                  const TitleText('QAHRAMONNI TANLANG', size: 28),
                  const Spacer(),
                  const SizedBox(width: 110),
                ],
              ),
              const SizedBox(height: 14),
              // qiyinlik tablari
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final d in Difficulty.values) ...[
                    _DifficultyTab(
                      label: d.label,
                      selected: d == app.difficulty,
                      onTap: () => app.setDifficulty(d),
                    ),
                    if (d != Difficulty.values.last) const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final t in HeroType.values) ...[
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 290),
                          child: _HeroCard(
                            type: t,
                            selected: t == app.selectedHero,
                            onTap: () => app.selectHero(t),
                          ),
                        ),
                      ),
                      if (t != HeroType.values.last) const SizedBox(width: 18),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                "Jami g'alabalar: ${s.wins}   •   Eng tez g'alaba: ${s.bestTurns == 0 ? '—' : '${s.bestTurns} navbat'}",
                style: AppText.body.copyWith(color: AppColors.dim),
              ),
              const SizedBox(height: 12),
              GameButton(
                label: 'JANGNI BOSHLASH',
                icon: Icons.play_arrow,
                color: AppColors.emerald,
                height: 56,
                fontSize: 20,
                width: 340,
                onPressed: app.startBattle,
              ),
              const SizedBox(height: 8),
              const Badge11('← →  TANLASH   •   ENTER  BOSHLASH   •   ESC  ORQAGA'),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyTab extends StatelessWidget {
  const _DifficultyTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 110,
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.emerald.withOpacity(0.25) : AppColors.dark.withOpacity(0.8),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? AppColors.emerald : AppColors.dim.withOpacity(0.5), width: 2),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.dim,
              fontWeight: FontWeight.w800,
              fontSize: 13,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.type, required this.selected, required this.onTap});

  final HeroType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final h = HeroEntity.create(type);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedScale(
          scale: selected ? 1.0 : 0.93,
          duration: const Duration(milliseconds: 180),
          child: Opacity(
            opacity: selected ? 1 : 0.7,
            child: GamePanel(
              borderColor: selected ? AppColors.gold : AppColors.dim.withOpacity(0.4),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: HeroSprite(type: type, height: 260),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(h.name, style: AppText.title.copyWith(fontSize: 22, color: selected ? AppColors.gold : AppColors.text)),
                  const SizedBox(height: 8),
                  _stat('HP', h.maxHp, 130, AppColors.crimson),
                  _stat('MP', h.maxMp, 100, AppColors.cyan),
                  _stat('ATK', h.atk, 30, AppColors.gold),
                  const SizedBox(height: 8),
                  Text(
                    h.trait,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body.copyWith(fontSize: 12, color: AppColors.dim),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, int value, int max, Color c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            SizedBox(width: 34, child: Text(label, style: AppText.badge)),
            Expanded(child: AnimatedBar(fraction: value / max, color: c, height: 10)),
            SizedBox(
              width: 36,
              child: Text('$value', textAlign: TextAlign.right, style: AppText.body.copyWith(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );
}
