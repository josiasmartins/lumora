<#
.SYNOPSIS
  Roda toda a bateria de ponta a ponta do Lumora num emulador Android.

.DESCRIPTION
  1. Testes do app (integration_test): UI + ponte nativa + serviço reais.
  2. Verificações do sistema que só dá para fazer de fora do app (adb):
     o filtro cobre a tela inteira ao girar e o botão "Pausar 2 min" da notificação.
  3. Sem a permissão "Exibir sobre outros apps" (negada via adb).

  Só mexe em permissões e rotação de EMULADORES. Num celular de verdade o script
  se recusa a rodar: a permissão é sua, quem concede é você.

.PARAMETER Device
  Número de série do emulador (padrão: o primeiro "emulator-*" conectado).

.PARAMETER SkipApp
  Pula as baterias do app (integration_test) e roda só as verificações de sistema.

.PARAMETER SkipResume
  Pula a espera de 2 min que confirma que o filtro volta depois da pausa.
#>
param(
  [string]$Device,
  [switch]$SkipResume,
  [switch]$SkipApp
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$pkg = 'com.lumora.lumora'
$adb = if ($env:ANDROID_HOME) { Join-Path $env:ANDROID_HOME 'platform-tools\adb.exe' } else { 'adb' }
$failures = New-Object System.Collections.Generic.List[string]

function Adb { & $adb -s $Device @args }

function Step($name, [scriptblock]$body) {
  Write-Host "`n=== $name" -ForegroundColor Cyan
  try { & $body; Write-Host "OK  $name" -ForegroundColor Green }
  catch { Write-Host "FALHOU  $name -> $($_.Exception.Message)" -ForegroundColor Red; $failures.Add($name) }
}

function Assert($cond, $msg) { if (-not $cond) { throw $msg } }

# ---- aparelho ---------------------------------------------------------------
if (-not $Device) {
  $Device = (& $adb devices | Select-String '^(emulator-\d+)\s+device' | Select-Object -First 1).Matches.Groups[1].Value
}
if (-not $Device) { throw 'Nenhum emulador conectado. Abra um AVD e tente de novo.' }
if ($Device -notlike 'emulator-*') {
  throw "Recusado: $Device não é um emulador. O script concede/nega permissões e gira a tela, e isso só se faz em aparelho de teste."
}
Write-Host "Aparelho de teste: $Device"

# ---- utilidades de tela -----------------------------------------------------
function Dump-Ui {
  Adb shell uiautomator dump /sdcard/lumora_ui.xml | Out-Null
  (Adb shell cat /sdcard/lumora_ui.xml) -join ''
}

function Find-Node($xml, $attr, $value, [switch]$Exact) {
  $v = [regex]::Escape($value)
  $pattern = if ($Exact) { $attr + '="' + $v + '"' } else { $attr + '="[^"]*' + $v + '[^"]*"' }
  $m = [regex]::Match($xml, $pattern + '[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"')
  if (-not $m.Success) { return $null }
  [pscustomobject]@{
    X = [int](([int]$m.Groups[1].Value + [int]$m.Groups[3].Value) / 2)
    Y = [int](([int]$m.Groups[2].Value + [int]$m.Groups[4].Value) / 2)
  }
}

# O APK de debug demora a abrir no emulador: espera o elemento aparecer.
function Tap-Description($desc, $seconds = 60) {
  $end = (Get-Date).AddSeconds($seconds)
  do {
    $n = Find-Node (Dump-Ui) 'content-desc' $desc
    if ($n) { Adb shell input tap $n.X $n.Y | Out-Null; return }
    Start-Sleep 2
  } while ((Get-Date) -lt $end)
  throw "não achei na tela: $desc"
}

# Janela do filtro: [largura, altura] ou $null se ela não existe.
function Overlay-Size {
  $d = (Adb shell dumpsys window windows) -join "`n"
  foreach ($block in ($d -split 'Window #')) {
    if ($block -match "u0 $([regex]::Escape($pkg))\}:" -and $block -match 'APPLICATION_OVERLAY') {
      $m = [regex]::Match($block, 'mAttrs=\{\((-?\d+),(-?\d+)\)\((\d+)x(\d+)\)')
      return @([int]$m.Groups[3].Value, [int]$m.Groups[4].Value)
    }
  }
  return $null
}

function Wait-Overlay($present, $seconds = 15) {
  $end = (Get-Date).AddSeconds($seconds)
  while ((Get-Date) -lt $end) {
    if ([bool](Overlay-Size) -eq $present) { return }
    Start-Sleep -Milliseconds 500
  }
  $what = if ($present) { 'apareceu' } else { 'sumiu' }
  throw "o filtro não $what a tempo"
}

function Display-Size {
  $m = [regex]::Match((Adb shell wm size) -join '', 'Physical size: (\d+)x(\d+)')
  @([int]$m.Groups[1].Value, [int]$m.Groups[2].Value)
}

function Grant($allow) {
  Adb shell appops set $pkg SYSTEM_ALERT_WINDOW $(if ($allow) { 'allow' } else { 'deny' }) | Out-Null
  Adb shell pm grant $pkg android.permission.POST_NOTIFICATIONS 2>$null | Out-Null
}

# O `flutter test` desinstala o app ao terminar, e isso apaga as permissões.
# Por isso cada rodada reinstala o APK e concede (ou nega) a permissão antes de começar.
function Run-FlutterTests($target, [bool]$allowOverlay = $true) {
  Push-Location $root
  try {
    Install-App
    Grant $allowOverlay
    & flutter test $target -d $Device
    if ($LASTEXITCODE -ne 0) { throw "flutter test $target terminou com código $LASTEXITCODE" }
  } finally { Pop-Location }
}

function Install-App {
  $out = & $adb -s $Device install -r (Join-Path $root 'build\app\outputs\flutter-apk\app-release.apk')
  Assert (($out -join ' ') -match 'Success') "adb install falhou: $out"
}

# ---- instalação -------------------------------------------------------------
# As permissões só podem ser concedidas a um app já instalado.
Step 'Compila e instala o APK de release (o mesmo que vai para a release)' {
  Push-Location $root
  try {
    & flutter build apk --release
    if ($LASTEXITCODE -ne 0) { throw 'flutter build apk --release falhou' }
    $out = & $adb -s $Device install -r (Join-Path $root 'build\app\outputs\flutter-apk\app-release.apk')
    Assert (($out -join ' ') -match 'Success') "adb install falhou: $out"
  } finally { Pop-Location }
}

# ---- 1. testes do app -------------------------------------------------------
Step 'App: todas as áreas (integration_test/all_tests.dart)' {
  if ($SkipApp) { Write-Host '   (pulado: -SkipApp)'; return }
  Run-FlutterTests 'integration_test/all_tests.dart'
}

# ---- 2. sistema -------------------------------------------------------------
Step 'Sistema: o filtro cobre a tela inteira, em pé e deitado' {
  Adb shell cmd statusbar collapse | Out-Null   # uma barra aberta cobriria o app
  Install-App
  Grant $true
  Adb shell settings put system accelerometer_rotation 0 | Out-Null
  Adb shell settings put system user_rotation 0 | Out-Null
  Adb shell am force-stop $pkg | Out-Null
  Adb shell pm clear $pkg | Out-Null
  Grant $true
  Adb shell am start -n "$pkg/.MainActivity" | Out-Null
  Start-Sleep 6
  Tap-Description 'Filtro de luz azul'
  Wait-Overlay $true

  $w, $h = Display-Size
  # A janela passa 100 px de cada lado e 200 px em cima e embaixo, para cobrir as barras.
  foreach ($case in @(@{ rot = 0; name = 'retrato'; size = @(($w + 200), ($h + 400)) },
                      @{ rot = 1; name = 'paisagem'; size = @(($h + 200), ($w + 400)) },
                      @{ rot = 3; name = 'paisagem invertida'; size = @(($h + 200), ($w + 400)) },
                      @{ rot = 0; name = 'retrato de novo'; size = @(($w + 200), ($h + 400)) })) {
    Adb shell settings put system user_rotation $case.rot | Out-Null
    Start-Sleep 4
    $got = Overlay-Size
    Assert $got "sem filtro em $($case.name)"
    Assert (($got[0] -eq $case.size[0]) -and ($got[1] -eq $case.size[1])) `
      "em $($case.name) a janela do filtro tem $($got -join 'x'), esperado $($case.size -join 'x')"
  }
}

Step 'Sistema: "Pausar 2 min" na notificação esconde o filtro e ele volta sozinho' {
  Adb shell am start -n "$pkg/.MainActivity" | Out-Null
  Start-Sleep 2
  Assert (Overlay-Size) 'o filtro deveria estar ligado vindo do passo anterior'

  Adb shell cmd statusbar expand-notifications | Out-Null
  Start-Sleep 2
  $xml = Dump-Ui
  $title = Find-Node $xml 'text' 'Lumora' -Exact
  Assert $title 'a notificação do Lumora não apareceu (permissão de notificações negada?)'
  # Expande a notificação do Lumora: o botão "Expand" mais perto do título dela.
  $expands = [regex]::Matches($xml, 'content-desc="Expand"[^>]*?bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"') |
    ForEach-Object { [pscustomobject]@{ X = [int](([int]$_.Groups[1].Value + [int]$_.Groups[3].Value) / 2); Y = [int](([int]$_.Groups[2].Value + [int]$_.Groups[4].Value) / 2) } }
  if ($expands) {
    $near = $expands | Sort-Object { [math]::Abs($_.Y - $title.Y) } | Select-Object -First 1
    Adb shell input tap $near.X $near.Y | Out-Null
    Start-Sleep 2
  }
  $pause = Find-Node (Dump-Ui) 'text' 'Pausar 2 min'
  if (-not $pause) { $pause = Find-Node (Dump-Ui) 'content-desc' 'Pausar 2 min' }
  Assert $pause 'o botão "Pausar 2 min" não apareceu na notificação'
  Adb shell input tap $pause.X $pause.Y | Out-Null
  Wait-Overlay $false 10
  Write-Host '   filtro escondido pela pausa'

  if (-not $SkipResume) {
    Write-Host '   esperando a pausa de 2 min terminar...'
    Wait-Overlay $true 150
    Write-Host '   filtro voltou sozinho'
  }
  Adb shell cmd statusbar collapse | Out-Null
}

# ---- 3. sem permissão -------------------------------------------------------
Step 'App: sem a permissão "Exibir sobre outros apps"' {
  if ($SkipApp) { Write-Host '   (pulado: -SkipApp)'; return }
  Adb shell am force-stop $pkg | Out-Null
  Run-FlutterTests 'integration_test/permission_denied_test.dart' -allowOverlay $false
}

# ---- limpeza ----------------------------------------------------------------
Adb shell settings put system user_rotation 0 | Out-Null
Adb shell settings put system accelerometer_rotation 1 | Out-Null
Adb shell am force-stop $pkg | Out-Null

Write-Host ''
if ($failures.Count -gt 0) {
  Write-Host "$($failures.Count) etapa(s) falharam:" -ForegroundColor Red
  $failures | ForEach-Object { Write-Host " - $_" -ForegroundColor Red }
  exit 1
}
Write-Host 'Tudo passou.' -ForegroundColor Green
