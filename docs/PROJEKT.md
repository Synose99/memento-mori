# Projekt systemów

Ten dokument opisuje zasady gry i miejsca, w których dodaje się treść. Zasady walki są w `skrypty/rdzen` i nie zależą od widoku, więc każdą zmianę da się sprawdzić testem bez uruchamiania gry.

## Szyk i celowanie

Każda strona ma cztery pola, numerowane od krawędzi ekranu do środka.

| Pole | Typ | Kto stoi |
|---|---|---|
| 0, 1 | dystans (skrajne) | Szeptucha, Guślarz · Południca, Zmora |
| 2, 3 | zwarcie (przy środku) | Bartnik, Strażniczka · Leszy, Wodnik |

- Rola postaci (`rola` w `dane/postacie.json`) wyznacza jej pole i zasięg.
- Zwarcie celuje tylko w pola 2–3 przeciwnika. Gdy obydwa są puste, sięga pól 0–1.
- Dystans celuje w każdego żywego przeciwnika.
- Sąsiedzi to postacie tej samej strony na polach różniących się o 1 (Rozprysk).
- Kod: `Bitwa.cele()`, `Bitwa.sasiedzi()`, test `testy/test_szyk.gd`.

## Tury

1. Na początku rundy kolejka powstaje wg Szybkości (remisy losowo). Postacie, którym wypadł Zryw, idą na początek.
2. Potwory planują zamiar (czar i cel). Gracz widzi go nad ich głowami.
3. Na początku tury: Regeneracja, Odnowa skupienia, odliczanie odnowień (z Przyspieszeniem), szansa Nieustępliwości, zdarzenie `tura_start`. Sen i Strach zabierają turę.
4. Bohater rzuca czar z QTE. Potwór atakuje, a celowany bohater broni się QTE: Unikiem albo własnym czarem obronnym.

## Statystyki

Pełna lista z opisem działania jest w `skrypty/rdzen/staty.gd` (38 statystyk w 6 kategoriach). Gra pokazuje je w karcie postaci (Tab).

Zasada: **każda statystyka musi mieć realny wpływ na grę**. Test `testy/test_staty.gd` dla każdej z nich porównuje niską i wysoką wartość i oblewa, gdy wynik się nie zmienia. Nowa statystyka wymaga:
1. wpisu w `Staty.LISTA`,
2. użycia w zasadach (`bitwa.gd`, `jednostka.gd`, `wyprawa.gd` albo `rytm.gd`),
3. scenariusza w `test_staty.gd`.

Wartość statystyki: `Jednostka.stat(klucz)` = baza postaci + `staty` z JSON przedmiotów i augmentów + `Efekt.staty()` + stany, przycięte do min/max.

### Obrażenia jednego kontaktu

```
całość   = (moc czaru × (1 + Moc/100) + Obrażenia stałe) × modyfikatory stanów × mnożnik czaru
kontakt  = 28% / 31% / 41% całości × moc rytmu × (1 + Rezonans × liczba Perfect) × (1 + Seria × serie)
redukcja = × 100 / (100 + Pancerz albo Hart − Przebicie)      (cielesne albo duchowe)
egzekucja: × (1 + Egzekucja/100) gdy cel < 40% zdrowia
krytyk:  × (1 + (Siła krytyka − 100%) × (1 − Twardość celu))
```

Znamię na celu dokłada ×1,15 po egzekucji. Po krytyku strona celu dostaje zdarzenie `kontakt_cel` (może zmniejszyć albo przejąć cios). Potem osłona, odbicie, Ciernie, Wampiryzm, Rozprysk na sąsiadów i stan po trzecim kontakcie.

### Rany

Rana to stan z obrażeniami na początku każdej tury celu (`zar`, `jad`, `pokrzywa`, `zaduszny` w `dane/stany.json`, pole `"rana": true`). Omija pancerz i hart. Nakłada ją `Bitwa.nadaj_rane(cel, zrodlo, klucz, ile, tury)`. Wartość trzyma `Jednostka.rany`, a czas stan o tym samym kluczu, więc Nieustępliwość i oczyszczenie zdejmują też ranę. Nowa rana tego samego rodzaju nie sumuje się, zostaje silniejsza. Cel, który padnie od rany, traci turę.

