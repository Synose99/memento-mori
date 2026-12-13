# Ekran walki w Godocie: kontynuacja dla Codexa

Kacper ocenił obecny HUD walki jako „obrzydliwy”. Jego zarzut: nie korzysta z dorobku czatu Interfejs. Chce wersji bardzo dopracowanej i własnego stylu gry. Czas wykonania ma drugorzędne znaczenie. Masz swobodę artystyczną. Poniżej są ustalenia, a nie sztywna specyfikacja.

## Stan na main (af46290)

- `skrypty/widok/styl.gd` jest nowy. Zawiera:
  - paletę oprawy 01 „Straż nad potokiem”;
  - Georgia/Palatino dla napisów i Segoe UI dla liczb;
  - ikony liniowe SVG z `bitwa/oprawa.js`, gałązkę paproci i skrzydło przy „RUNDA”;
  - `rysuj_obraz` (obraz w malowanej ramie `ramy.N`/`kregi.N`, kształt kwadrat/koło/romb);
  - `rysuj_pasek` (pasek z atlasu `pigment`, segmenty, wcięte końce);
  - `naglowek`, `tytul`, `rysuj_znak`, `naroznik`, `rysuj_przycisk_okragly`;
  - `panel()` w stylu `#tip`.

  Gra działa na nim, ale tych helperów nikt jeszcze nie wywołuje. Można je zmieniać albo wyrzucić.
- `skrypty/widok/hud.gd` i tabliczki w `pole.gd` mają wciąż stary, płaski wygląd. Te pliki trzeba przebudować.
- Kontrakt, którego używa `bitwa_widok.gd` (zachować albo zmienić w obu miejscach):
  - pola `dol`, `gora`, `karta`, `dziennik`, `_wybrany_czar`;
  - sygnały `karta_pod_kursorem`, `czar_wybrany`, `obrona_wybrana`, `przedmiot_wybrany`, `karta_zamknieta`;
  - metody `ustaw`, `pokaz_bohatera`, `odswiez`, `baner_pokaz`, `podpowiedz_ustaw`, `pokaz_obrone`, `ukryj_obrone`, `przelacz_karte`, `pokaz_karte`.
- Wywołania `dzwieki.*` należą do czatu Dźwięk. Nie wolno ich gubić.

## Źródła wyglądu

Te pliki tylko czytamy, nie edytujemy:

- `interfejsy/runda-07/`: projekt pokoju walki 2v2, 20 układów, domyślny 01. Podgląd: `python -m http.server` w `Roguelite Coop` i adres `/interfejsy/runda-07/index.html`.
- `bitwa/` + `index.html`: opublikowany pokój walki. Przydatne pliki:
  - `oprawa.js`: ramy portretów, czarów i przedmiotów;
  - `arena.css`: paski, karty, tooltip;
  - `okna.css` i `okna.js`: okna dialogowe i panel debug.
- Atlasy są już w grze, w `zasoby/ikony/*.webp`: `ramy`, `kregi`, `atrybuty`, `pigment`, ikony bohaterów, `wrogowie`, `przedmioty`, `dary`.

## Co chce Kacper

1. **Pokój walki na dorobku Interfejsu.** Szyk jest 4v4, więc układ rundy VII trzeba przemyśleć, a nie skopiować. Moja propozycja do oceny:
   - górna belka: pokój, RUNDA ze skrzydłami, złoto;
   - kolejka tur w rombach;
   - tabliczka aktywnego bohatera z paskami z pigmentu;
   - wachlarz 5 kart czarów;
   - przedmioty 3×2 i statystyki 3×3 po bokach dolnego pasa;
   - augmenty jako medaliony;
   - tabliczki postaci pod stopami, zamiary potworów nad głowami;
   - okno obrony z dwiema dużymi opcjami Q/E;
   - dziennik, karta postaci i tooltipy w stylu okien Codexa.
2. **Zbliżenie podczas czaru** (`zblizenie.gd`) w tej samej oprawie. Widoczni tylko uczestnicy, a UI ma być oszczędne.
3. **Tryb debug, żeby dało się sprawdzić wszystko.** Wzór to `debug()` w `bitwa/okna.js`. Obecnie F2 włącza tylko autopilota. Kacper chce między innymi:
   - edycję HP, osłony, skupienia i statystyk każdej z 8 jednostek;
   - stany, przedmioty i augmenty do nadania;
   - wybór tury i wymuszony czar wroga;
   - tryb QTE (ręczny/auto z oceną) i tempo;
   - nieśmiertelność, darmowe czary, brak odnowień;
   - wygraną i przegraną od ręki;
   - skok do pokoju, sklepu i ekranu augmentów.

## Sprawdzanie

- Godot 4.8: `C:\Users\Kacper\AppData\Local\RogueliteTools\godot-4.8\Godot_v4.8-stable_win64_console.exe`.
- Testy: `--headless --path . -s res://testy/uruchom.gd`. Obecny wynik: 36/36.
- Zrzuty: `--path . --resolution 1600x900 -- --start --autopilot --zrzuty=<katalog>` (opcjonalnie `--pokoj=N`). Najlepiej oceniać ruchome kadry na zrzutach, a nie samą teorię.
- Bez computer use.

## Wydanie

Gdy będzie gotowe:

1. Dopisz wpis do `CHANGELOG.md` w sekcji [Niewydane].
2. Wydaj wersję poleceniem `powershell -NoProfile -ExecutionPolicy Bypass -File narzedzia\wydaj.ps1 -Wersja 0.3.0`. Skrypt sam wykona commit, push i GitHub release. `gh` jest zalogowane jako Synose99.

W commitach zachowaj zwyczaj stopki autora.
