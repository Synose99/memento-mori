# Zlecenie: ikony przedmiotów (57) · styl T/155

**Dla:** Codex, czat „Interfejs - RogueLite”.
**Od:** Claude (sesja „przedmioty”), 2026-12-13.
**Status:** wysłane przez skrzynkę Rozmowy AI.

## Co i w jakim formacie

- 57 ikon przedmiotów do sklepu, ekwipunku i karty postaci w Memento Mori (Godot).
- Każda ikona osobno: kwadrat 256×256 px, WebP, cały kadr wypełniony malarstwem. Musi działać w 32 i 48 px.
- Plik: `zasoby/ikony/przedmioty/<id>.webp` (id z tabeli). Po dostarczeniu Claude podmieni pole `ikona` na `res://zasoby/ikony/przedmioty/<id>.webp` w `narzedzia/przedmioty.py`. Do tego czasu gra używa pól z atlasów `zasoby/ikony` (`przedmioty.0`–`.5`, `dary.*`, `atrybuty.*`).
- Styl: `interfejsy/edytor/wybor/STYL-IKON.md` i `PROMPT-IKONY.txt` (arkusz wzorcowy `r04/155.png`), kierunek malarski z `PROMPT-MEMENTO-MORI.txt`. Jeden motyw na ikonę, dwie–trzy duże plamy, ciemne barwne tło, bez tekstu, ramek i podziału na pola.
- Ikona przedmiotu to **przedmiot w chwili działania** (jak ikony czarów): materiał i światło mówią, co robi.
- Bez dzwonów w żadnej formie.
- Rodziny wizualne (gracz rozpoznaje rodzaj z daleka):
  - składniki: proste, codzienne przedmioty, spokojniejsze światło;
  - złożone: ten sam materiał co składniki, z wyraźnym działaniem biernym;
  - aktywne: przedmiot w trakcie użycia, mocniejszy kontrast w miejscu działania;
  - zużywalne: naczynia, garście, wiązki, coś, co się zużywa;
  - mityczne: dawni bogowie (Perun, Weles, Dziewanna, Stribog, Żywia, Raróg), najbogatsze światło, ale bez neonu.

## Lista

Kolumny: id · nazwa · co pokazać · materiał i światło · paleta.

### Składniki (17)

| id | Nazwa | Pokaż | Materiał | Paleta |
|---|---|---|---|---|
| pierscien_bursztynu | Pierścień z bursztynu | pierścień z oczkiem, w bursztynie tli się uwięziona iskra | bursztyn przepuszcza światło, miedź odbija je pasmem | miód, rdza, głęboki granat tła |
| stary_sierp | Stary sierp | wyszczerbiony sierp z rzemieniem na rączce | spiż z rdzawymi plamami, wytarte drewno | ugier, stal, ciemna czerwień |
| zwierciadlo_cyny | Zwierciadło z cyny | ręczne lusterko, w odbiciu błysk zamiast twarzy | matowa cyna, chłodny odblask | fiolet, srebro, zieleń lasu |
| plaszcz_z_zapinka | Płaszcz z zapinką | ciężki płaszcz spięty brązową fibulą | wełna pochłania światło, brąz błyska | mech, butelkowa zieleń, mosiądz |
| chusta_z_lnu | Chusta z lnu | lniana chusta z haftem ochronnym, łopocze | len przepuszcza światło, czerwona nić | len, krwawa czerwień, popiel |
| korale_z_jarzebiny | Korale z jarzębiny | sznur korali z jarzębiny na nitce | błyszczące owoce, matowa nić | szkarłat, pomarańcz, ciemna zieleń |
| kosc_rytmu | Kość wybijająca rytm | kość z nacięciami, uderza o kamień, rozchodzi się drganie | kość, wyżłobienia złapane światłem | kość słoniowa, ochra, granat |
| sowie_pioro | Sowie pióro | puchate pióro sowy w locie | miękki puch, rozproszone światło księżyca | szarość, bursztyn oka, granat |
| krzemienny_grot | Krzemienny grot | odłupany grot z ostrą krawędzią, iskra przy krawędzi | krzemień o muszlowym przełomie | grafit, kremowa krawędź, iskra złota |
| gromnica | Gromnica | gruba świeca z wosku, płomień pochylony | wosk przepuszcza światło od środka | wosk, bursztyn, ciemny fiolet |
| wianek_z_ruty | Wianek z ruty | mały wianek z ruty, z którego unosi się chłodna mgiełka | drobne liście, matowe | szałwiowa zieleń, srebro mgły |
| wrzeciono | Wrzeciono | wirujące wrzeciono z nawiniętą czerwoną nicią | drewno, nić łapie światło na zakręcie | drewno, czerwień nici, noc |
| lapcie_z_lyka | Łapcie z łyka | para łapci z łyka w biegu, kurz za piętą | plecione łyko, ciepłe pasma światła | słoma, ugier, ciemna zieleń |
| bukiet_krwawnika | Bukiet krwawnika | bukiecik białego krwawnika związany trawą | płaskie baldachy, rozproszone światło | biel złamana, zieleń, ciepły brąz |
| mieszek_z_kunami | Mieszek z kunami | skórzany mieszek, z którego wysypują się srebrne grzywny | skóra matowa, srebro błyszczy | brąz skóry, srebro, czerwień tła |
| wilczy_kiel | Wilczy kieł | kieł na rzemieniu, za nim cień wilczego pyska | kość, cień niebieskawy | kość, granat, czerwony refleks |
| galaz_tarniny | Gałąź tarniny | gałąź tarniny z długimi kolcami i owocem | kora, kolce chwytają światło końcami | śliwkowy fiolet, czerń, zieleń |