### Stany z augmentów

`Bitwa.sprobuj_stan(kto, cel, klucz, tury)` rzuca na Opór (minus Siła stanów), szanuje Czujność i wykluczanie Więzów z Paraliżem, a po sukcesie emituje `stan_nalozony`. Używa jej zwykłe nakładanie stanu czaru i augmenty, które rozlewają stan na sąsiadów.

## Obrona

Blok zastąpił czar obronny każdego bohatera (`dane/obrona.json`). Kosztuje 1 skupienia. Paraliż go wyłącza, a Więzy wyłączają Unik. Gdy Więzy i brak skupienia zablokowałyby obie opcje, pozostaje awaryjny Unik.

| Bohater | Czar obronny | Premia |
|---|---|---|
| Szeptucha | Liść babki | Perfect leczy |
| Guślarz | Płomień przestrogi | Perfect oddaje skupienie, 3× Perfect oślepia |
| Bartnik | Rój wartowników | Perfect/Good kąsa napastnika |
| Strażniczka | Popielna tarcza | najsilniejsza redukcja, osłona za kontakt |

## Przedmioty (styl LoL: sposób działania)

Plik `dane/przedmioty.json` powstaje z `narzedzia/przedmioty.py` (`python -X utf8 narzedzia/przedmioty.py`). Generator składa opis w sklepie ze statystyk i tekstu działania, więc liczby w opisie zgadzają się z danymi, i zapisuje spis dla ludzi w `docs/PRZEDMIOTY.md`. Zmieniaj przedmioty w generatorze, nie w JSON.

Katalog (57): 17 składników, 19 złożonych z bierną zdolnością, 7 aktywnych, 7 zużywalnych i 7 mitycznych (unikalnych). Obejmuje wszystkie kategorie statystyk i style gry: nosiciel Grozy w zwarciu, dystans od krytyków, wsparcie i leczenie, rytm (Perfect, Seria, Wyczucie), skupienie i złoto.

| Pole | Znaczenie |
|---|---|
| `id`, `nazwa`, `opis` | opis w sklepie |
| `typ` | `pasywny`, `aktywny` (użycie w turze, nie kończy tury, `odnowienie` w turach), `zuzywalny` (`ladunki`) |
| `cena` | złoto. Sprzedaż daje 60% |
| `staty` | stałe premie, np. `{"moc": 8}` |
| `sklad` | id 2–3 składników. Posiadane składniki obniżają cenę i znikają przy złożeniu. Cena złożonego > suma składników |
| `unikalny` | najwyżej jeden na postać |
| `od_pokoju` | od którego pokoju pojawia się w sklepie |
| `cel` | dla aktywnych i zużywalnych: `ja` (domyślnie), `sojusznik` (dowolny z drużyny, także nosiciel), `wrog` (dowolny żywy, bez zasięgu) |
| `ikona` | `atlas.indeks`, np. `przedmioty.2` (atlas w `zasoby/ikony`) albo ścieżka `res://` |
| `skrypt` | zachowanie (klasa dziedzicząca po `Efekt`). Bierne zdolności: `res://skrypty/efekty/przedmioty/*.gd`. Ogólne użycia: `res://skrypty/efekty/uzycie.gd` |

Parametry zachowań leżą w tym samym wpisie (np. `"za_trafienie": 3` w Pancerzu z dębowej kory), żeby balans zmieniał się w generatorze, a nie w kodzie.

### Użycie przedmiotu

