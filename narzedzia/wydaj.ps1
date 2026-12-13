# Wydanie gry: testy, eksport Windows, paczka ZIP i wydanie na GitHubie.
# Użycie (z katalogu repo):  powershell -File narzedzia\wydaj.ps1 -Wersja 0.2.0
# Wersja musi mieć sekcję "## [X.Y.Z]" w CHANGELOG.md — z niej powstają notatki wydania.
param(
    [Parameter(Mandatory = $true)][string]$Wersja,
    [switch]$BezWydania
)
$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
Set-Location $repo
$godot = "$env:LOCALAPPDATA\RogueliteTools\godot-4.8\Godot_v4.8-stable_win64_console.exe"
$gh = "C:\Program Files\GitHub CLI\gh.exe"
if (-not (Test-Path $godot)) { throw "Brak Godota: $godot" }
if ($Wersja -notmatch '^\d+\.\d+\.\d+$') { throw "Wersja w postaci X.Y.Z" }

# Notatki z dziennika zmian.
$dziennik = [IO.File]::ReadAllText("$repo\CHANGELOG.md", [Text.Encoding]::UTF8)
$wzor = "(?ms)^## \[$([regex]::Escape($Wersja))\][^\n]*\n(.*?)(?=^## \[|\z)"
$m = [regex]::Match($dziennik, $wzor)
if (-not $m.Success) { throw "W CHANGELOG.md brak sekcji ## [$Wersja]" }
$notatki = $m.Groups[1].Value.Trim()

# Numer wersji w projekcie i w ustawieniach eksportu.
$utf8 = New-Object Text.UTF8Encoding($false)
$p = [IO.File]::ReadAllText("$repo\project.godot", $utf8) -replace 'config/version="[^"]*"', "config/version=""$Wersja"""
[IO.File]::WriteAllText("$repo\project.godot", $p, $utf8)
$e = [IO.File]::ReadAllText("$repo\export_presets.cfg", $utf8) -replace '(file|product)_version="[^"]*"', "`$1_version=""$Wersja.0"""
[IO.File]::WriteAllText("$repo\export_presets.cfg", $e, $utf8)

Write-Host "== Import i testy"
& $godot --headless --path . --import 2>&1 | Out-Null
$wynik = & $godot --headless --path . -s res://testy/uruchom.gd 2>&1 | Out-String
$linia = ($wynik -split "`n" | Where-Object { $_ -match "TESTY:" }) -join ""
Write-Host $linia
if ($linia -notmatch "błędne: 0") { Write-Host $wynik; throw "Testy nie przeszły" }

Write-Host "== Eksport Windows"
$cel = "$repo\eksport\windows"
if (Test-Path $cel) { Remove-Item -Recurse -Force $cel }
New-Item -ItemType Directory -Force $cel | Out-Null
& $godot --headless --path . --export-release "Windows" "$cel\Memento Mori.exe" 2>&1 | Out-Null
if (-not (Test-Path "$cel\Memento Mori.exe")) { throw "Eksport nie powstał" }
Copy-Item "$repo\CHANGELOG.md" "$cel\Dziennik zmian.md"
@"
Memento Mori $Wersja
Uruchom: Memento Mori.exe (Windows 10/11, 64-bit).
Sterowanie: 1-5 czar, klik lub strzałki+Enter cel, Q/E obrona,
Z-N przedmioty, Tab karta postaci, L dziennik, Esc cofnij.
Ustawienia zapisują się w %APPDATA%\Godot\app_userdata\Memento Mori.
Projekt: https://github.com/Synose99/memento-mori
"@ | Out-File -Encoding utf8 "$cel\Czytaj.txt"

$zip = "$repo\eksport\Memento-Mori-$Wersja-windows.zip"
if (Test-Path $zip) { Remove-Item $zip }
Compress-Archive -Path "$cel\*" -DestinationPath $zip -CompressionLevel Optimal
Write-Host ("== Paczka: {0} ({1:N0} MB)" -f $zip, ((Get-Item $zip).Length / 1MB))

if ($BezWydania) { return }
Write-Host "== Commit wersji"
git add project.godot export_presets.cfg
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) { git commit -q -m "Wersja $Wersja" }
git push -q origin main
Write-Host "== Wydanie na GitHubie"
$plikNotatek = "$repo\eksport\notatki-$Wersja.md"
[IO.File]::WriteAllText($plikNotatek, $notatki + "`n`nPobierz **Memento-Mori-$Wersja-windows.zip**, rozpakuj i uruchom ``Memento Mori.exe``.`n", $utf8)
& $gh release create "v$Wersja" $zip --title "Memento Mori $Wersja" --notes-file $plikNotatek --target main
if ($LASTEXITCODE -ne 0) { throw "gh release create zwrócił $LASTEXITCODE" }
Write-Host "Gotowe: https://github.com/Synose99/memento-mori/releases/tag/v$Wersja"
