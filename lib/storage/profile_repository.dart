import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/game_enums.dart';
import '../models/player_stats.dart';

/// Hive orqali: foydalanuvchilar, sessiya, statistika, oxirgi tanlov.
class ProfileRepository {
  ProfileRepository._(this._box);

  static const guestName = 'Mehmon';
  static const _boxName = 'qahramonlar_jangi';

  final Box<dynamic> _box;

  static Future<ProfileRepository> open() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>(_boxName);
    return ProfileRepository._(box);
  }

  // ---------------------------------------------------------- foydalanuvchilar
  Map<String, dynamic> get _users {
    final raw = _box.get('users');
    if (raw is! String) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  String _hash(String name, String pass) =>
      sha256.convert(utf8.encode('qj:${name.toLowerCase()}:$pass')).toString();

  bool userExists(String name) =>
      _users.keys.any((k) => k.toLowerCase() == name.toLowerCase());

  bool verify(String name, String pass) {
    final users = _users;
    final key = users.keys.firstWhere(
      (k) => k.toLowerCase() == name.toLowerCase(),
      orElse: () => '',
    );
    if (key.isEmpty) return false;
    return users[key] == _hash(key, pass);
  }

  /// Ro'yxatdan o'tgan nomni (registr bilan) qaytaradi.
  String canonicalName(String name) => _users.keys.firstWhere(
        (k) => k.toLowerCase() == name.toLowerCase(),
        orElse: () => name,
      );

  Future<void> addUser(String name, String pass) async {
    final users = _users;
    users[name] = _hash(name, pass);
    await _box.put('users', jsonEncode(users));
  }

  // ------------------------------------------------------------------ sessiya
  String? get sessionUser {
    final v = _box.get('session');
    return v is String && v.isNotEmpty ? v : null;
  }

  Future<void> setSession(String? name) =>
      name == null ? _box.delete('session') : _box.put('session', name);

  // --------------------------------------------------------------- statistika
  PlayerStats loadStats(String name) {
    final raw = _box.get('stats:$name');
    if (raw is! String) return const PlayerStats();
    try {
      return PlayerStats.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
    } catch (_) {
      return const PlayerStats();
    }
  }

  Future<void> saveStats(String name, PlayerStats s) =>
      _box.put('stats:$name', jsonEncode(s.toJson()));

  // ------------------------------------------------------------ oxirgi tanlov
  HeroType get lastHero {
    final i = _box.get('lastHero', defaultValue: 0) as int;
    return HeroType.values[i.clamp(0, HeroType.values.length - 1)];
  }

  Difficulty get lastDifficulty {
    final i = _box.get('lastDifficulty', defaultValue: 1) as int;
    return Difficulty.values[i.clamp(0, Difficulty.values.length - 1)];
  }

  Future<void> saveSelection(HeroType h, Difficulty d) async {
    await _box.put('lastHero', h.index);
    await _box.put('lastDifficulty', d.index);
  }
}