- `Bitwa.mozna_uzyc(j, i)` zwraca `""` albo powód: `Pasywny`, `Odnowienie: N`, `Zużyty`, `Nie teraz`, `Brak celu`.
- `Bitwa.cele_przedmiotu(j, i)` zwraca postacie, które można wskazać wg `cel`. Efekt może zawęzić wybór metodą `cel_dozwolony(bitwa, cel)` (Żywa woda przyjmuje tylko poległych).
- `Bitwa.uzyj_przedmiotu(j, i, cel)` z `cel = null` wybiera nosiciela, a gdy ten nie może być celem, pierwszą dozwoloną postać. Cel spoza listy: nic się nie dzieje (zwraca `""`).
- Po użyciu: odnowienie zaczyna się od `odnowienie` i spada o 1 na początku każdej tury nosiciela, zużywalny traci ładunek i znika przy zerze, zdarzenie `przedmiot` trafia do nosiciela. Gdy użycie kończy walkę, idzie `walka_koniec`.
- Ogólne `uzycie.gd` łączy pola: `leczy` (+ `leczenie_skala` × Moc leczenia), `skupienie`, `oslona`, `stan` (na cel), `oczyszcza`, `odnowienia`, `obrazenia` (+ `moc_skala` × Moc, `rodzaj`, `rozprysk_udzial`) i `druzyna: true` (działa na całą drużynę).

Postać ma 6 miejsc. Zużywalne tego samego rodzaju łączą ładunki w jednym miejscu.

### Złoto z przedmiotów

Efekt dopisuje złoto do `bitwa.lup` (Sakwa skarbnika, Pióro Raroga). `Wyprawa.po_wygranej()` dolicza je do nagrody. Bez wygranej łup przepada.

### Test

`testy/test_przedmioty.gd` sprawdza: pola i typy, ikony, pokrycie kategorii statystyk, ceny pod ekonomię wyprawy, ścieżki składania, składanie i unikalność w sklepie, oraz że **każdy przedmiot ma mierzalny wpływ**: staty zmieniają wartości postaci, użycie aktywnych i zużywalnych zmienia stan walki, a bierna zdolność daje inny wynik niż ten sam wpis bez skryptu. Nowy skrypt bierny wymaga scenariusza w `_miara_biernej()`.

## Augmenty (styl LoL Arena)

Plik `dane/augmenty.json`, 40 augmentów: po 6 dla każdego bohatera (przerabiają jego czary) i 16 ogólnych (szyk, rytm QTE, stany, przetrwanie). Wybór 1 z 3 po pokojach 1, 3, 5, 7 i 9 (`Wyprawa.AUGMENT_PO`). Jak w arenie wszystkie trzy karty jednej rundy mają tę samą rzadkość (`Wyprawa.rzadkosc_rundy()`): pokoje 1–2 srebrne, 3–5 srebrne albo złote, od 6 złote albo pryzmatyczne. Wybrany augment nie wraca, a augmenty bohatera spoza drużyny się nie pojawiają.

| Pole | Znaczenie |
|---|---|
| `id`, `nazwa`, `opis` | opis karty |
| `rzadkosc` | `srebrny` (od pokoju 1), `zloty` (od 3), `pryzmatyczny` (od 6) |
| `dla` | id bohatera albo 0 (dowolny, gracz wybiera komu) |
| `czary` | lista id czarów, które augment zmienia. Pusta: wszystkie czary bohatera `dla` (albo właściciela, gdy `dla` = 0) |
| `staty` | stałe premie |
| `skrypt` | zachowanie w `skrypty/efekty/augmenty/`, dziedziczy po `augment.gd` |
| `parametry` | liczby zachowania (udziały, progi, obrażenia ran) do strojenia bez zmiany kodu |
| `wariant` | jak augment zmienia wygląd czaru, patrz niżej |
| `ikona` | jak w przedmiotach. Do czasu własnych ikon: pola atlasów `dary`, `atrybuty` i atlasów bohaterów (0–4 czary, 5 czar obronny) |

Wspólna baza `skrypty/efekty/augmenty/augment.gd` sprawdza, czy czar podlega augmentowi (`dotyczy`, `moj_czar`), dokłada wariant wyglądu w `czar_przed` i daje pomocnicze funkcje. Podklasy nadpisują `zdarzenie(z, ctx)`, a `pokazuje_wariant(ctx)`, gdy wygląd zmienia się tylko czasem (np. przy pełnym ładunku). Kilka skryptów jest ogólnych i sterowanych parametrami: `drugi_cel`, `rana`, `oslona_sojusznikom`, `leczenie_sojusznikom`, `rozlanie_stanu`, `rozprysk_czaru`.

