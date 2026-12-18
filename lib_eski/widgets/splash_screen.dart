import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/app_controller.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'hero_painter.dart';

/// Ekran 1: Splash (yuklanmoqda, 100%)
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FantasyBackground(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TitleText('QAHRAMONLAR\nJANGI', size: 52),
            const SizedBox(height: 28),
            SizedBox(
              width: 140,
              height: 175,
              child: CustomPaint(painter: EmblemPainter()),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: 380,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 2400),
                curve: Curves.easeInOut,
                onEnd: () => context.read<AppController>().splashDone(),
                builder: (context, v, _) => Column(
                  children: [
                    Text('Yuklanmoqda... (${(v * 100).round()}%)', style: AppText.subhead),
                    const SizedBox(height: 10),
                    AnimatedBar(fraction: v, color: AppColors.gold, height: 12),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            const Badge11('FLUTTER DESKTOP  v1.0.0'),
          ],
        ),
      ),
    );
  }
}
