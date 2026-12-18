# Qahramonlar Jangi — Turn-Based RPG (Flutter Desktop)

## Ishga tushirish
Loyiha papkasida (ichida `pubspec.yaml` bor joyda):
- Windows: `.\setup.bat`
- macOS / Linux: `./setup.sh`

Keyingi safar: `flutter run -d windows`

## Ekranlar
Splash → Kirish / Ro'yxatdan o'tish (yoki Mehmon) → Bosh menyu → Qahramon tanlash → Jang arenasi → G'alaba / Mag'lubiyat oynasi.

## Boshqaruv
| Ekran | Tugmalar |
|---|---|
| Bosh menyu | Enter — qahramon tanlashga o'tish |
| Qahramon tanlash | ← / → — qahramon, Enter — jangni boshlash, Esc — orqaga |
| Jang | 1 Zarba · 2 Kuchli zarba · 3 Qalqon · 4 Davolanish · Esc — pauza |
| Natija oynasi | Enter — yana o'ynash, Esc — bosh menyu |

## Jang qoidalari
- Zarba (0 MP): ATK zarar, +5 MP
- Kuchli zarba (−20 MP): ATK × 1.8
- Qalqon (−15 MP): keyingi zarbani 50% ga kamaytiradi
- Davolanish (−25 MP): +30 HP (maksimaldan oshmaydi)
- Bot: HP < 30% va MP yetsa davolanadi, aks holda tasodifiy oddiy yoki kuchli zarba
- Ritsar: kiruvchi zarar −10% · Kamonchi: 20% kritik (×1.5) · Sehrgar: eng kuchli ATK va 100 MP

## Struktura
```
lib/
  main.dart
  theme/app_theme.dart
  models/    game_enums.dart, hero_entity.dart (HeroEntity, Knight, Mage, Archer),
             player_stats.dart, battle_result.dart
  logic/     battle_controller.dart (jang mantiqi), app_controller.dart (ekranlar, kirish, statistika)
  storage/   profile_repository.dart (Hive)
  widgets/   splash, login, hub, hero_select, battle screenlari, hero_painter, common
```
Saqlanadi (Hive): foydalanuvchilar, jami g'alabalar, eng tez g'alaba (eng kam navbat), XP, tilla, oxirgi tanlov.