Zasada jak przy statystykach: **każdy augment musi poprawiać wynik walki**. `testy/test_augmenty.gd` rozgrywa scenariusz każdego augmentu bez niego i z nim (to samo ziarno) i oblewa, gdy wynik nie jest lepszy. Nowy augment wymaga wpisu w JSON, zachowania i scenariusza w `_miara()`.

### Lista augmentów

| Augment | Rzadkość | Dla | Działanie |
|---|---|---|---|
| Rozsiew paproci | srebrny | Szeptucha | Paproć pod językiem sieje zarodniki na sąsiadów celu w szyku: 45% obrażeń każdego kontaktu. Jeśli cel zamilknie, sąsiedzi też próbują oprzeć się Ciszy. |
| Szew dla sąsiada | srebrny | Szeptucha | Żywe szwy zszywają też sąsiadów Szeptuchy w szyku: każdy dostaje 60% jej leczenia z tego czaru. |
| Makowe pole | zloty | Szeptucha | Gdy Nocny wysiew uśpi cel, maki wschodzą też pod sąsiadami celu w szyku: każdy z nich zasypia, jeśli nie oprze się Snowi. |
| Parząca pokrzywa | zloty | Szeptucha | Węzeł zielarki zostawia Oparzenie pokrzywą na 2 tury: na początku każdej tury celu 6 + 30% Mocy obrażeń, z pominięciem pancerza i hartu. |
| Rosa dla wszystkich | zloty | Szeptucha | Odwrócona rosa osłania też sąsiadów Szeptuchy w szyku: 60% jej osłony, także z odbiciem ciosów. |
| Zielnik pełni | pryzmatyczny | Szeptucha | Każdy Perfect w czarach Szeptuchy daje kroplę rosy. Przy 8 kroplach następny czar jest o 50% silniejszy i leczy całą drużynę o 12 + Moc leczenia. |
| Kruki do pary | srebrny | Guślarz | Krucza dziesięcina wypuszcza drugiego kruka na najsłabszego innego wroga: 50% obrażeń każdego kontaktu. |
| Latarnia z kości | srebrny | Guślarz | Gość w latarni dopala duszę: cel poniżej 15% zdrowia po czarze ginie. Zabicie tym czarem oddaje 3 skupienia. |
| Kondukt widm | zloty | Guślarz | Pusty kondukt prowadzi widma przed całą drużyną: każdy sojusznik dostaje 40% osłony Guślarza. |
| Cień za cień | zloty | Guślarz | Zastaw cienia na celu, który ma już Więzy, zamienia je w Paraliż (bez czaru obronnego) i zadaje o 30% więcej. |
| Ostatnie słowo | zloty | Guślarz | Ostatni dźwięk zadaje o 20% więcej za każdy negatywny stan na celu, najwyżej za 4. |
| Zaduszny ogień | pryzmatyczny | Guślarz | Każdy czar Guślarza, który trafi, zapala Zaduszny ogień na 2 tury: 5 + 25% Mocy obrażeń na początku tury celu. Gdy cel padnie, płomień przeskakuje na innego wroga. |
| Znak wywiadowczyń | srebrny | Bartnik | Taniec wywiadowczyń zostawia na celu Znamię: do końca jego następnej akcji cała drużyna zadaje mu o 15% więcej. |
| Wosk na dwoje | srebrny | Bartnik | Zasklep pokrywa woskiem też sąsiadów Bartnika w szyku: 60% jego osłony. |
| Lepki rój | zloty | Bartnik | Gdy przytrzymanie w Miodzie spadziowym ma ocenę Perfect, a cel zostanie spętany, miód klei też sąsiadów celu w szyku (Więzy na 2 tury, wg Oporu). |
| Dym nad łąką | zloty | Bartnik | Dymnica okadza wszystkich wrogów w zwarciu: pozostali na polach 2–3 dostają 50% obrażeń i próbują oprzeć się Strachowi. |
| Dług z procentem | zloty | Bartnik | Bursztynowy dług zadaje o 1% więcej za każdy 1% brakującego zdrowia Bartnika, najwyżej o 60%. |
| Królowa roju | pryzmatyczny | Bartnik | Każdy Perfect w Roju wartowników zbiera pszczołę (najwyżej 6). Następny czar Bartnika wypuszcza je: każda kąsa losowego wroga za 5 + 15% Mocy. |
| Rozżarzone pęknięcie | srebrny | Strażniczka | Pęknięcie pieca sypie żarem na sąsiadów celu w szyku: 35% obrażeń każdego kontaktu. |
| Naczynia na cudzy żar | srebrny | Strażniczka | Puste naczynia wypijają osłonę celu (najwyżej 40) przed pierwszym kontaktem i przelewają ją na Strażniczkę. |
| Przeprawa przez ogień | zloty | Strażniczka | Popielna przeprawa zostawia Żar na 2 tury: 7 + 30% Mocy obrażeń na początku tury celu, z pominięciem pancerza. |
| Ognisko domowe | zloty | Strażniczka | Skóra salamandry grzeje też sąsiadów Strażniczki w szyku: każdy dostaje 60% jej leczenia z tego czaru. |
| Opiekunka pieca | zloty | Strażniczka | Gdy wróg trafia sojusznika na polu dystansowym, Strażniczka przejmuje 35% ciosu na siebie (po swoim pancerzu). |
| Serce pieca | pryzmatyczny | Strażniczka | Osłona, którą Strażniczka traci od ciosów, ładuje piec (najwyżej 80). Czar przy ładunku od 20 uwalnia żar: tyle dodatkowych obrażeń celu, z pominięciem pancerza. |
| Pierwsza kropla | srebrny | ogólny | Gdy pierwsze stuknięcie rzutu ma ocenę Perfect, pierwszy kontakt czaru trafia krytycznie. |
| Długi oddech | srebrny | ogólny | Przytrzymanie z oceną Perfect daje po czarze osłonę 10 + 25% Mocy. |
| Ramię w ramię | srebrny | ogólny | Czary są o 8% silniejsze za każdego żywego sąsiada w szyku. |
| Skok przez ognisko | srebrny | ogólny | Szybkość +4. Gdy w rundzie działasz przed wszystkimi wrogami, dostajesz Impet: czar o 20% silniejszy. |
| Kora brzozy | srebrny | ogólny | Kontakt, który zabierze co najmniej 10% zdrowia, okrywa korą: osłona 10 + 5% Zdrowia (raz na atak). |
| Stypa | srebrny | ogólny | Zabicie wroga oddaje 3 skupienia i skraca odnowienia wszystkich czarów o turę. |
| Grad po gradzie | zloty | ogólny | Każdy poziom Serii (kolejne czyste rzuty) dokłada 10% obrażeń kontaktu na sąsiadów celu w szyku. |
| Woda pamięta twarz | zloty | ogólny | Trzy Perfect w obronie zwracają napastnikowi 10 + 30% Mocy obrażeń. |
| Echo kurhanu | zloty | ogólny | Co trzeci czar wraca echem: cel dostaje jeszcze 40% obrażeń tego czaru. |
| Czoło szyku | zloty | ogólny | Na polu zwarcia: o 12% mniej otrzymanych obrażeń i Groza +20. Na polu dystansowym: czary o 12% silniejsze. |
| Nadmiar ziela | zloty | ogólny | Twoje leczenie ponad pełne zdrowie celu zamienia się w osłonę (60% nadwyżki). |
| Babie lato | zloty | ogólny | Stany z twoich czarów trwają turę dłużej. Siła stanów +15. |
| Dwie dusze | pryzmatyczny | ogólny | Każdy twój czar uderza też losowego innego wroga: 40% obrażeń każdego kontaktu. |
| Kołowrotek | pryzmatyczny | ogólny | Czysty rzut (cztery Perfect) zeruje odnowienie czaru i zwraca połowę jego kosztu. |
| Odczynianie uroku | pryzmatyczny | ogólny | Raz na rundę negatywny stan nałożony na ciebie wraca do tego, kto go nałożył. |
| Żywa woda | pryzmatyczny | ogólny | Raz na walkę zamiast paść wracasz z 30% zdrowia i zrzucasz negatywne stany. |

