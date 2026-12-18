import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/app_controller.dart';
import '../models/hero_entity.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'hero_painter.dart';

/// Ekran 3: Bosh menyu / Hub
class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final s = app.stats;
    final hero = HeroEntity.create(app.selectedHero);

    return FantasyBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                children: [
                  const TitleText('QAHRAMONLAR JANGI', size: 24),
                  const Spacer(),
                  _Chip(icon: Icons.monetization_on, color: AppColors.gold, text: '${s.gold}'),
                  const SizedBox(width: 10),
                  GameButton(
                    label: 'CHIQISH',
                    icon: Icons.logout,
                    ghost: true,
                    height: 40,
                    fontSize: 13,
                    onPressed: app.logout,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 300, child: _ProfileCard(app: app)),
                    const SizedBox(width: 22),
                    Expanded(
                      child: GamePanel(
                        child: Column(
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.contain,
                                      child: HeroSprite(type: app.selectedHero, height: 320),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(hero.name, style: AppText.title),
                            const SizedBox(height: 4),
                            Text(hero.trait, style: AppText.body.copyWith(color: AppColors.dim)),
                            const SizedBox(height: 16),
                            GameButton(
                              label: 'JANGGA KIRISH',
                              icon: Icons.sports_martial_arts,
                              height: 58,
                              fontSize: 20,
                              width: 340,
                              onPressed: app.goHeroSelect,
                            ),
                            const SizedBox(height: 8),
                            const Badge11('ENTER — QAHRAMON TANLASH'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.dark.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.6)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 6),
        Text(text, style: AppText.subhead.copyWith(fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.app});

  final AppController app;

  @override
  Widget build(BuildContext context) {
    final s = app.stats;
    final name = app.user ?? '';
    return GamePanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.gold,
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF2A1A00)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name.toUpperCase(),
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.subhead.copyWith(fontWeight: FontWeight.w800)),
                    Badge11('LEVEL ${s.level}${app.isGuest ? '  •  MEHMON' : ''}', color: AppColors.gold),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AnimatedBar(fraction: s.levelProgress, color: AppColors.gold, height: 12),
          const SizedBox(height: 4),
          Badge11('XP: ${s.xp % 300} / 300'),
          const SizedBox(height: 20),
          const Badge11('STATISTIKA'),
          const SizedBox(height: 8),
          _row("Jami g'alabalar", '${s.wins}', AppColors.emerald),
          _row("Mag'lubiyatlar", '${s.losses}', AppColors.crimson),
          _row("Eng tez g'alaba", s.bestTurns == 0 ? '—' : '${s.bestTurns} navbat', AppColors.cyan),
        ],
      ),
    );
  }

  Widget _row(String k, String v, Color c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: AppText.body.copyWith(color: AppColors.dim)),
            Text(v, style: AppText.subhead.copyWith(color: c, fontWeight: FontWeight.w800)),
          ],
        ),
      );
}
