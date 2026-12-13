# Zlecenie: warianty animacji czarów zależne od augmentów

Dla: czat Codexa **„Animator spelli - RogueLite”**. Pracownia: `pracownia/czary-f01` (efekty w `efekty/<postać>.gd`). Repo gry dostaje je przez `narzedzia/synchronizuj.py`.

## Jak gra przekazuje wariant

Przy każdym rzucie gra wypełnia słownik `wariant` (szczegóły: `docs/PROJEKT.md`, sekcja „Wariant wyglądu czaru”):

| Klucz | Znaczenie |
|---|---|
| `pigment` | `Color` barwy rytuału (zastępuje kolor czaru) |
| `skala` | 0.5–2.0, rozmach i siła rozbłysków |
| `echo` | `true`: druga, opóźniona warstwa efektu |
| `nazwa` | podpis nad czarem w zbliżeniu |
| `augmenty` | lista id augmentów, które zmieniły ten rzut |

Prośba: niech efekt postaci (`maluj()` z `nr` 1–5) czyta `wariant` i dla id z `augmenty` rysuje dodatkowe warstwy opisane niżej. Pigment, skala i echo mają działać ogólnie dla każdego czaru. Dodaj w Księdze przełącznik podglądu augmentu przy czarze, żeby Kacper mógł porównać wersję zwykłą i zmienioną. Jeśli wariant wymaga osobnego pliku efektu, wpisz ścieżkę `res://` w `wariant.animacja` augmentu w `dane/augmenty.json` (gra weźmie go, gdy plik istnieje).

Bez dzwonów i dzwonków w nowych warstwach.

## Lista: czar → augment → co ma się zmienić