### Wariant wyglądu czaru

W zdarzeniu `czar_przed` augment może wypełnić `ctx.wariant`. Teatr czyta:

| Klucz | Działanie |
|---|---|
| `pigment` | `Color` barwy całego rytuału (zastępuje kolor czaru) |
| `skala` | 0.5–2.0, siła rozbłysków i rozmach efektów |
| `echo` | `true`: druga, opóźniona warstwa efektu |
| `nazwa` | podpis nad czarem w zbliżeniu |
| `augmenty` | id augmentów, które zmieniły ten rzut (dla teatru i dziennika) |

W JSON `pigment` to kolor `#rrggbb`, baza zamienia go na `Color`. Przy kilku augmentach na jednym czarze ostatni pigment wygrywa, skala bierze największą, echo się sumuje, nazwy łączą się kropką. `teatr/warianty.gd` i `teatr/szyk.gd` przekazują rzeczywiste cele, wyniki oporów i sygnały do programów w `teatr/efekty`. Trzy warianty potrzebują wyniku już przy trzecim kontakcie. `po_kontaktach` i `podsumowanie` współdzielą `akcja.wynik_f01`, dlatego `Bitwa.zakoncz()` wykonuje się dokładnie raz.

## Strażnicy

W `Wyprawa.STRAZNICY` pokój V odpowiada Wodnikowi, X Zmorze. Strażnik ma 35% więcej zdrowia i pozostaje częścią czwórki. W kolejnych rundach jego reguła obowiązuje tylko dopóki żyje. Pan brodu daje 12 osłony obu jednostkom z przodu, trzy Perfect w obronie przed nim odejmują po 12. Ćma zaćmienia zabiera każdemu 1 skupienia, a cztery Perfect w rzucie przeciw niej oddają po 1.

