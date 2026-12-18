import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/battle_result.dart';
import '../models/game_enums.dart';
import '../models/hero_entity.dart';

/// Uchib chiquvchi matn (zarar / davolanish)
class Popup {
  Popup(this.id, this.text, this.color, this.onEnemy);

  final int id;
  final String text;
  final int color; // ARGB
  final bool onEnemy;
}

/// Hozir bajarilayotgan zarba harakati (UI animatsiyasi uchun)
class AttackInfo {
  const AttackInfo(this.id, this.isPlayer, this.type);

  final int id;
  final bool isPlayer;
  final HeroType type;
}

/// Zarba harakatining umumiy davomiyligi va zarar tegadigan payt (ms).
/// Arena animatsiyasi (arena.dart) shu vaqtlarga moslab yozilgan.
({int total, int impact}) attackTimes(HeroType t) => switch (t) {
      HeroType.knight => (total: 1400, impact: 800),
      HeroType.archer => (total: 1650, impact: 1419),
      HeroType.mage => (total: 1300, impact: 975),
    };

/// Butun jang mantiqi: navbat, qobiliyatlar, Bot AI, g'alaba/mag'lubiyat.
/// UI faqat shu sinfning holatini o'qiydi.
class BattleController extends ChangeNotifier {
  BattleController({
    required HeroType playerType,
    required Difficulty difficulty,
    required void Function(BattleResult) onFinished,
    Random? rng,
  }) : this._(playerType, difficulty, onFinished, rng ?? Random());

  BattleController._(HeroType playerType, this.difficulty, this.onFinished, Random rng)
      : _rng = rng,
        player = HeroEntity.create(playerType),
        enemy = HeroEntity.create(
          _pickEnemy(playerType, rng),
          hpMul: difficulty.hpMul,
          atkMul: difficulty.atkMul,
        );

  static HeroType _pickEnemy(HeroType playerType, Random rng) {
    final others = HeroType.values.where((t) => t != playerType).toList();
    return others[rng.nextInt(others.length)];
  }

  final Difficulty difficulty;
  final void Function(BattleResult) onFinished;
  final Random _rng;

  final HeroEntity player;
  final HeroEntity enemy;

  BattlePhase phase = BattlePhase.playerTurn;
  int turn = 1; // o'yinchining joriy navbat raqami
  String message = 'Sizning navbatingiz!';
  bool paused = false;
  bool showResult = false;
  BattleResult? result;

  // Animatsiya holatlari
  AttackInfo? attack;
  bool playerHit = false;
  bool enemyHit = false;
  final List<Popup> popups = [];

  bool _busy = false;
  bool _cancelled = false;
  int _popupId = 0;
  int _attackId = 0;

  // ------------------------------------------------------------ tekshiruvlar
  bool canUse(AbilityType a) =>
      phase == BattlePhase.playerTurn && !_busy && !paused && player.mp >= a.cost;

  bool get canPause => phase == BattlePhase.playerTurn && !_busy;

  void cancel() => _cancelled = true;

