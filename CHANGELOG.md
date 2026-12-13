# Dziennik zmian

Format: najnowsza wersja na górze. Każde wydanie ma paczkę w zakładce Releases.

## [Niewydane]

### Dodano
- 40 augmentów w stylu areny LoL (14 srebrnych, 18 złotych, 8 pryzmatycznych): po 6 dla każdego bohatera, które przerabiają jego czary (drugi cel, rany, rozlanie stanu na sąsiadów w szyku, zamiana stanu, leczenie i osłona sąsiadów, ładunki z Perfect), oraz 16 ogólnych wokół szyku, rytmu QTE i stanów.
- Wariant wyglądu czaru z augmentu: pigment, skala, echo, podpis i lista augmentów w zbliżeniu.
- Rany (Żar, Jad, Oparzenie pokrzywą, Zaduszny ogień): obrażenia na początku tury celu, z pominięciem pancerza.
- Stan Znamię: cel otrzymuje o 15% więcej obrażeń do końca swojej następnej akcji.
- Zdarzenia `kontakt_cel` (strona celu może zmniejszyć albo przejąć cios) i `stan_nalozony`; w `czar_przed` można zamienić stan czaru i wydłużyć go.
- Test `test_augmenty.gd`: każdy augment musi poprawić wynik swojego scenariusza.
- Zlecenia dla Codexa: warianty animacji czarów i ikony augmentów (`docs/zlecenia/`).

### Zmieniono
- Oferta augmentów jak w arenie: trzy karty jednej rzadkości, zależnej od pokoju. Augmenty bohatera spoza drużyny się nie pojawiają.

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
- Aktorzy F01 II, 40 malarskich czarów T/155 i ścieżki dźwiękowe z pracowni.
