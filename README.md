# Memento Mori · Szlak popiołu

Kooperacyjny roguelite w malarskim świecie mrocznej słowiańskiej baśni. Każdy czar to rytuał: gest, przytrzymanie, chwyt i puszczenie w rytmie animacji. Obrona to trzy kontakty w chwili trafienia.

**[Pobierz najnowszą wersję](../../releases/latest)** (Windows, rozpakuj i uruchom `Memento-Mori.exe`).

## Jak się gra

- Na polu bitwy stoi czterech bohaterów i cztery potwory. Każda strona ma dwa skrajne pola **dystansowe** i dwa pola **zwarcia** przy środku.
- Postać walcząca wręcz celuje tylko w pola zwarcia przeciwnika. Gdy front padnie, sięga tyłu. Postać dystansowa celuje w każdego.
- Kolejność w rundzie wyznacza Szybkość. Nad potworami widać ich zamiar: czar i cel.
- Gdy rzucasz czar, kamera zbliża się do rzucającego i celu, a reszta pola znika.
- Gdy potwór atakuje, wybierasz **Unik** albo **czar obronny** swojej postaci.
- Między walkami czekają sklep z przedmiotami (pasywne, aktywne, zużywalne) i wybór augmentów, które zmieniają czary.
- Szlak ma 10 pokoi. Wygrywasz, gdy oczyścisz ostatni.

| Klawisz | Działanie |
|---|---|
| 1–5 | wybór czaru |
| klik / strzałki + Enter | wybór celu |
| Q, E | obrona: czar obronny, unik |
| Z, X, C | przedmioty aktywne |
| Tab | karta postaci ze wszystkimi statystykami |
| L | dziennik walki |
| Esc | menu |

## Dla twórców

- Silnik: Godot 4.8, typowany GDScript. Zasady walki są w `skrypty/rdzen` i nie zależą od widoku.
- Zasoby aktorów, czarów i teł pochodzą z pracowni innych czatów. Odświeża je `python -B -X utf8 narzedzia/synchronizuj.py`.
- Testy: `godot --headless --path . -s res://testy/uruchom.gd`.
- Wydanie: `powershell -File narzedzia/wydaj.ps1 -Wersja 0.2.0`.
- Projekt systemów (szyk, statystyki, przedmioty, augmenty, zdarzenia): [docs/PROJEKT.md](docs/PROJEKT.md).
- [Dziennik zmian](CHANGELOG.md) · [Do zrobienia](DO-ZROBIENIA.md)
