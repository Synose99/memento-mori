"""Kopiuje zasoby z pracowni innych czatów do repozytorium gry.

Źródła (tylko do odczytu):
  bitwa/scena-src  -> teatr/   (szyk, reakcje, obrazy i tory)
  pracownia/czary-f01/obsada -> teatr/rytual (siatki i klipy IV)
  bitwa/tla        -> zasoby/tla/      (10 pokoi Szlaku T/155)
  bitwa/obrazy     -> zasoby/ikony/    (atlasy ikon interfejsu VII)
  interfejsy/wydanie-t155 -> zasoby/ikony (57 przedmiotów i 7 atlasów augmentów)
  dzwiek/DO-GRY/Godot -> zasoby/audio/ (bank F01; kontroler rozwijany w grze)

Ścieżki res:// w skryptach teatru dostają przedrostek res://teatr/.
Uruchom z katalogu memento-mori-gra: python -B -X utf8 narzedzia/synchronizuj.py
--spis odświeża jedynie manifest bieżących plików (bez pracowni).
"""
import hashlib, json, re, shutil, sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
KORZEN = REPO.parent
ZRODLA = [
    ("bitwa/scena-src", "teatr", ["*.gd", "*.gdshader", "efekty/*.gd", "obsada/*.bin",
                                   "odruch/*.bin", "obrazy/*.png", "plotno/*.png", "dane/*.json"]),
    ("pracownia/czary-f01/obsada", "teatr/rytual", ["f01_*.bin", "ruch_*.bin"]),
    ("bitwa/tla", "zasoby/tla", ["*.webp"]),
    ("bitwa/obrazy", "zasoby/ikony", ["*.webp"]),
    ("interfejsy/wydanie-t155/przedmioty", "zasoby/ikony/przedmioty", ["*.webp"]),
    ("interfejsy/wydanie-t155/augmenty", "zasoby/ikony", ["augmenty_*.webp"]),
    ("dzwiek/DO-GRY/Godot/zasoby/audio", "zasoby/audio", ["*.ogg"]),
]
POMIN = {"scena.gd"}  # most JavaScript zastępuje rezyser.gd w grze

def przepisz(tekst: str) -> str:
    return re.sub(r'res://(?!teatr/)', 'res://teatr/', tekst)

def manifest() -> None:
    """Skróty zawartości gry. Ujednolicona końcówka wiersza jak w Git."""
    spis = {}
    for katalog in ["teatr", "zasoby/tla", "zasoby/ikony", "zasoby/audio", "zasoby/f01",
                    "zasoby/f01_kontur", "zasoby/szlak", "skrypty/audio"]:
        for plik in sorted((REPO / katalog).rglob("*")):
            if not plik.is_file() or plik.suffix in (".uid", ".import") or plik.name == "ZRODLA.json":
                continue
            dane = plik.read_bytes()
            if plik.suffix in (".gd", ".gdshader", ".tres", ".json"):
                dane = dane.replace(b"\r\n", b"\n")
            spis[plik.relative_to(REPO).as_posix()] = hashlib.sha256(dane).hexdigest()[:16]
    (REPO / "teatr" / "ZRODLA.json").write_text(json.dumps(spis, indent=1, ensure_ascii=False)+"\n",
                                               encoding="utf8", newline="\n")
    print(f"Spis: {len(spis)} plików.")

def main() -> None:
    if sys.argv[1:] == ["--spis"]:
        manifest()
        return
    if len(sys.argv) > 1:
        sys.exit("Użycie: synchronizuj.py [--spis]")
    # Efekty F01 są już w przestrzeni res://teatr/. Zachowujemy je
    # przy odświeżaniu aktorów, dźwięku i pozostałych zasobów.
    f01 = set((REPO / "narzedzia/f01-pliki.txt").read_text(encoding="utf-8-sig").splitlines())
    # Dwie postacie z nowymi pieczęciami i ruch IV na bazie silnika gry.
    f01.update({"obsada/aktor.gd", "obraz.gd", "szyk.gd", "dane/czary.json",
                "obrazy/F01-002.png", "obrazy/F01-006.png"})
    for nazwa in sorted(f01):
        zasob = REPO / "teatr" / nazwa
        if not zasob.is_file():
            sys.exit(f"Brak składnika animacji F01: {zasob}")
    for zrodlo, _, _ in ZRODLA:
        if not (KORZEN / zrodlo).is_dir():
            sys.exit(f"Brak źródła {KORZEN / zrodlo}")
    for zrodlo, cel, wzorce in ZRODLA:
        z = KORZEN / zrodlo
        for wzor in wzorce:
            for plik in sorted(z.glob(wzor)):
                if plik.name in POMIN:
                    continue
                wzgl = plik.relative_to(z)
                if cel == "teatr" and wzgl.as_posix() in f01:
                    continue
                doc = REPO / cel / wzgl
                doc.parent.mkdir(parents=True, exist_ok=True)
                if cel == "teatr" and plik.suffix in (".gd", ".gdshader"):
                    doc.write_text(przepisz(plik.read_text(encoding="utf8")), encoding="utf8")
                else:
                    shutil.copy2(plik, doc)
    manifest()

if __name__ == "__main__":
    main()
