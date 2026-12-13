# Wydanie gry: testy, eksport Windows, paczka ZIP i wydanie na GitHubie.
# Użycie (z katalogu repo):  powershell -File narzedzia\wydaj.ps1 -Wersja 0.3.0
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
if (-not $BezWydania) {
    if (-not (Test-Path $gh)) { throw "Brak GitHub CLI" }
    if ((git branch --show-current) -ne "main") { throw "Publikacja wymaga gałęzi main." }
    git diff --quiet HEAD -- . ':(exclude)project.godot' ':(exclude)export_presets.cfg'
    if ($LASTEXITCODE -ne 0) { throw "Najpierw zatwierdź źródła i dziennik zmian." }
}

# Notatki z dziennika zmian.
$dziennik = [IO.File]::ReadAllText("$repo\CHANGELOG.md", [Text.Encoding]::UTF8)
$wzor = "(?ms)^## \[$([regex]::Escape($Wersja))\][^\n]*\n(.*?)(?=^## \[|\z)"
$m = [regex]::Match($dziennik, $wzor)
if (-not $m.Success) { throw "W CHANGELOG.md brak sekcji ## [$Wersja]" }
$notatki = $m.Groups[1].Value.Trim()

# Numer wersji w projekcie i w ustawieniach eksportu.
$utf8 = New-Object Text.UTF8Encoding($false)
# Godot emituje UTF-8. Domyślna strona kodowa konsoli Windows PowerShell
# potrafi przekręcić „błędne” jeszcze przed sprawdzeniem podsumowania.
[Console]::OutputEncoding = $utf8
$OutputEncoding = $utf8
$p = [IO.File]::ReadAllText("$repo\project.godot", $utf8) -replace 'config/version="[^"]*"', "config/version=""$Wersja"""
[IO.File]::WriteAllText("$repo\project.godot", $p, $utf8)
$e = [IO.File]::ReadAllText("$repo\export_presets.cfg", $utf8) -replace '(file|product)_version="[^"]*"', "`$1_version=""$Wersja.0"""
[IO.File]::WriteAllText("$repo\export_presets.cfg", $e, $utf8)

Write-Host "== Import i testy"
& $godot --headless --path . --import 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Błąd importu." }
$wynik = & $godot --headless --path . -s res://testy/uruchom.gd 2>&1 | Out-String
$kod = $LASTEXITCODE
$linia = ($wynik -split "`n" | Where-Object { $_ -match "TESTY:" }) -join ""
Write-Host $linia
if ($kod -ne 0 -or $linia -notmatch "TESTY: [1-9][0-9]*, błędne: 0" -or $wynik -match "ERROR:") { Write-Host $wynik; throw "Testy nie przeszły" }

Write-Host "== Eksport Windows"
$cel = "$repo\eksport\windows"
if (Test-Path $cel) { Remove-Item -Recurse -Force $cel }
New-Item -ItemType Directory -Force $cel | Out-Null
& $godot --headless --path . --export-release "Windows" "$cel\Memento Mori.exe" 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0 -or -not (Test-Path "$cel\Memento Mori.exe")) { throw "Eksport nie powstał" }
Write-Host "== Zasoby w wyeksportowanym EXE"
Push-Location (Split-Path -Parent $repo)
try {
    $odbior = & $godot --headless --audio-driver Dummy --main-pack "$cel\Memento Mori.exe" --quit-after 1800 -s "$repo\testy\paczka.gd" 2>&1 | Out-String
    $kod = $LASTEXITCODE
    Write-Host $odbior.Trim()
    if ($kod -ne 0 -or $odbior -notmatch "PACZKA: .+błędne: 0" -or $odbior -match "ERROR:") { throw "Niepełna paczka gry." }
} finally {
    Pop-Location
}
Copy-Item "$repo\CHANGELOG.md" "$cel\Dziennik zmian.md"
@"
Memento Mori $Wersja
Uruchom: Memento Mori.exe (Windows 10/11, 64-bit).
Sterowanie: 1–5 czar, klik lub strzałki+Enter cel, Q/E obrona,
Z X C V B N przedmioty, Tab karta postaci, L dziennik, Esc cofnij / pauza.
Jak grać: wybierz gest i przećwicz rytuał ze Strażniczką.
F2: pracownia prób. Rozegraj próbę stosuje ustawienia na osobnej wyprawie.
Gra solo zapisuje początek pokoju, wybór daru i zakupy w kramie.
Zapis i ustawienia: %APPDATA%\Godot\app_userdata\Memento Mori.
Wspólna wyprawa: 2–4 komputery w jednej sieci LAN, UDP 24680.
Jedna osoba zakłada pokój, pozostałe wpisują jej adres IPv4. Użyjcie tej samej wersji.
Gospodarz decyduje w kramie i przy darach. Wspólna wyprawa nie nadpisuje zapisu solo.
Projekt: https://github.com/Synose99/memento-mori
"@ | Out-File -Encoding utf8 "$cel\Czytaj.txt"

$zip = "$repo\eksport\Memento-Mori-$Wersja-windows.zip"
if (Test-Path $zip) { Remove-Item $zip }
Compress-Archive -Path "$cel\*" -DestinationPath $zip -CompressionLevel Optimal
Write-Host ("== Paczka: {0} ({1:N0} MB)" -f $zip, ((Get-Item $zip).Length / 1MB))

if ($BezWydania) { return }
Write-Host "== Commit wersji"
git add project.godot export_presets.cfg
if ($LASTEXITCODE -ne 0) { throw "Nie dodano plików wersji." }
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
    git commit -q -m "Wersja $Wersja"
    if ($LASTEXITCODE -ne 0) { throw "Nie zatwierdzono numeru wersji." }
}
$rewizja = git rev-parse HEAD
if ($LASTEXITCODE -ne 0) { throw "Brak rewizji wydania." }
git push -q origin main
if ($LASTEXITCODE -ne 0) { throw "Nie wypchnięto wersji. Wydanie przerwane." }
Write-Host "== Wydanie na GitHubie"
$plikNotatek = "$repo\eksport\notatki-$Wersja.md"
[IO.File]::WriteAllText($plikNotatek, $notatki + "`n`nPobierz **Memento-Mori-$Wersja-windows.zip**, rozpakuj i uruchom ``Memento Mori.exe``.`n", $utf8)
& $gh release create "v$Wersja" $zip --title "Memento Mori $Wersja" --notes-file $plikNotatek --target $rewizja
if ($LASTEXITCODE -ne 0) { throw "gh release create zwrócił $LASTEXITCODE" }
Write-Host "Gotowe: https://github.com/Synose99/memento-mori/releases/tag/v$Wersja"
