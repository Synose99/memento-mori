# Memento Mori · Szlak popiołu

Malarski roguelite w świecie mrocznej słowiańskiej baśni. Poprowadź Szeptuchę, Guślarza, Bartnika i Strażniczkę przez dziesięć pokojów. Wybierasz czar w swojej turze, ale o jego sile decydują gesty wykonane w rytmie animacji.

**[Pobierz grę na Windows 10/11 x64](https://github.com/Synose99/memento-mori/releases/latest)** · Rozpakuj ZIP i uruchom `Memento Mori.exe`. Godot i Blender nie są do tego potrzebne.

![Memento Mori — Szlak popiołu](docs/kadry/menu.jpg)

## Pierwsza wyprawa

W **Jak grać** wybierz jeden z pięciu rytuałów Strażniczki. Przejrzyj kolejne gesty i kliknij **Przećwicz ze Strażniczką**. Trening działa w spowolnieniu i nie zużywa zapisu. W ustawieniach możesz zmienić tempo całej gry rytmicznej, wybrać nieruchome znaki lub ograniczyć ruch kamery.

## Jak się gra

- Na polu bitwy stoi czterech bohaterów i cztery potwory. Każda strona ma dwa skrajne pola **dystansowe** i dwa pola **zwarcia** przy środku.
- Postać walcząca wręcz celuje tylko w pola zwarcia przeciwnika. Gdy front padnie, sięga tyłu. Postać dystansowa celuje w każdego.
- Kolejność w rundzie wyznacza Szybkość. Nad potworami widać ich zamiar: czar i cel.
- Wybierz czar i cel. Gdy łuki dotkną obręczy, naciśnij pierwszy klawisz. Drugi przytrzymaj do wypełnienia kręgu. Potem chwyć i puść spację na dwa kolejne znaki.
- Gdy potwór atakuje, wybierasz **Unik** albo **czar obronny** swojej postaci.
- Między walkami czekają sklep z przedmiotami (pasywne, aktywne, zużywalne) i wybór augmentów, które zmieniają czary.
- Po drodze czekają dwie szczególne walki: Pan brodu pod osmaloną kładką i Ćma zaćmienia pod czarnym słońcem. Ich zasady zobaczysz także na kartach postaci.

![Pole 4 na 4 i wachlarz czarów](docs/kadry/pole.jpg)

| Klawisz | Działanie |
|---|---|
| 1–5 | wybór czaru |
| klik / strzałki + Enter | wybór celu |
| Q, E | obrona: czar obronny, unik |
| Z, X, C, V, B, N | sześć miejsc na przedmioty |
| Tab lub Shift + klik | karta postaci ze statystykami i opisem darów |
| L | dziennik walki |
| Esc | zamknij, cofnij cel lub wstrzymaj grę solo |
| F2 | pracownia walki w grze solo |

![Zbliżenie rytuału](docs/kadry/czar.jpg)

### Gra solo i zapis

Gra zachowuje początek pokoju, wybór nagrody i zakupy w kramie. Po wyjściu w trakcie walki **Kontynuuj** przywróci jej początek. Zwycięstwo na końcu szlaku lub porażka kończy zapis. Pliki `szlak.json` i `ustawienia.cfg` znajdziesz w `%APPDATA%\Godot\app_userdata\Memento Mori`.

### Wspólna wyprawa · LAN

1. Na 2–4 komputerach w tej samej sieci uruchomcie tę samą wersję i wybierzcie **Wspólna wyprawa**.
2. Gospodarz wybiera **Załóż pokój** i podaje pozostałym swój lokalny adres IPv4. Pozostali wpisują adres i wybierają **Dołącz**. ENet używa UDP 24680.
3. Sprawdźcie przydział bohaterów. Gospodarz wybiera **Wyruszcie razem**. Każdy wykonuje gesty i obrony swoich postaci. Gospodarz wybiera wspólne zakupy i dary.

Rozgrywka sieciowa odbywa się w jednej sesji, bez pauzy i bez nadpisywania zapisu solo. Wyjście jednego gracza kończy wspólną wyprawę.

### Pracownia · F2

Wybierz portret, ustaw parametry, a następnie **Rozegraj próbę**. Aby sprawdzić konkretną obronę, wybierz potwora w polu **Pierwsza tura**, jego czar i cel. **Powtarzaj** i **Bez odnowień czarów** pozwalają ćwiczyć tę samą sekwencję. Autopilot wybiera akcje, a tryb QTE określa, kto naciska klawisze. **Zakończ próbę** wraca do wstrzymanej wyprawy.

## Dla twórców

- Silnik: Godot 4.8, typowany GDScript. Zasady walki są w `skrypty/rdzen` i nie zależą od widoku.
- Źródła są kompletne. Import: `godot --headless --path . --import`. Uruchomienie: `godot --path .`. Pełny `narzedzia/synchronizuj.py` jest dla lokalnej pracowni. `--spis` odświeża sam manifest bez zewnętrznych materiałów.
- Testy: `godot --headless --path . -s res://testy/uruchom.gd`. Osobne próby: `testy/f01_komplet.gd`, `testy/f01_integracja.gd`, `testy/f01_slady.gd`, `testy/proba_szlaku_t155.gd`.
- Odbiór scen i wejścia: `godot --path . --audio-driver Dummy -s res://testy/odbior.gd -- --kadry=C:/Temp/mori`. Autopilot: `godot --path . -- --start --autopilot --pokoj=5 --zrzuty=C:/Temp/auto --zakoncz-po=30`.
- Próba LAN na pętli lokalnej: `python narzedzia/proba_lan.py <ścieżka-do-Godot_console.exe> 4` (dostępne 2, 3 lub 4 procesy).
- Lokalne wydanie bez publikacji: `powershell -File narzedzia/wydaj.ps1 -Wersja 0.3.0 -BezWydania`. Preset Windows osadza zasoby w EXE.
- Projekt systemów (szyk, statystyki, przedmioty, augmenty, zdarzenia): [docs/PROJEKT.md](docs/PROJEKT.md).
- [Dziennik zmian](CHANGELOG.md) · [Do zrobienia](DO-ZROBIENIA.md)

Liternictwo złoconego tytułu wykonano na podstawie [Cinzel Decorative](https://github.com/google/fonts/tree/main/ofl/cinzeldecorative) (Natanael Gama, SIL OFL 1.1).
