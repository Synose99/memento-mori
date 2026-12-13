"""Kopiuje zasoby z pracowni innych czatów do repozytorium gry.

Źródła (tylko do odczytu):
  bitwa/scena-src  -> teatr/   (aktorzy F01, 80 klipów ruchu, 40 efektów czarów, shadery)
  bitwa/tla        -> zasoby/tla/      (10 pokoi Szlaku T/155)
  bitwa/obrazy     -> zasoby/ikony/    (atlasy ikon interfejsu VII)
  dzwiek/produkcja/godot/paczka -> zasoby/audio/ i skrypty/audio/ (bank F01 i kontroler)

Ścieżki res:// w skryptach teatru dostają przedrostek res://teatr/.
Uruchom z katalogu memento-mori:  python -B -X utf8 narzedzia/synchronizuj.py
"""
import hashlib, json, re, shutil, sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[1]
KORZEN = REPO.parent
ZRODLA = [
    ("bitwa/scena-src", "teatr", ["*.gd", "*.gdshader", "efekty/*.gd", "obsada/aktor.gd", "obsada/*.bin",
                                   "odruch/*.bin", "obrazy/*.png", "plotno/*.png", "dane/*.json"]),
    ("bitwa/tla", "zasoby/tla", ["*.webp"]),
    ("bitwa/obrazy", "zasoby/ikony", ["*.webp"]),
    ("dzwiek/produkcja/godot/paczka/zasoby/audio", "zasoby/audio", ["*.ogg", "*.wav"]),
    ("dzwiek/produkcja/godot/paczka/skrypty/audio", "skrypty/audio", ["bank.gd", "obrzed_audio.gd"]),
]
POMIN = {"scena.gd"}  # most JavaScript zastępuje rezyser.gd w grze

def przepisz(tekst: str) -> str:
    return re.sub(r'res://(?!teatr/)', 'res://teatr/', tekst)

def main() -> None:
    spis = {}
    for zrodlo, cel, wzorce in ZRODLA:
        z = KORZEN / zrodlo
        if not z.exists():
            sys.exit(f"Brak źródła {z}")
        for wzor in wzorce:
            for plik in sorted(z.glob(wzor)):
                if plik.name in POMIN:
                    continue
                wzgl = plik.relative_to(z)
                doc = REPO / cel / wzgl
                doc.parent.mkdir(parents=True, exist_ok=True)
                if cel == "teatr" and plik.suffix in (".gd", ".gdshader"):
                    doc.write_text(przepisz(plik.read_text(encoding="utf8")), encoding="utf8")
                else:
                    shutil.copy2(plik, doc)
                spis[str(Path(cel) / wzgl).replace("\\", "/")] = hashlib.sha256(plik.read_bytes()).hexdigest()[:16]
    (REPO / "teatr" / "ZRODLA.json").write_text(json.dumps(spis, indent=1, ensure_ascii=False), encoding="utf8")
    print(f"Skopiowano {len(spis)} plików.")

if __name__ == "__main__":
    main()