## Zapis i próba

`skrypty/rdzen/zapis.gd` zapisuje dane JSON przed losowaniem kolejki lub oferty oraz po transakcji. Stan RNG jest ciągiem znaków, aby zachować wszystkie 64 bity. Rekonstrukcja używa identyfikatorów z `Katalog`, bez odtwarzania obiektów i skryptów z pliku. `f01/proba_gry.gd` tworzy odrębne jednostki i efekty, z własnym generatorem losowym. W trakcie rytuału solo przejście do prób czeka do rozliczenia kontaktów. W próbie edytor wstrzymuje również zbliżenie.

## Kooperacja

`skrypty/siec/krag.gd` obsługuje ENet, UDP 24680. Kolejność dołączenia wyznacza przydział czterech bohaterów. Przed każdą decyzją gracze uzgadniają numer kroku i skrót stanu z RNG. Gospodarz przekazuje decyzje właściciela tury. Ten sam model sprawdza koszty, zasięg i dostępność. Zamiast wyniku QTE w sieci wędrują znaczniki czasu oraz wejścia. Obserwatorzy odtwarzają je z krótkim buforem, bez sygnałów dla dłoni. Gospodarz obsługuje wspólne zakupy i dary. Opuszczenie sesji przez gracza kończy połączenie.

## Zdarzenia

Lista w `skrypty/rdzen/efekt.gd`. Efekt dostaje zdarzenia swojej postaci: `czar_przed`, `kontakt_przed`, `kontakt_po`, `czar_po`, `zabicie` trafiają do rzucającego, a `trafiony`, `obrona_po`, `smierc` do celu. `leczenie` trafia do sprawcy, `przedmiot` do nosiciela użytego przedmiotu. `kontakt_cel` trafia do każdego żywego sojusznika celu (także do celu), `stan_nalozony` do napastnika i do celu. `walka_start`, `runda_start`, `tura_start` i `walka_koniec` trafiają do wszystkich.

W `czar_przed` augment może zmienić: `mnoznik` (siła czaru), `stan` (inny stan zamiast stanu czaru), `stan_tury` (dłuższy stan), `dodatkowe_cele` (`{cel, udzial}`) i `wariant`.

Przykład augmentu, który dodaje drugi cel czarom Guślarza:

```gdscript
extends Efekt
func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and ctx.czar.kto == 2:
		var inni = ctx.bitwa.zywi(ctx.bitwa.wrogowie(wlasciciel)).filter(func(j): return j != ctx.cel)
		if not inni.is_empty():
			ctx.dodatkowe_cele.append({"cel": inni[0], "udzial": 0.4})
			ctx.wariant.echo = true
```
