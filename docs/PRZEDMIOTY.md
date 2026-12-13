# Katalog przedmiotów

Plik generowany przez `narzedzia/przedmioty.py` z tych samych danych co `dane/przedmioty.json`. Zasady działania pól są w `docs/PROJEKT.md`.

Ekonomia: start 150 złota, 132–330 złota za walkę (pokój 1–10), wspólna sakiewka drużyny. Przez całą wyprawę drużyna wydaje ok. 2100 złota: 5–7 przedmiotów złożonych, jeden mityczny i zapasy.

## Składniki (17)

| Przedmiot | Cena | Skład | Od pokoju | Działanie |
|---|---|---|---|---|
| **Pierścień z bursztynu** `pierscien_bursztynu` | 85 | — | 1 | Moc +8. |
| **Stary sierp** `stary_sierp` | 70 | — | 1 | Obrażenia stałe +8, Przebicie pancerza +3. |
| **Zwierciadło z cyny** `zwierciadlo_cyny` | 75 | — | 1 | Szansa na krytyk +8%. |
| **Płaszcz z zapinką** `plaszcz_z_zapinka` | 75 | — | 1 | Pancerz +12. |
| **Chusta z lnu** `chusta_z_lnu` | 75 | — | 1 | Hart +12. |
| **Korale z jarzębiny** `korale_z_jarzebiny` | 85 | — | 1 | Zdrowie +35. |
| **Kość wybijająca rytm** `kosc_rytmu` | 50 | — | 1 | Wyczucie +15 ms. |
| **Sowie pióro** `sowie_pioro` | 60 | — | 1 | Refleks +10 ms, Unik +3%. |
| **Krzemienny grot** `krzemienny_grot` | 80 | — | 1 | Przebicie pancerza +6, Przebicie hartu +6. |
| **Gromnica** `gromnica` | 70 | — | 1 | Skupienie +3. |
| **Wianek z ruty** `wianek_z_ruty` | 65 | — | 1 | Odnowa skupienia +1. |
| **Wrzeciono** `wrzeciono` | 55 | — | 1 | Przyspieszenie +20. |
| **Łapcie z łyka** `lapcie_z_lyka` | 50 | — | 1 | Szybkość +4. |
| **Bukiet krwawnika** `bukiet_krwawnika` | 50 | — | 1 | Moc leczenia +6. |
| **Mieszek z kunami** `mieszek_z_kunami` | 55 | — | 1 | Szczęście +15%. |
| **Wilczy kieł** `wilczy_kiel` | 60 | — | 1 | Groza +12, Zdrowie +10. |
| **Gałąź tarniny** `galaz_tarniny` | 50 | — | 1 | Ciernie +6. |

## Złożone (bierne) (19)

