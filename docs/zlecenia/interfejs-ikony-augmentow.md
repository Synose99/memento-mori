# Zlecenie: ikony augmentów w stylu T/155

Dla: czat Codexa **„Interfejs - RogueLite”**. Wzorzec promptu: `interfejsy/edytor/wybor/PROMPT-MEMENTO-MORI.txt` (kierunek malarski T/155: gęsta farba olejna na ciemnej, barwnej podmalówce, światło odbite).

## Format

- 40 ikon, po jednej na augment. Arkusze jak obecne atlasy w `zasoby/ikony` (np. `dary.webp` 768×512 = 3×2 pola po 256 px): proponuję 7 arkuszy po 6 pól (`augmenty_1.webp` … `augmenty_7.webp`), kolejność jak w tabeli.
- Jeden motyw w polu, czytelna sylwetka z daleka, bez tekstu i ramek (ramkę rzadkości dokłada interfejs: srebrna, złota, pryzmatyczna).
- Augmenty bohaterów mają nawiązywać do ikony zmienianego czaru z atlasu bohatera (ten sam przedmiot, ale przemieniony), w kolorze z kolumny „pigment”.
- Bez dzwonów i dzwonków.

Po dostarczeniu: plik do `bitwa/obrazy` (synchronizacja przenosi do `zasoby/ikony`), a w `dane/augmenty.json` pole `ikona` zmieni się na `augmenty_N.indeks`. Do tego czasu gra używa pól z atlasów `dary`, `atrybuty` i atlasów bohaterów (kolumna „ikona teraz”).