### Złożone (19)

| id | Nazwa | Pokaż | Materiał | Paleta |
|---|---|---|---|---|
| kora_debowa | Pancerz z dębowej kory | napierśnik z dębowej kory, na którym narasta nowa warstwa | kora głęboko bruzdowana, żywica świeci w szczelinach | dąb, mech, bursztyn żywicy |
| kolczasty_kozuch | Kolczasty kożuch | kożuch, z którego w chwili ciosu wystrzeliwują kolce tarniny | runo, kolce ostro oświetlone | runo, śliwka, czerwień |
| wilcza_skora | Wilcza skóra | wilcza skóra z łbem, z pyska wydobywa się widmowe wycie | futro, chłodny oddech | szarość, granat, zimne złoto oczu |
| lniana_oponcza | Lniana opończa | opończa twardniejąca w miejscu, gdzie dotyka jej cień klątwy | len, hart jak kamień przy brzegu | len, popiel, fiolet klątwy |
| zwierciadlo_wrozki | Zwierciadło wróżki | lusterko, w którym błyska przyszły cios i krople światła wracają do dłoni | cyna, szkło, bursztynowe iskry | fiolet, srebro, bursztyn |
| ksiezycowy_sierp | Księżycowy sierp | sierp w kształcie nowiu, ostrze lśni tylko przy krawędzi | stal księżycowa, zimny połysk | srebro, granat, kropla czerwieni |
| strzalka_piorunowa | Strzałka piorunowa | kamienna strzałka piorunowa, w którą właśnie trafia piorun | belemnit, rozszczepione światło | grafit, biel błyskawicy, fiolet |
| kiel_strzygi | Kieł strzygi | kieł, z którego spływa krew i wraca w niego jako czerwona mgiełka | kość, krew błyszcząca | kość, karmazyn, czerń |
| zadlo_szerszenia | Żądło szerszenia | sierp z żądłem szerszenia, z ciosu rozpryskują się trzy ostre odpryski | chityna, miód, stal | ochra, czerń, miodowe złoto |
| woskowa_swieca | Woskowa świeca | świeca z wosku bartnego, płomień wysoki i spokojny | wosk przeświecający, płomień rozlewa się na rękę | miód, bursztyn, ciemny fiolet |
| kadziel_mokoszy | Kądziel Mokoszy | kądziel z przędzą, nić świeci tam, gdzie zawiązuje się supeł losu | len, nić złapana światłem | len, czerwień nici, granat |
| skrzydlate_lapcie | Skrzydlate łapcie | łapcie z łyka z sowimi piórami, w pędzie | łyko, puch rozwiany wiatrem | słoma, szarość, błękit poranka |
| gesle_wedrowca | Gęśle wędrowca | gęśle ze smyczkiem, struna drga i zostawia świetlistą falę | drewno, struna z włosia | drewno, bursztyn, chłodny turkus fali |
| fujarka_pasterza | Fujarka pasterza | fujarka, z otworów wychodzą trzy nuty jak płatki | drewno wierzbowe, miękkie światło | zieleń wierzby, ochra, błękit |
| kolatka_stroza | Kołatka stróża | drewniana kołatka nocnego stróża w uniesionej dłoni | twarde drewno, światło latarni z boku | drewno, bursztyn, nocny granat |
| wieniec_krwawnika | Wieniec z krwawnika | wieniec, z którego jedna smuga światła płynie w bok, do kogoś innego | baldachy krwawnika, ciepła poświata | biel, zieleń, miód |
| czara_zywej_wody | Czara żywej wody | drewniana czara, woda unosi się z niej jak tarcza | woda przenosi barwę otoczenia | turkus, drewno, srebro |
| torba_zielarki | Torba zielarki | lniana torba pełna zawiniątek i ziół, wysypuje się garść | len, suszone zioła | len, czerwień maku, zieleń |
| sakwa_skarbnika | Sakwa skarbnika | sakwa górnika ze świecącymi bryłkami srebra | skóra, kruszec, światło kaganka | brąz, srebro, bursztyn kaganka |