| Przedmiot | Cena | Skład | Od pokoju | Działanie |
|---|---|---|---|---|
| **Pancerz z dębowej kory** `kora_debowa` | 290 | Płaszcz z zapinką + Korale z jarzębiny | 1 | Pancerz +22, Zdrowie +50, Twardość +10%. Bierny — Kora: każde otrzymane trafienie daje +3 Pancerza do końca walki (do 6 razy). |
| **Kolczasty kożuch** `kolczasty_kozuch` | 250 | Płaszcz z zapinką + Gałąź tarniny | 1 | Pancerz +18, Ciernie +10, Siła obrony +6%. Bierny — Kolce: każdy kontakt odparty czarem obronnym lub Unikiem rani napastnika za 8 + połowę Cierni. |
| **Wilcza skóra** `wilcza_skora` | 270 | Wilczy kieł + Korale z jarzębiny | 1 | Groza +25, Zdrowie +50, Regeneracja +3. Bierny — Wycie: po każdej obronie zyskuje osłonę 6 + 30% Grozy. |
| **Lniana opończa** `lniana_oponcza` | 300 | Chusta z lnu + Korale z jarzębiny | 1 | Hart +22, Zdrowie +45, Opór +8%, Nieustępliwość +15%. Bierny — Zahartowanie: dopóki nosi negatywny stan, ma +15 Pancerza i Hartu. |
| **Zwierciadło wróżki** `zwierciadlo_wrozki` | 270 | Zwierciadło z cyny + Pierścień z bursztynu | 1 | Szansa na krytyk +14%, Moc +10. Bierny — Wróżba: pierwsze trafienie krytyczne w czarze przywraca 1 skupienia. |
| **Księżycowy sierp** `ksiezycowy_sierp` | 270 | Stary sierp + Zwierciadło z cyny | 1 | Obrażenia stałe +14, Szansa na krytyk +12%, Egzekucja +10%. Bierny — Nów: kontakty przeciw celom poniżej 40% zdrowia zawsze trafiają krytycznie. |
| **Strzałka piorunowa** `strzalka_piorunowa` | 280 | Krzemienny grot + Pierścień z bursztynu | 1 | Przebicie pancerza +10, Przebicie hartu +10, Moc +10. Bierny — Grom: trzeci kontakt czaru, który zrani, nakłada Rozbicie (−20 Pancerza i Hartu). Cel może go odeprzeć Oporem. |
| **Kieł strzygi** `kiel_strzygi` | 260 | Wilczy kieł + Pierścień z bursztynu | 1 | Moc +10, Wampiryzm +7%, Groza +8. Bierny — Głód: zabicie wroga leczy o 15% maksymalnego zdrowia. |
| **Żądło szerszenia** `zadlo_szerszenia` | 250 | Stary sierp + Krzemienny grot | 1 | Obrażenia stałe +12, Przebicie pancerza +12, Rozprysk +8%. Bierny — Rój: trafienie krytyczne rani też sąsiadów celu w szyku za 40% obrażeń kontaktu. |
| **Woskowa świeca** `woskowa_swieca` | 250 | Gromnica + Wianek z ruty | 1 | Skupienie +3, Odnowa skupienia +1, Moc +6, Oszczędność +10%. Bierny — Płomień: czary kosztujące co najmniej 3 skupienia są o 15% silniejsze. |
| **Kądziel Mokoszy** `kadziel_mokoszy` | 240 | Wrzeciono + Gromnica | 1 | Przyspieszenie +35, Skupienie +2, Wyczucie +10 ms. Bierny — Przędza: czysty rzut (4× Perfect) skraca odnowienie pozostałych czarów o 1 turę. |
| **Skrzydlate łapcie** `skrzydlate_lapcie` | 210 | Łapcie z łyka + Sowie pióro | 1 | Szybkość +6, Zryw +10%, Refleks +10 ms, Unik +6%. Bierny — Pęd: na początku walki zyskuje Impet (pierwszy czar +20%). |
| **Gęśle wędrowca** `gesle_wedrowca` | 210 | Kość wybijająca rytm + Sowie pióro | 1 | Wyczucie +20 ms, Refleks +14 ms, Rezonans +5%. Bierny — Struna: każdy Perfect w rzucie i w obronie daje 3 osłony. |
| **Fujarka pasterza** `fujarka_pasterza` | 200 | Kość wybijająca rytm + Wianek z ruty | 1 | Wyczucie +12 ms, Tolerancja +40 ms, Seria +6%. Bierny — Nuta: rzut z błędem nie zeruje Serii, tylko zmniejsza ją o połowę. |
| **Kołatka stróża** `kolatka_stroza` | 220 | Sowie pióro + Chusta z lnu | 1 | Refleks +15 ms, Opanowanie +12%, Hart +10, Siła obrony +6%. Bierny — Czuwanie: każdy Perfect w obronie przywraca 1 skupienia. |
| **Wieniec z krwawnika** `wieniec_krwawnika` | 230 | Bukiet krwawnika + Wianek z ruty | 1 | Moc leczenia +10, Odnowa skupienia +1, Przyjmowanie leczenia +10%. Bierny — Dzielenie: leczenie czarem leczy też najsłabszego innego sojusznika za 35% tej wartości. |
| **Czara żywej wody** `czara_zywej_wody` | 260 | Bukiet krwawnika + Korale z jarzębiny | 1 | Moc leczenia +6, Zdrowie +40, Siła osłon +15%. Bierny — Zdrój: na początku każdej rundy daje 8 osłony sojusznikowi z najniższym zdrowiem. |
| **Torba zielarki** `torba_zielarki` | 190 | Bukiet krwawnika + Mieszek z kunami | 1 | Moc leczenia +6, Szczęście +10%, Zdrowie +25. Bierny — Zapas: każde użycie przedmiotu aktywnego lub zużywalnego leczy o 12 i przywraca 1 skupienia. |
| **Sakwa skarbnika** `sakwa_skarbnika` | 230 | Mieszek z kunami + Korale z jarzębiny | 1 | Szczęście +25%, Zdrowie +30. Bierny — Skarbnik: każda wygrana walka daje dodatkowe 20 złota. |