| # | Augment | Rzadkość | Dla | Motyw do namalowania | Pigment | Ikona teraz |
|---|---|---|---|---|---|---|
| 1 | Rozsiew paproci (`rozsiew_paproci`) | srebrny | Szeptucha | liść paproci sypiący zarodnikami na dwie strony | #9fd46a | `szeptucha.0` |
| 2 | Szew dla sąsiada (`szew_dla_sasiada`) | srebrny | Szeptucha | dwa liście zszyte jedną czerwoną żyłką | #e05a6a | `szeptucha.2` |
| 3 | Makowe pole (`makowe_pole`) | zloty | Szeptucha | pole maków pod księżycem | #c0465a | `szeptucha.1` |
| 4 | Parząca pokrzywa (`parzaca_pokrzywa`) | zloty | Szeptucha | pokrzywa z żarzącymi się włoskami | #5f9e3a | `szeptucha.3` |
| 5 | Rosa dla wszystkich (`rosa_dla_wszystkich`) | zloty | Szeptucha | trzy krople rosy na jednym liściu | #7fd8e6 | `szeptucha.4` |
| 6 | Zielnik pełni (`zielnik_pelni`) | pryzmatyczny | Szeptucha | otwarty zielnik pełen złotego ziela | #f2d36b | `szeptucha.5` |
| 7 | Kruki do pary (`kruki_do_pary`) | srebrny | Guślarz | dwa kruki w locie, jeden cień drugiego | #4a4f7a | `guslarz.2` |
| 8 | Latarnia z kości (`latarnia_z_kosci`) | srebrny | Guślarz | latarnia z kości z białym płomieniem | #d9e6ff | `guslarz.4` |
| 9 | Kondukt widm (`kondukt_widm`) | zloty | Guślarz | rząd bladych widm z lampami | #a9b4ff | `guslarz.1` |
| 10 | Cień za cień (`cien_za_cien`) | zloty | Guślarz | cień przybity do ziemi czarnymi palcami | #2b2440 | `guslarz.3` |
| 11 | Ostatnie słowo (`ostatnie_slowo`) | zloty | Guślarz | zgaszona świeca z nitką dymu w kształcie ust | #b6b6e2 | `guslarz.0` |
| 12 | Zaduszny ogień (`zaduszny_ogien`) | pryzmatyczny | Guślarz | znicz z bladoniebieskim płomieniem | #8fd0ff | `guslarz.5` |
| 13 | Znak wywiadowczyń (`znak_wywiadowczyn`) | srebrny | Bartnik | złoty plaster miodu jako znak na skórze | #ffd23f | `bartnik.0` |
| 14 | Wosk na dwoje (`wosk_na_dwoje`) | srebrny | Bartnik | dwie dłonie pod jedną warstwą wosku | #e8b04a | `bartnik.1` |
| 15 | Lepki rój (`lepki_roj`) | zloty | Bartnik | nić miodu oplatająca trzy kostki | #b8701c | `bartnik.2` |
| 16 | Dym nad łąką (`dym_nad_laka`) | zloty | Bartnik | kadzielnica i ława szarego dymu nad trawą | #8c8070 | `bartnik.3` |
| 17 | Dług z procentem (`dlug_z_procentem`) | zloty | Bartnik | pęknięty bursztyn z jasnym środkiem | #ff8a1f | `bartnik.4` |
| 18 | Królowa roju (`krolowa_roju`) | pryzmatyczny | Bartnik | królowa pszczół w koronie z wosku | #ffc23a | `bartnik.5` |
| 19 | Rozżarzone pęknięcie (`rozzarzone_pekniecie`) | srebrny | Strażniczka | pęknięta cegła pieca sypiąca żarem | #ff6a2a | `strazniczka.0` |
| 20 | Naczynia na cudzy żar (`naczynia_na_cudzy_zar`) | srebrny | Strażniczka | pusty dzban wciągający szary strumień | #c9c0b0 | `strazniczka.2` |
| 21 | Przeprawa przez ogień (`przeprawa_przez_ogien`) | zloty | Strażniczka | bród z tlącego się popiołu | #ff3d1f | `strazniczka.3` |
| 22 | Ognisko domowe (`ognisko_domowe`) | zloty | Strażniczka | małe ognisko w kręgu kamieni | #ffb35a | `strazniczka.4` |
| 23 | Opiekunka pieca (`opiekunka_pieca`) | zloty | Strażniczka | tarcza z żaru zasłaniająca małą postać | — | `strazniczka.5` |
| 24 | Serce pieca (`serce_pieca`) | pryzmatyczny | Strażniczka | piec z czerwonym sercem w palenisku | #ff2a10 | `strazniczka.1` |
| 25 | Pierwsza kropla (`pierwsza_kropla`) | srebrny | dowolny | jedna kropla spadająca na wodę | — | `atrybuty.4` |
| 26 | Długi oddech (`dlugi_oddech`) | srebrny | dowolny | smuga oddechu w mroźnym powietrzu | — | `atrybuty.5` |
| 27 | Ramię w ramię (`ramie_w_ramie`) | srebrny | dowolny | cztery splecione dłonie | — | `dary.1` |
| 28 | Skok przez ognisko (`skok_przez_ognisko`) | srebrny | dowolny | sylwetka w skoku nad kupalnym ogniskiem | — | `atrybuty.7` |
| 29 | Kora brzozy (`kora_brzozy`) | srebrny | dowolny | płat brzozowej kory jak tarcza | — | `atrybuty.1` |
| 30 | Stypa (`stypa`) | srebrny | dowolny | stół stypy: chleb, miód i świeca | — | `atrybuty.10` |
| 31 | Grad po gradzie (`grad_po_gradzie`) | zloty | dowolny | grad bijący w kłosy | — | `atrybuty.2` |
| 32 | Woda pamięta twarz (`woda_pamieta_twarz`) | zloty | dowolny | odbicie twarzy w misie wody | — | `dary.0` |
| 33 | Echo kurhanu (`echo_kurhanu`) | zloty | dowolny | kurhan z rozchodzącymi się kręgami | — | `atrybuty.8` |
| 34 | Czoło szyku (`czolo_szyku`) | zloty | dowolny | postać z tarczą na czele szyku, za nią cienie trzech towarzyszy | — | `dary.2` |
| 35 | Nadmiar ziela (`nadmiar_ziela`) | zloty | dowolny | przelewająca się czara z zielem | — | `atrybuty.6` |
| 36 | Babie lato (`babie_lato`) | zloty | dowolny | nitki babiego lata w jesiennym świetle | — | `atrybuty.3` |
| 37 | Dwie dusze (`dwie_dusze`) | pryzmatyczny | dowolny | dwie dusze wychodzące z jednej piersi (motyw dwoduszników) | — | `dary.4` |
| 38 | Kołowrotek (`kolowrotek`) | pryzmatyczny | dowolny | kołowrotek z nicią światła | — | `atrybuty.11` |
| 39 | Odczynianie uroku (`odczynianie_uroku`) | pryzmatyczny | dowolny | czerwona nić zawiązana na nadgarstku, wosk lany na wodę | — | `dary.3` |
| 40 | Żywa woda (`zywa_woda`) | pryzmatyczny | dowolny | dzban żywej wody z promieniem światła | — | `dary.5` |
