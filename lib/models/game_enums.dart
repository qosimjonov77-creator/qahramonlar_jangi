import 'package:flutter/material.dart';

enum HeroType { knight, mage, archer }

enum Difficulty {
  easy,
  normal,
  hard;

  String get label => switch (this) {
        Difficulty.easy => 'OSON',
        Difficulty.normal => "O'RTA",
        Difficulty.hard => 'QIYIN',
      };

  /// Dushman HP ko'paytirgichi
  double get hpMul => switch (this) {
        Difficulty.easy => 0.85,
        Difficulty.normal => 1.0,
        Difficulty.hard => 1.15,
      };

  /// Dushman ATK ko'paytirgichi
  double get atkMul => switch (this) {
        Difficulty.easy => 0.9,
        Difficulty.normal => 1.0,
        Difficulty.hard => 1.1,
      };

  /// Bot kuchli zarbani tanlash ehtimoli (MP yetsa)
  double get strongChance => switch (this) {
        Difficulty.easy => 0.30,
        Difficulty.normal => 0.50,
        Difficulty.hard => 0.65,
      };

  double get rewardMul => switch (this) {
        Difficulty.easy => 1.0,
        Difficulty.normal => 1.5,
        Difficulty.hard => 2.0,
      };
}

enum AbilityType {
  attack,
  strong,
  shield,
  heal;

  String get label => switch (this) {
        AbilityType.attack => 'ZARBA',
        AbilityType.strong => 'KUCHLI ZARBA',
        AbilityType.shield => 'QALQON',
        AbilityType.heal => 'DAVOLANISH',
      };

  int get cost => switch (this) {
        AbilityType.attack => 0,
        AbilityType.strong => 20,
        AbilityType.shield => 15,
        AbilityType.heal => 25,
      };

  IconData get icon => switch (this) {
        AbilityType.attack => Icons.gavel,
        AbilityType.strong => Icons.local_fire_department,
        AbilityType.shield => Icons.shield,
        AbilityType.heal => Icons.favorite,
      };

  Color get color => switch (this) {
        AbilityType.attack => const Color(0xFFEF4444),
        AbilityType.strong => const Color(0xFFF0A30A),
        AbilityType.shield => const Color(0xFF0EA5E9),
        AbilityType.heal => const Color(0xFF18B66B),
      };

  String get key => '${index + 1}';
}

enum BattlePhase { playerTurn, botTurn, finished }