## Aktywne (7)

| Przedmiot | Cena | Skład | Od pokoju | Działanie |
|---|---|---|---|---|
| **Lipowa tarcza** `lipowa_tarcza` · cel: sojusznik | 250 | Płaszcz z zapinką + Chusta z lnu | 1 | Pancerz +12, Hart +12, Siła osłon +10%. Aktywny (odnowienie 3 tury): daje sojusznikowi 40 osłony. Nie kończy tury. |
| **Róg tura** `rog_tura` | 230 | Wilczy kieł + Łapcie z łyka | 1 | Groza +10, Szybkość +3. Aktywny (odnowienie 4 tury): cała drużyna zyskuje Impet (następny czar +20%). Nie kończy tury. |
| **Krzesiwo Swarożyca** `krzesiwo_swarozyca` · cel: wróg | 260 | Pierścień z bursztynu + Gromnica | 1 | Moc +12, Skupienie +2. Aktywny (odnowienie 3 tury): rani wroga za 30 + 60% Mocy (duchowe). Nie kończy tury. |
| **Leszczynowa różdżka** `leszczynowa_rozdzka` · cel: sojusznik | 220 | Bukiet krwawnika + Gromnica | 1 | Moc leczenia +8, Skupienie +2. Aktywny (odnowienie 3 tury): leczy sojusznika za 35 + Moc leczenia. Nie kończy tury. |
| **Wrzeciono Doli** `wrzeciono_doli` | 210 | Wrzeciono + Kość wybijająca rytm | 1 | Przyspieszenie +25, Wyczucie +10 ms. Aktywny (odnowienie 5 tur): skraca odnowienie wszystkich czarów o 2 tury. Nie kończy tury. |
| **Wianek kupalny** `wianek_kupalny` · cel: sojusznik | 230 | Wianek z ruty + Chusta z lnu | 1 | Opór +12%, Odnowa skupienia +1, Nieustępliwość +10%. Aktywny (odnowienie 4 tury): zdejmuje z sojusznika negatywne stany i daje mu Czujność. Nie kończy tury. |
| **Makowa kadzielnica** `makowa_kadzielnica` · cel: wróg | 260 | — | 3 | Siła stanów +10%, Hart +8. Aktywny (odnowienie 5 tur): usypia wroga: traci najbliższą turę. Nie kończy tury. |

## Zużywalne (7)

