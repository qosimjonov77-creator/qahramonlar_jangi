import 'dart:math';

import 'game_enums.dart';

/// Barcha qahramonlar uchun asosiy sinf.
/// HP va MP hech qachon 0 dan pastga yoki maksimaldan yuqoriga chiqmaydi (clamp).
abstract class HeroEntity {
  HeroEntity({
    required this.type,
    required this.name,
    required this.title,
    required this.trait,
    required int baseHp,
    required this.maxMp,
    required int baseAtk,
    double hpMul = 1,
    double atkMul = 1,
  })  : maxHp = (baseHp * hpMul).round(),
        atk = (baseAtk * atkMul).round(),
        hp = (baseHp * hpMul).round(),
        mp = maxMp;

  final HeroType type;
  final String name;
  final String title;
  final String trait;
  final int maxHp;
  final int maxMp;
  final int atk;

  int hp;
  int mp;
  bool shielded = false;
  bool lastCrit = false;

  bool get isDead => hp <= 0;
  double get hpFraction => maxHp == 0 ? 0 : hp / maxHp;
  double get mpFraction => maxMp == 0 ? 0 : mp / maxMp;

  /// Zarba kuchi. Qahramonlar bu metodni o'zgartirishi mumkin (polimorfizm).
  int rollAttack(Random rng, {required bool strong}) {
    lastCrit = false;
    return strong ? (atk * 1.8).round() : atk;
  }

  /// Kiruvchi zararni o'zgartirish (masalan, Ritsarning himoyasi).
  int reduceIncoming(int damage) => damage;

  /// Zarar oladi va HAQIQATDA olingan zararni qaytaradi.
  int takeDamage(int raw) {
    var d = reduceIncoming(raw);
    if (shielded) {
      d = (d * 0.5).round();
      shielded = false; // qalqon faqat 1 ta zarbani qaytaradi
    }
    d = d.clamp(0, hp).toInt();
    hp = (hp - d).clamp(0, maxHp).toInt();
    return d;
  }

  void spendMp(int v) => mp = (mp - v).clamp(0, maxMp).toInt();

  void restoreMp(int v) => mp = (mp + v).clamp(0, maxMp).toInt();

  /// HP ni tiklaydi, haqiqatda tiklangan miqdorni qaytaradi.
  int heal(int v) {
    final before = hp;
    hp = (hp + v).clamp(0, maxHp).toInt();
    return hp - before;
  }

  static HeroEntity create(HeroType type, {double hpMul = 1, double atkMul = 1}) {
    return switch (type) {
      HeroType.knight => Knight(hpMul: hpMul, atkMul: atkMul),
      HeroType.mage => Mage(hpMul: hpMul, atkMul: atkMul),
      HeroType.archer => Archer(hpMul: hpMul, atkMul: atkMul),
    };
  }
}

/// Ritsar: kuchli himoya (kiruvchi zarar -10%) va muvozanatli zarba.
class Knight extends HeroEntity {
  Knight({super.hpMul, super.atkMul})
      : super(
          type: HeroType.knight,
          name: 'RITSAR',
          title: 'Knight',
          trait: 'Kuchli himoya: kiruvchi zarar -10%',
          baseHp: 120,
          maxMp: 60,
          baseAtk: 18,
        );

  @override
  int reduceIncoming(int damage) => (damage * 0.9).round();
}

/// Sehrgar: eng yuqori ATK va ko'p mana.
class Mage extends HeroEntity {
  Mage({super.hpMul, super.atkMul})
      : super(
          type: HeroType.mage,
          name: 'SEHRGAR',
          title: 'Mage',
          trait: "Sehrli zarba: eng yuqori ATK, 100 MP",
          baseHp: 80,
          maxMp: 100,
          baseAtk: 26,
        );
}

/// Kamonchi: 20% ehtimol bilan kritik zarba (x1.5).
class Archer extends HeroEntity {
  Archer({super.hpMul, super.atkMul})
      : super(
          type: HeroType.archer,
          name: 'KAMONCHI',
          title: 'Archer',
          trait: 'Tezlik: 20% kritik zarba (x1.5)',
          baseHp: 95,
          maxMp: 70,
          baseAtk: 22,
        );

  @override
  int rollAttack(Random rng, {required bool strong}) {
    final d = super.rollAttack(rng, strong: strong);
    final crit = rng.nextDouble() < 0.20;
    lastCrit = crit;
    return crit ? (d * 1.5).round() : d;
  }
}
