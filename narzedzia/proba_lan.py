"""Próba kooperacji na pętli lokalnej. Nie wymaga drugiej maszyny ani serwera online."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import socket
import subprocess
import tempfile

parser = argparse.ArgumentParser()
parser.add_argument("godot", type=Path)
parser.add_argument("ile", type=int, choices=[2, 3, 4])
parser.add_argument("--kadry", type=Path, help="Host w trybie graficznym, zapis kadru poczekalni")
args = parser.parse_args()
projekt = Path(__file__).resolve().parents[1]
with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
    s.bind(("127.0.0.1", 0))
    port = s.getsockname()[1]


def uruchom(i, tmp):
    opcje = ["--headless"]
    tryb = ["--gospodarz"] if not i else []
    profil = Path(tmp) / str(i)
    profil.mkdir()
    if not i and args.kadry:
        tryb.append("--kadry=" + str(args.kadry.resolve()))
        opcje = ["--resolution", "1600x900"]
    return subprocess.Popen(
        [args.godot, *opcje, "--audio-driver", "Dummy", "--max-fps", str(119 - i*13),
         "--path", projekt, "-s", "res://testy/lan.gd", "--",
         f"--port={port}", f"--ile={args.ile}", *tryb],
        cwd=projekt, text=True, encoding="utf-8", errors="replace",
        stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env=dict(os.environ, APPDATA=str(profil)))


def zakoncz(p):
    tekst, _ = p.communicate(timeout=80)
    print(tekst.strip(), flush=True)
    wyniki = [w for w in tekst.splitlines() if w.startswith("ZGODNOSC ")]
    if p.returncode or len(wyniki) != 1 or "ERROR:" in tekst:
        raise RuntimeError("Nieudany proces próby LAN")
    return wyniki[0]


with tempfile.TemporaryDirectory(prefix="mori-lan-") as tmp:
    procesy = [uruchom(0, tmp)]
    try:
        for wiersz in procesy[0].stdout:
            print(wiersz.rstrip(), flush=True)
            if "LAN GOTOWY" in wiersz:
                break
            if "ERROR:" in wiersz:
                raise RuntimeError(wiersz)
        else:
            raise RuntimeError("Nie uruchomiono hosta")
        for i in range(1, args.ile):
            procesy.append(uruchom(i, tmp))
        with ThreadPoolExecutor(args.ile) as pula:
            wyniki = list(pula.map(zakoncz, procesy))
        if len(set(wyniki)) != 1:
            raise RuntimeError("Niezgodne wyniki")
        print(f"LAN: zgodne wyniki {args.ile}/{args.ile}")
    finally:
        for proces in procesy:
            if proces.poll() is None:
                proces.kill()
                proces.wait()