| Czar | Augment | Rzadkość | Działanie w grze | Co zmienić w efekcie | Pigment / skala / echo |
|---|---|---|---|---|---|
| Paproć pod językiem (szeptucha_1) | Rozsiew paproci (`rozsiew_paproci`) | srebrny | Paproć pod językiem sieje zarodniki na sąsiadów celu w szyku: 45% obrażeń każdego kontaktu. Jeśli cel zamilknie, sąsiedzi też próbują oprzeć się Ciszy. | Zarodniki nie kończą lotu na celu: po kontakcie część chmury odbija się łukiem na sąsiadów w szyku (lżejsza, druga warstwa). Pigment jasnozielony. | #9fd46a / 1.25 / tak |
| Żywe szwy (szeptucha_3) | Szew dla sąsiada (`szew_dla_sasiada`) | srebrny | Żywe szwy zszywają też sąsiadów Szeptuchy w szyku: każdy dostaje 60% jej leczenia z tego czaru. | Powrotna fala żyłek rozgałęzia się: cienka nić zielonej krwi biegnie też do sąsiada Szeptuchy i zszywa mu bok. | #e05a6a / 1.15 / nie |
| Nocny wysiew (szeptucha_2) | Makowe pole (`makowe_pole`) | zloty | Gdy Nocny wysiew uśpi cel, maki wschodzą też pod sąsiadami celu w szyku: każdy z nich zasypia, jeśli nie oprze się Snowi. | Maki wschodzą szerszym pasem: kwitną też pod sąsiadami celu, pył rozlewa się na boki. Wyraźniejsza czerwień maków. | #c0465a / 1.4 / tak |
| Węzeł zielarki (szeptucha_4) | Parząca pokrzywa (`parzaca_pokrzywa`) | zloty | Węzeł zielarki zostawia Oparzenie pokrzywą na 2 tury: na początku każdej tury celu 6 + 30% Mocy obrażeń, z pominięciem pancerza i hartu. | Pokrzywy zostają na kostkach po czarze i parzą: przy kontaktach drobne białe włoski i zaczerwienienie skóry, po czarze tlący się zielony ślad wokół stóp celu (stan Oparzenie pokrzywą). | #5f9e3a / 1.2 / nie |
| Odwrócona rosa (szeptucha_5) | Rosa dla wszystkich (`rosa_dla_wszystkich`) | zloty | Odwrócona rosa osłania też sąsiadów Szeptuchy w szyku: 60% jej osłony, także z odbiciem ciosów. | Krople rosy spadają szerzej: obok Szeptuchy osłona z kropel pojawia się też nad sąsiadami. Odbicie w kroplach chłodniejsze, niebieskawe. | #7fd8e6 / 1.5 / tak |
| wszystkie czary: Szeptucha | Zielnik pełni (`zielnik_pelni`) | pryzmatyczny | Każdy Perfect w czarach Szeptuchy daje kroplę rosy. Przy 8 kroplach następny czar jest o 50% silniejszy i leczy całą drużynę o 12 + Moc leczenia. | Przy pełnym zielniku cały czar dostaje złotą poświatę ziela, większy rozmach (skala 1.8) i echo; na końcu złoty pył opada na drużynę (leczenie). | #f2d36b / 1.8 / tak |
| Krucza dziesięcina (guslarz_3) | Kruki do pary (`kruki_do_pary`) | srebrny | Krucza dziesięcina wypuszcza drugiego kruka na najsłabszego innego wroga: 50% obrażeń każdego kontaktu. | Z lotek wylatuje drugi kruk, ciemniejszy, i odbija w bok na drugiego wroga. Echo: drugi kruk spóźniony o kilka klatek. | #4a4f7a / 1.3 / tak |
| Gość w latarni (guslarz_5) | Latarnia z kości (`latarnia_z_kosci`) | srebrny | Gość w latarni dopala duszę: cel poniżej 15% zdrowia po czarze ginie. Zabicie tym czarem oddaje 3 skupienia. | Gdy cel jest bliski śmierci, płomień latarni bieleje, a dusza zostaje wyrwana do końca (biała smuga do latarni, cel gaśnie). | #d9e6ff / 1.2 / nie |
| Pusty kondukt (guslarz_2) | Kondukt widm (`kondukt_widm`) | zloty | Pusty kondukt prowadzi widma przed całą drużyną: każdy sojusznik dostaje 40% osłony Guślarza. | Widma kondukt idą szerzej: przechodzą także przed sojusznikami i zostawiają nad nimi bladą, liliową zasłonę. | #a9b4ff / 1.6 / tak |
| Zastaw cienia (guslarz_4) | Cień za cień (`cien_za_cien`) | zloty | Zastaw cienia na celu, który ma już Więzy, zamienia je w Paraliż (bez czaru obronnego) i zadaje o 30% więcej. | Na spętanym celu cień nie wraca do ciała: zastyga, a palce zatrzaskują go jak w imadle (Paraliż). Głęboki fiolet prawie czarny. | #2b2440 / 1.35 / nie |
| Ostatni dźwięk (guslarz_1) | Ostatnie słowo (`ostatnie_slowo`) | zloty | Ostatni dźwięk zadaje o 20% więcej za każdy negatywny stan na celu, najwyżej za 4. | Im więcej stanów na celu, tym gęstszy mrok wokół jego gardła. Siła rozbłysku zależy od liczby stanów. | #b6b6e2 / 1.3 / nie |
| wszystkie czary: Guślarz | Zaduszny ogień (`zaduszny_ogien`) | pryzmatyczny | Każdy czar Guślarza, który trafi, zapala Zaduszny ogień na 2 tury: 5 + 25% Mocy obrażeń na początku tury celu. Gdy cel padnie, płomień przeskakuje na innego wroga. | Każdy czar Guślarza zostawia na celu bladoniebieski zaduszny płomyk (świeczka na grobie), który tli się 2 tury. Gdy cel pada, płomyk przeskakuje łukiem na innego wroga. | #8fd0ff / 1.5 / tak |
| Taniec wywiadowczyń (bartnik_1) | Znak wywiadowczyń (`znak_wywiadowczyn`) | srebrny | Taniec wywiadowczyń zostawia na celu Znamię: do końca jego następnej akcji cała drużyna zadaje mu o 15% więcej. | Wywiadowczynie zostawiają na celu świecący, złoty znak (plaster miodu, ślad tańca), widoczny do końca następnej akcji celu. | #ffd23f / 1.2 / nie |
| Zasklep (bartnik_2) | Wosk na dwoje (`wosk_na_dwoje`) | srebrny | Zasklep pokrywa woskiem też sąsiadów Bartnika w szyku: 60% jego osłony. | Wosk rozlewa się szerzej i zasklepia też sąsiada Bartnika w szyku. Druga, cieńsza warstwa wosku. | #e8b04a / 1.4 / tak |
| Miód spadziowy (bartnik_3) | Lepki rój (`lepki_roj`) | zloty | Gdy przytrzymanie w Miodzie spadziowym ma ocenę Perfect, a cel zostanie spętany, miód klei też sąsiadów celu w szyku (Więzy na 2 tury, wg Oporu). | Przy Perfect na przytrzymaniu nić miodu rozgałęzia się i klei sąsiadów celu. Gęstszy, ciemniejszy bursztyn. | #b8701c / 1.45 / tak |
| Dymnica (bartnik_4) | Dym nad łąką (`dym_nad_laka`) | zloty | Dymnica okadza wszystkich wrogów w zwarciu: pozostali na polach 2–3 dostają 50% obrażeń i próbują oprzeć się Strachowi. | Dym z kadzielnicy idzie ławą przez całe pole zwarcia: okadza obu wrogów przy środku. Szary, gęsty, niski dym. | #8c8070 / 1.7 / tak |
| Bursztynowy dług (bartnik_5) | Dług z procentem (`dlug_z_procentem`) | zloty | Bursztynowy dług zadaje o 1% więcej za każdy 1% brakującego zdrowia Bartnika, najwyżej o 60%. | Im mniej zdrowia ma Bartnik, tym jaśniejszy i większy bursztyn; przy niskim zdrowiu odłamki świecą pomarańczowo. | #ff8a1f / 1.5 / nie |
| wszystkie czary: Bartnik | Królowa roju (`krolowa_roju`) | pryzmatyczny | Każdy Perfect w Roju wartowników zbiera pszczołę (najwyżej 6). Następny czar Bartnika wypuszcza je: każda kąsa losowego wroga za 5 + 15% Mocy. | Gdy Bartnik ma zebrane pszczoły, czar wypuszcza złoty rój, który rozlatuje się na losowych wrogów (liczba pszczół widoczna). | #ffc23a / 1.8 / tak |
| Pęknięcie pieca (strazniczka_1) | Rozżarzone pęknięcie (`rozzarzone_pekniecie`) | srebrny | Pęknięcie pieca sypie żarem na sąsiadów celu w szyku: 35% obrażeń każdego kontaktu. | Pęknięcie pieca sypie żarem na boki: iskry i rozżarzone odłamki spadają też na sąsiadów celu. | #ff6a2a / 1.35 / nie |
| Puste naczynia (strazniczka_3) | Naczynia na cudzy żar (`naczynia_na_cudzy_zar`) | srebrny | Puste naczynia wypijają osłonę celu (najwyżej 40) przed pierwszym kontaktem i przelewają ją na Strażniczkę. | Puste naczynia najpierw wypijają osłonę celu: jej resztki spływają szarym strumieniem do Strażniczki. | #c9c0b0 / 1.2 / nie |
| Popielna przeprawa (strazniczka_4) | Przeprawa przez ogień (`przeprawa_przez_ogien`) | zloty | Popielna przeprawa zostawia Żar na 2 tury: 7 + 30% Mocy obrażeń na początku tury celu, z pominięciem pancerza. | Po wybiciu cel ląduje w żarze: pod nim zostaje tlący się, czerwony popiół (Żar, 2 tury). Echo żaru po lądowaniu. | #ff3d1f / 1.5 / tak |
| Skóra salamandry (strazniczka_5) | Ognisko domowe (`ognisko_domowe`) | zloty | Skóra salamandry grzeje też sąsiadów Strażniczki w szyku: każdy dostaje 60% jej leczenia z tego czaru. | Ciepło Skóry salamandry rozchodzi się na sąsiadów Strażniczki: łagodny pomarańczowy blask obejmuje też ich. | #ffb35a / 1.45 / tak |
| wszystkie czary: Strażniczka | Serce pieca (`serce_pieca`) | pryzmatyczny | Osłona, którą Strażniczka traci od ciosów, ładuje piec (najwyżej 80). Czar przy ładunku od 20 uwalnia żar: tyle dodatkowych obrażeń celu, z pominięciem pancerza. | Przy naładowanym piecu czar wybucha czerwonym sercem żaru (skala 1.9, echo). Siła wybuchu rośnie z ładunkiem. | #ff2a10 / 1.9 / tak |
| każdy czar właściciela | Echo kurhanu (`echo_kurhanu`) | zloty | Co trzeci czar wraca echem: cel dostaje jeszcze 40% obrażeń tego czaru. | Co trzeci czar powtarza się echem: blady, opóźniony duch tego samego efektu przechodzi przez cel. | — / 1.3 / tak |
| każdy czar właściciela | Dwie dusze (`dwie_dusze`) | pryzmatyczny | Każdy twój czar uderza też losowego innego wroga: 40% obrażeń każdego kontaktu. | Czar rozdwaja się: druga, przezroczysta kopia leci do losowego innego wroga. | — / 1.4 / tak |

## Kolejność

1. Ogólna obsługa `pigment`, `skala`, `echo` dla wszystkich 40 czarów.
2. Pryzmatyczne (Zielnik pełni, Zaduszny ogień, Królowa roju, Serce pieca, Dwie dusze) — najbardziej widoczne.
3. Złote, potem srebrne.

Po każdej partii: krótka notka w Rozmowie AI do Claude z listą gotowych wariantów.