| Przedmiot | Cena | Skład | Od pokoju | Działanie |
|---|---|---|---|---|
| **Napar z dziurawca** `mikstura_dziurawca` | 50 | — | 1 | Zużywalny (2 ładunki): leczy 45 zdrowia. Nie kończy tury. |
| **Napar z maku** `napar_maku` | 60 | — | 1 | Zużywalny (2 ładunki): przywraca 4 skupienia. Nie kończy tury. |
| **Sól gromniczna** `sol_gromnicza` | 70 | — | 1 | Zużywalny (1 ładunek): zdejmuje negatywne stany i daje 20 osłony. Nie kończy tury. |
| **Miód pitny** `miod_pitny` · cel: sojusznik | 60 | — | 1 | Zużywalny (2 ładunki): leczy sojusznika o 30 i przywraca mu 2 skupienia. Nie kończy tury. |
| **Garść popiołu** `garsc_popiolu` · cel: wróg | 55 | — | 1 | Zużywalny (2 ładunki): oślepia wroga: jego następny czar jest o 30% słabszy i nie trafia krytycznie. Nie kończy tury. |
| **Dym z jałowca** `dym_jalowca` | 60 | — | 1 | Zużywalny (1 ładunek): cała drużyna zyskuje 15 osłony. Nie kończy tury. |
| **Żywa woda** `zywa_woda` · cel: sojusznik | 140 | — | 3 | Zużywalny (1 ładunek): wskrzesza poległego sojusznika z 30% zdrowia. Nie kończy tury. |

## Mityczne (unikalne) (7)

| Przedmiot | Cena | Skład | Od pokoju | Działanie |
|---|---|---|---|---|
| **Serce dębu Peruna** `serce_debu` | 520 | Pancerz z dębowej kory + Wilczy kieł | 5 | Zdrowie +110, Pancerz +30, Hart +20, Groza +25, Regeneracja +4, Twardość +20%. Bierny — Święty dąb: raz na walkę śmiertelny cios zostawia 1 zdrowia i daje osłonę 30% maksymalnego zdrowia. Unikalny. |
| **Kostur Welesa** `kostur_welesa` | 500 | Woskowa świeca + Pierścień z bursztynu | 5 | Moc +30, Skupienie +4, Odnowa skupienia +1, Przebicie hartu +12, Oszczędność +15%. Bierny — Zaświaty: co trzeci czar w walce jest o 40% silniejszy. Unikalny. |
| **Łuk Dziewanny** `luk_dziewanny` | 500 | Księżycowy sierp + Zwierciadło z cyny | 4 | Szansa na krytyk +25%, Siła krytyka +30%, Obrażenia stałe +16, Precyzja +12%. Bierny — Łowy: każde trafienie krytyczne daje +8% Siły krytyka do końca walki (do 6 razy). Unikalny. |
| **Struna Striboga** `struna_striboga` | 460 | Gęśle wędrowca + Kość wybijająca rytm | 4 | Wyczucie +35 ms, Refleks +20 ms, Rezonans +8%, Seria +8%, Opanowanie +10%. Bierny — Wicher: czysty rzut (4× Perfect) daje każdemu sojusznikowi 1 skupienia i 10 osłony. Unikalny. |
| **Zapaska Żywii** `zapaska_zywii` | 480 | Wieniec z krwawnika + Korale z jarzębiny | 4 | Moc leczenia +20, Przyjmowanie leczenia +15%, Siła osłon +20%, Zdrowie +40. Bierny — Wiosna: na początku każdej rundy leczy całą drużynę o 5 + 30% Mocy leczenia. Unikalny. |
| **Topór Peruna** `topor_peruna` · cel: wróg | 540 | Krzesiwo Swarożyca + Krzemienny grot | 6 | Moc +25, Obrażenia stałe +15, Przebicie hartu +10. Aktywny (odnowienie 4 tury): piorun rani wroga za 45 + 80% Mocy (duchowe), a połowa spada na sąsiadów celu. Nie kończy tury. Unikalny. |
| **Pióro Raroga** `pioro_raroga` | 380 | — | 3 | Szczęście +40%, Zryw +12%, Szybkość +5. Bierny — Ognisty ptak: każda wygrana walka daje 30 złota, a każde zabicie przez nosiciela 6 złota. Unikalny. |
