# Dziennik zmian

Format: najnowsza wersja na górze. Każde wydanie ma paczkę w zakładce Releases.

## [Niewydane]

## [0.2.0] — 2026-12-13

Augmenty i pełny katalog przedmiotów.

### Dodano
- Pełny katalog 57 przedmiotów w stylu LoL: 17 składników, 19 przedmiotów złożonych z bierną zdolnością, 7 aktywnych, 7 zużywalnych i 7 mitycznych. Spis w `docs/PRZEDMIOTY.md`.
- Przedmioty aktywne i zużywalne mają cel: siebie, sojusznika albo wroga (np. Lipowa tarcza osłania sojusznika, Garść popiołu oślepia wroga, Żywa woda wskrzesza poległego).
- Bierne zdolności m.in.: Kora (pancerz rośnie od ciosów), Nów (krytyk przeciw osłabionym), Grom (Rozbicie co trzeci kontakt), Przędza (czysty rzut skraca odnowienia), Nuta (błąd połowi Serię), Święty dąb (raz na walkę ocala od śmierci).
- Złoto z przedmiotów: Sakwa skarbnika i Pióro Raroga dają dodatkowe złoto po wygranej.
- Zdarzenie `przedmiot` po użyciu przedmiotu (Torba zielarki leczy i oddaje skupienie).
- Test `testy/test_przedmioty.gd`: każdy przedmiot ma mierzalny wpływ, ścieżki składania i ceny się zgadzają, aktywne liczą odnowienie, a zużywalne ładunki.
- Generator `narzedzia/przedmioty.py`: opis w sklepie powstaje ze statystyk, więc zawsze zgadza się z danymi.
- 40 augmentów w stylu areny LoL (14 srebrnych, 18 złotych, 8 pryzmatycznych): po 6 dla każdego bohatera, które przerabiają jego czary (drugi cel, rany, rozlanie stanu na sąsiadów w szyku, zamiana stanu, leczenie i osłona sąsiadów, ładunki z Perfect), oraz 16 ogólnych wokół szyku, rytmu QTE i stanów.
- Wariant wyglądu czaru z augmentu: pigment, skala, echo, podpis i lista augmentów w zbliżeniu.
- Rany (Żar, Jad, Oparzenie pokrzywą, Zaduszny ogień): obrażenia na początku tury celu, z pominięciem pancerza.
- Stan Znamię: cel otrzymuje o 15% więcej obrażeń do końca swojej następnej akcji.
- Zdarzenia `kontakt_cel` (strona celu może zmniejszyć albo przejąć cios) i `stan_nalozony`; w `czar_przed` można zamienić stan czaru i wydłużyć go.
- Test `test_augmenty.gd`: każdy augment musi poprawić wynik swojego scenariusza.
- Zlecenia dla Codexa: warianty animacji czarów i ikony augmentów (`docs/zlecenia/`).
- Przedmioty z celem w walce: wybór sojusznika lub wroga na polu, wskrzeszanie poległych (polegli zostają w półcieniu), zakończenie walki przedmiotem.

### Zmieniono
- Dawne 9 przykładowych przedmiotów zastąpił katalog. Pierścień z bursztynu kosztuje 85 złota (był 120).
- Oferta augmentów jak w arenie: trzy karty jednej rzadkości, zależnej od pokoju. Augmenty bohatera spoza drużyny się nie pojawiają.
- Szerszy szyk na polu bitwy i większe postacie; zamiary potworów nie zachodzą na siebie.

## [0.1.0] — 2026-12-13

Pierwsza wersja gry jako osobny projekt Godota.

### Dodano
- Walka 4 na 4 w szyku: pola dystansowe (skrajne) i zwarcia (przy środku), zasady celowania wg roli.
- Kolejka tur wg Szybkości i Zrywu, zamiary potworów widoczne przed ich turą.
- 38 statystyk w 6 kategoriach. Test sprawdza, że każda zmienia wynik walki.
- Czar obronny każdego bohatera zamiast bloku: Liść babki, Płomień przestrogi, Rój wartowników, Popielna tarcza.
- Rytm QTE przeniesiony 1:1 z areny przeglądarkowej. Okna zależą od Wyczucia, Tolerancji i Refleksu.
- Wyprawa przez 10 pokoi Szlaku popiołu, złoto, sklep, przedmioty pasywne, aktywne i zużywalne.
- System zdarzeń dla przedmiotów i augmentów (docs/PROJEKT.md).
- Widok pola bitwy z oddali i zbliżenie na rzucającego oraz cel podczas czaru.
- Aktorzy F01 II i 40 malarskich czarów T/155 z pracowni.
- Oprawa dźwiękowa F01 z czatu „Dźwięk”: muzyka pokoi, otoczenie, głosy postaci, dźwięki gestów QTE, mikser w ustawieniach.
- Ekrany: menu, „Jak grać”, ustawienia, nagroda z wyborem augmentu, kram handlarza (kupno, sprzedaż, składniki), koniec wyprawy.
- Karta postaci (Tab) z wszystkimi statystykami i opisem działania każdej.
- Sterowanie: 1–5 czar, klik albo ←/→ i Enter cel, Q czar obronny, E unik, Z–N przedmioty, L dziennik, Esc cofnij, F2 autopilot.
- Paczka Windows budowana skryptem `narzedzia/wydaj.ps1` i publikowana w Releases.
