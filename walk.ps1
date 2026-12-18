function P($f) { Join-Path $PSScriptRoot $f }
$screen = P 'lib\widgets\battle_screen.dart'
$logic = P 'lib\logic\battle_controller.dart'
$t = [IO.File]::ReadAllText($screen)
$i = $t.IndexOf('class _PauseOverlay')
if ($i -lt 0) { Write-Host "XATO: battle_screen mos kelmadi" -ForegroundColor Red; exit 1 }
if (-not (Test-Path "$screen.bak")) { Copy-Item $screen "$screen.bak" }
[IO.File]::WriteAllText($screen, [IO.File]::ReadAllText((P 'battle_head.part')) + $t.Substring($i))
$c = [IO.File]::ReadAllText($logic)
[IO.File]::WriteAllText($logic, $c.Replace('_wait(230)', '_wait(900)').Replace('_wait(260)', '_wait(700)'))
Write-Host "Jang ekrani yangilandi!" -ForegroundColor Green
