class BattleResult {
  const BattleResult({
    required this.win,
    required this.hpLeft,
    required this.maxHp,
    required this.turns,
    required this.xp,
    required this.gold,
  });

  final bool win;
  final int hpLeft;
  final int maxHp;
  final int turns; // sarflangan navbatlar soni
  final int xp;
  final int gold;
}
