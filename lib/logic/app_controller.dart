import 'package:flutter/foundation.dart';

import '../models/battle_result.dart';
import '../models/game_enums.dart';
import '../models/player_stats.dart';
import '../storage/profile_repository.dart';
import 'battle_controller.dart';

enum AppScreen { splash, login, hub, heroSelect, battle }

/// Ilova holati: ekranlar, kirish, tanlov, statistika.
class AppController extends ChangeNotifier {
  AppController(this.repo) {
    selectedHero = repo.lastHero;
    difficulty = repo.lastDifficulty;
  }

  final ProfileRepository repo;

  AppScreen screen = AppScreen.splash;
  String? user;
  PlayerStats stats = const PlayerStats();
  String? authError;

  late HeroType selectedHero;
  late Difficulty difficulty;

  BattleController? battle;
  int battleId = 0;

  bool get isGuest => user == ProfileRepository.guestName;

  // ------------------------------------------------------------------ splash
  void splashDone() {
    if (screen != AppScreen.splash) return;
    final u = repo.sessionUser;
    if (u != null) {
      _enter(u);
    } else {
      screen = AppScreen.login;
      notifyListeners();
    }
  }

  // ------------------------------------------------------------------ kirish
  bool login(String rawName, String pass) {
    final name = rawName.trim();
    if (name.isEmpty) return _fail('Foydalanuvchi nomini kiriting');
    if (!repo.userExists(name)) {
      return _fail("Bunday foydalanuvchi yo'q. Avval ro'yxatdan o'ting");
    }
    if (!repo.verify(name, pass)) return _fail("Parol noto'g'ri");
    _enter(repo.canonicalName(name));
    return true;
  }

  Future<bool> register(String rawName, String pass) async {
    final name = rawName.trim();
    if (name.length < 3) return _fail("Nom kamida 3 ta belgi bo'lsin");
    if (name.length > 14) return _fail("Nom 14 ta belgidan oshmasin");
    if (name.toLowerCase() == ProfileRepository.guestName.toLowerCase()) {
      return _fail('Bu nom band');
    }
    if (pass.length < 4) return _fail("Parol kamida 4 ta belgi bo'lsin");
    if (repo.userExists(name)) return _fail('Bu nom band');
    await repo.addUser(name, pass);
    _enter(name);
    return true;
  }

  void guest() => _enter(ProfileRepository.guestName);

  void logout() {
    repo.setSession(null);
    user = null;
    stats = const PlayerStats();
    authError = null;
    screen = AppScreen.login;
    notifyListeners();
  }

  bool _fail(String msg) {
    authError = msg;
    notifyListeners();
    return false;
  }

  void _enter(String name) {
    user = name;
    authError = null;
    stats = repo.loadStats(name);
    repo.setSession(name);
    screen = AppScreen.hub;
    notifyListeners();
  }

  void clearError() {
    if (authError != null) {
      authError = null;
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------- navigatsiya
  void goHub() {
    battle?.cancel();
    battle = null;
    screen = AppScreen.hub;
    notifyListeners();
  }

  void goHeroSelect() {
    screen = AppScreen.heroSelect;
    notifyListeners();
  }

  void selectHero(HeroType t) {
    selectedHero = t;
    notifyListeners();
  }

  void cycleHero(int delta) {
    final n = HeroType.values.length;
    selectedHero = HeroType.values[(selectedHero.index + delta + n) % n];
    notifyListeners();
  }

  void setDifficulty(Difficulty d) {
    difficulty = d;
    notifyListeners();
  }

  // ---------------------------------------------------------------------- jang
  void startBattle() {
    battle?.cancel();
    repo.saveSelection(selectedHero, difficulty);
    battle = BattleController(
      playerType: selectedHero,
      difficulty: difficulty,
      onFinished: _onBattleFinished,
    );
    battleId++;
    screen = AppScreen.battle;
    notifyListeners();
  }

  void rematch() => startBattle();

  void _onBattleFinished(BattleResult r) {
    final name = user;
    if (name == null) return;
    var best = stats.bestTurns;
    if (r.win && (best == 0 || r.turns < best)) best = r.turns; // eng tez g'alaba
    stats = stats.copyWith(
      wins: stats.wins + (r.win ? 1 : 0),
      losses: stats.losses + (r.win ? 0 : 1),
      bestTurns: best,
      xp: stats.xp + r.xp,
      gold: stats.gold + r.gold,
    );
    repo.saveStats(name, stats);
    notifyListeners();
  }
}
