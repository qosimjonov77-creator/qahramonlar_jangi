$root = $PSScriptRoot
function Read-File($p) { [IO.File]::ReadAllText((Join-Path $root $p)) }
function Save-File($p, $t) { [IO.File]::WriteAllText((Join-Path $root $p), $t) }

# 1) HeroSprite ni animatsiyali variantga almashtirish
$p = 'lib\widgets\hero_painter.dart'
$t = Read-File $p
$i = $t.IndexOf('class HeroSprite')
if ($i -lt 0) { Write-Host "XATO: HeroSprite topilmadi" -ForegroundColor Red; exit 1 }
Save-File $p ($t.Substring(0, $i) + (Read-File 'hero_sprite.part'))

# 2) Jang arenasiga hujum va zarba harakatlarini ulash
$p = 'lib\widgets\battle_screen.dart'
$t = Read-File $p
$old = 'child: HeroSprite(type: hero.type, height: height, mirrored: mirrored, enemy: enemy),'
$new = 'child: HeroSprite(type: hero.type, height: height, mirrored: mirrored, enemy: enemy, hit: hit, attack: enemy ? context.watch<BattleController>().enemyLunging : context.watch<BattleController>().playerLunging),'
if ($t.Contains($old)) { Save-File $p $t.Replace($old, $new) }
elseif (-not $t.Contains($new)) { Write-Host "XATO: battle_screen qatori topilmadi" -ForegroundColor Red; exit 1 }

# 3) Rasmlar papkasini pubspec ga qo'shish
$t = Read-File 'pubspec.yaml'
if (-not $t.Contains('assets/images/')) {
  Save-File 'pubspec.yaml' $t.Replace('uses-material-design: true', "uses-material-design: true`n  assets:`n    - assets/images/")
}
Write-Host "Tayyor! Endi: flutter run -d windows" -ForegroundColor Green
