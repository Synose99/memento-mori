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

Potem osłona, odbicie, Ciernie, Wampiryzm, Rozprysk na sąsiadów i stan po trzecim kontakcie.

## Obrona

Blok zastąpił czar obronny każdego bohatera (`dane/obrona.json`). Kosztuje 1 skupienia. Paraliż go wyłącza, a Więzy wyłączają Unik.

| Bohater | Czar obronny | Premia |
|---|---|---|
| Szeptucha | Liść babki | Perfect leczy |
| Guślarz | Płomień przestrogi | Perfect oddaje skupienie, 3× Perfect oślepia |
| Bartnik | Rój wartowników | Perfect/Good kąsa napastnika |
| Strażniczka | Popielna tarcza | najsilniejsza redukcja, osłona za kontakt |

## Przedmioty (styl LoL: sposób działania)

Plik `dane/przedmioty.json`. Pola:

| Pole | Znaczenie |
|---|---|
| `id`, `nazwa`, `opis` | opis w sklepie |
| `typ` | `pasywny`, `aktywny` (użycie w turze, nie kończy tury, `odnowienie` w turach), `zuzywalny` (`ladunki`) |
| `cena` | złoto. Sprzedaż daje 60% |
| `staty` | stałe premie, np. `{"moc": 8}` |
| `sklad` | id składników. Posiadane składniki obniżają cenę i znikają przy złożeniu |
| `unikalny` | najwyżej jeden na postać |
| `od_pokoju` | od którego pokoju pojawia się w sklepie |
| `ikona` | `atlas.indeks`, np. `przedmioty.2` (atlas w `zasoby/ikony`) albo ścieżka `res://` |
| `skrypt` | zachowanie (klasa dziedzicząca po `Efekt`). Ogólne użycia: `res://skrypty/efekty/uzycie.gd` |

Postać ma 6 miejsc. Zużywalne tego samego rodzaju łączą ładunki.

## Augmenty (styl LoL Arena)

Plik `dane/augmenty.json`. Wybór 1 z 3 po pokojach 1, 3, 5, 7 i 9 (`Wyprawa.AUGMENT_PO`).

| Pole | Znaczenie |
|---|---|
| `id`, `nazwa`, `opis` | opis karty |
| `rzadkosc` | `srebrny` (od pokoju 1), `zloty` (od 3), `pryzmatyczny` (od 6) |
| `dla` | id bohatera albo 0 (dowolny, gracz wybiera komu) |
| `czary` | lista id czarów, które augment zmienia (do opisu i podświetlenia) |
| `staty` | stałe premie |
| `skrypt` | zachowanie, zwykle reakcja na `czar_przed` i `kontakt_po` |
| `wariant` | jak augment zmienia wygląd czaru, patrz niżej |
| `ikona` | jak w przedmiotach |

### Wariant wyglądu czaru

W zdarzeniu `czar_przed` augment może wypełnić `ctx.wariant`. Teatr czyta:

| Klucz | Działanie |
|---|---|
| `pigment` | `Color` barwy całego rytuału (zastępuje kolor czaru) |
| `skala` | 0.5–2.0, siła rozbłysków i rozmach efektów |
| `echo` | `true`: druga, opóźniona warstwa efektu |
| `nazwa` | podpis nad czarem w zbliżeniu |

Gdy Animator spelli dostarczy osobne warianty animacji, teatr wybierze je po kluczu `animacja` (`res://` do pliku efektu).

## Zdarzenia

Lista w `skrypty/rdzen/efekt.gd`. Efekt dostaje zdarzenia swojej postaci: `czar_przed`, `kontakt_przed`, `kontakt_po`, `czar_po` trafiają do rzucającego, a `trafiony`, `obrona_po`, `smierc` do celu. `walka_start`, `runda_start`, `tura_start` trafiają do wszystkich.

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