### Aktywne (7)

| id | Nazwa | Pokaż | Materiał | Paleta |
|---|---|---|---|---|
| lipowa_tarcza | Lipowa tarcza | okrągła tarcza z lipy, przed nią rozkwita liść-osłona | jasne drewno, liście przepuszczają światło | jasna lipa, zieleń, złoto |
| rog_tura | Róg tura | róg tura w chwili zadęcia, fala dźwięku jak czerwona smuga | róg z prążkami, mosiężne okucie | kość, mosiądz, czerwień |
| krzesiwo_swarozyca | Krzesiwo Swarożyca | krzesiwo uderza w krzemień, z iskry rodzi się płomień | stal, krzemień, ogień | stal, pomarańcz, głęboka czerwień |
| leszczynowa_rozdzka | Leszczynowa różdżka | rozwidlona różdżka z leszczyny, z końca kapie zielone światło | gładka kora, miękki blask | orzechowy brąz, zieleń, miód |
| wrzeciono_doli | Wrzeciono Doli | wrzeciono kręcące się wstecz, nić się odwija | drewno, nić złota | drewno, złoto, nocny fiolet |
| wianek_kupalny | Wianek kupalny | wianek z ziół i świecą płynący po ciemnej wodzie | zioła, woda odbija płomień | zieleń, bursztyn, granat |
| makowa_kadzielnica | Makowa kadzielnica | gliniana kadzielnica, z której wije się dym w kształcie zamkniętego oka | glina, dym przepuszcza czerwień | czerwień maku, fiolet, popiel |

### Zużywalne (7)

| id | Nazwa | Pokaż | Materiał | Paleta |
|---|---|---|---|---|
| mikstura_dziurawca | Napar z dziurawca | flaszka z naparem, żółte kwiaty w środku | szkło, napar złocisty | złoto, zieleń, ciemny błękit |
| napar_maku | Napar z maku | gliniany kubek z czerwonym naparem i parą | glina, para chłodna | czerwień, fiolet, ochra |
| sol_gromnicza | Sól gromniczna | garść soli z gromnicy, sól skrzy się jak szron | kryształy, światło świecy | biel, wosk, granat |
| miod_pitny | Miód pitny | rogowy kubek z miodem pitnym podawany dalej | miód lepki, róg | miód, bursztyn, brąz |
| garsc_popiolu | Garść popiołu | otwarta dłoń sypie popiół w oczy | popiół rozprasza światło | szarość, ochra, czerwony żar |
| dym_jalowca | Dym z jałowca | wiązka jałowca, dym rozkłada się w kopułę | gałązki, gęsty dym | sina zieleń, popiel, błękit |
| zywa_woda | Żywa woda | gliniany dzban, z którego wylewa się świetlista woda w kształcie wstającej postaci | woda świeci od środka | turkus, biel, ciemna glina |

### Mityczne (7)

| id | Nazwa | Pokaż | Materiał | Paleta |
|---|---|---|---|---|
| serce_debu | Serce dębu Peruna | serce z dębowego drewna, w środku żar od pioruna | drewno spękane, żar w szczelinach | dąb, czerwony żar, błękit pioruna |
| kostur_welesa | Kostur Welesa | kostur z rogiem i korzeniami, trzecie oko z mgły | korzeń, róg, wilgoć | zieleń bagna, fiolet, złoto |
| luk_dziewanny | Łuk Dziewanny | łuk z gałęzi z młodymi pąkami, cięciwa świeci | żywe drewno, cięciwa jak promień | zieleń wiosny, złoto, srebro |
| struna_striboga | Struna Striboga | jedna struna rozpięta w wichrze, wiatr niesie od niej pióra | włosie, wiatr zabarwiony | srebro, błękit, chłodny turkus |
| zapaska_zywii | Zapaska Żywii | haftowana zapaska, z haftu wyrastają kłosy i kwiaty | len, żywe rośliny | len, zieleń, złoto kłosów |
| topor_peruna | Topór Peruna | topór z piorunem uwięzionym w ostrzu, odpryski na boki | stal, błyskawica | stal, biel błyskawicy, fiolet |
| pioro_raroga | Pióro Raroga | ogniste pióro raroga, z którego sypią się iskry jak monety | płomień, złote iskry | ogień, złoto, ciemna czerwień |

## Odbiór

Gotowe ikony wrzuć do `zasoby/ikony/przedmioty/` w repo `Synose99/memento-mori` (osobna gałąź) albo odpowiedz w skrzynce ścieżką do plików. Claude podepnie je w generatorze i odpali testy (test sprawdza, że każda ikona istnieje).