  void togglePause() {
    if (paused) {
      paused = false;
    } else if (canPause) {
      paused = true;
    } else {
      return;
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ o'yinchi yurishi
  Future<void> playerAct(AbilityType ability) async {
    if (!canUse(ability)) return;
    _busy = true;

    await _perform(actor: player, target: enemy, ability: ability, isPlayer: true);
    if (_cancelled) return;
    if (enemy.isDead) {
      await _finish(true);
      return;
    }

    // Bot navbati: tugmalar bloklanadi
    phase = BattlePhase.botTurn;
    message = 'Dushman yurmoqda...';
    notifyListeners();
    await _wait(750);
    if (_cancelled) return;

    await _perform(actor: enemy, target: player, ability: _botChoose(), isPlayer: false);
    if (_cancelled) return;
    if (player.isDead) {
      await _finish(false);
      return;
    }

    turn += 1;
    phase = BattlePhase.playerTurn;
    _busy = false;
    message = 'Sizning navbatingiz!';
    notifyListeners();
  }

  // ------------------------------------------------------------------ Bot AI
  AbilityType _botChoose() {
    // HP 30% dan kam va MP yetsa -> davolanish
    if (enemy.hpFraction < 0.30 && enemy.mp >= AbilityType.heal.cost) {
      return AbilityType.heal;
    }
    // aks holda tasodifiy oddiy yoki kuchli zarba
    if (enemy.mp >= AbilityType.strong.cost && _rng.nextDouble() < difficulty.strongChance) {
      return AbilityType.strong;
    }
    return AbilityType.attack;
  }

  // ------------------------------------------------------ qobiliyatni bajarish
  Future<void> _perform({
    required HeroEntity actor,
    required HeroEntity target,
    required AbilityType ability,
    required bool isPlayer,
  }) async {
    final who = isPlayer ? 'Siz' : 'Dushman';

    switch (ability) {
      case AbilityType.attack:
      case AbilityType.strong:
        actor.spendMp(ability.cost);
        final raw = actor.rollAttack(_rng, strong: ability == AbilityType.strong);
        final crit = actor.lastCrit;
        final tm = attackTimes(actor.type);

        // 1) harakat boshlanadi (ritsar yuguradi, kamonchi o'q otadi, sehrgar tayoq ko'taradi)
        attack = AttackInfo(++_attackId, isPlayer, actor.type);
        notifyListeners();
        await _wait(tm.impact);
        if (_cancelled) return;

        // 2) zarba tegadi
        final dealt = target.takeDamage(raw);
        if (ability == AbilityType.attack) actor.restoreMp(5); // zarba MP tiklaydi
        _setHit(!isPlayer, true);
        _addPopup('-$dealt${crit ? ' KRIT!' : ''}', crit ? 0xFFF0A30A : 0xFFEF4444, onEnemy: isPlayer);
        message = '$who ${ability == AbilityType.strong ? 'kuchli zarba berdi' : 'zarba berdi'}: -$dealt HP';
        notifyListeners();
        await _wait(250);
        if (_cancelled) return;

        // 3) qaytish
        _setHit(!isPlayer, false);
        notifyListeners();
        await _wait(max(0, tm.total - tm.impact - 250));
        if (_cancelled) return;
        attack = null;
        notifyListeners();

      case AbilityType.shield:
        actor.spendMp(ability.cost);
        actor.shielded = true;
        _addPopup('QALQON', 0xFF0EA5E9, onEnemy: !isPlayer);
        message = '$who qalqon ko\'tardi';
        notifyListeners();
        await _wait(520);

      case AbilityType.heal:
        actor.spendMp(ability.cost);
        final healed = actor.heal(30);
        _addPopup('+$healed HP', 0xFF18B66B, onEnemy: !isPlayer);
        message = '$who davolandi: +$healed HP';
        notifyListeners();
        await _wait(520);
    }
  }

  void _setHit(bool onPlayer, bool v) {
    if (onPlayer) {
      playerHit = v;
    } else {
      enemyHit = v;
    }
  }

  void _addPopup(String text, int color, {required bool onEnemy}) {
    final p = Popup(_popupId++, text, color, onEnemy);
    popups.add(p);
    Future.delayed(const Duration(milliseconds: 1100), () {
      popups.remove(p);
      if (!_cancelled) notifyListeners();
    });
  }

  Future<void> _wait(int ms) => Future.delayed(Duration(milliseconds: ms));

  // ------------------------------------------------------------ jang tugashi
  Future<void> _finish(bool win) async {
    phase = BattlePhase.finished;
    paused = false;
    final mul = difficulty.rewardMul;
    final xp = win
        ? ((60 + player.hp ~/ 2 + max(0, 20 - turn) * 5) * mul).round()
        : 15;
    final gold = win ? (80 * mul).round() : 10;
    result = BattleResult(
      win: win,
      hpLeft: player.hp,
      maxHp: player.maxHp,
      turns: turn,
      xp: xp,
      gold: gold,
    );
    message = win ? "G'alaba!" : "Mag'lubiyat...";
    notifyListeners();

    // oxirgi zarba ko'rinib tursin
    await _wait(800);
    if (_cancelled) return;
    showResult = true;
    onFinished(result!);
    notifyListeners();
  }
}
