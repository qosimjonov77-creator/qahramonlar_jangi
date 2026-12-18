class PlayerStats {
  const PlayerStats({
    this.wins = 0,
    this.losses = 0,
    this.bestTurns = 0, // 0 = hali g'alaba yo'q
    this.xp = 0,
    this.gold = 0,
  });

  final int wins;
  final int losses;
  final int bestTurns;
  final int xp;
  final int gold;

  int get level => xp ~/ 300 + 1;
  double get levelProgress => (xp % 300) / 300;

  PlayerStats copyWith({int? wins, int? losses, int? bestTurns, int? xp, int? gold}) => PlayerStats(
        wins: wins ?? this.wins,
        losses: losses ?? this.losses,
        bestTurns: bestTurns ?? this.bestTurns,
        xp: xp ?? this.xp,
        gold: gold ?? this.gold,
      );

  Map<String, dynamic> toJson() =>
      {'w': wins, 'l': losses, 'b': bestTurns, 'x': xp, 'g': gold};

  factory PlayerStats.fromJson(Map<String, dynamic> j) => PlayerStats(
        wins: (j['w'] as int?) ?? 0,
        losses: (j['l'] as int?) ?? 0,
        bestTurns: (j['b'] as int?) ?? 0,
        xp: (j['x'] as int?) ?? 0,
        gold: (j['g'] as int?) ?? 0,
      );
}
