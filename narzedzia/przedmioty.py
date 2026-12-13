"""Generator dane/przedmioty.json.

Katalog przedmiotów jest opisany tutaj, a opis w sklepie (pole "opis")
powstaje ze statystyk i tekstu działania, więc liczby w opisie zawsze
zgadzają się z danymi. Uruchom: python -X utf8 narzedzia/przedmioty.py
Zapisuje też spis dla ludzi: docs/PRZEDMIOTY.md.
"""
import json
import pathlib

# Nazwy i jednostki statystyk jak w skrypty/rdzen/staty.gd.
NAZWY = {
    "zycie": ("Zdrowie", ""), "regeneracja": ("Regeneracja", ""), "pancerz": ("Pancerz", ""),
    "hart": ("Hart", ""), "unik": ("Unik", "%"), "obrona": ("Siła obrony", "%"), "opor": ("Opór", "%"),
    "nieustepliwosc": ("Nieustępliwość", "%"), "ciernie": ("Ciernie", ""),
    "przyjmowanie_leczenia": ("Przyjmowanie leczenia", "%"), "sila_oslon": ("Siła osłon", "%"),
    "hart_krytyczny": ("Twardość", "%"), "moc": ("Moc", ""), "obrazenia": ("Obrażenia stałe", ""),
    "kryt": ("Szansa na krytyk", "%"), "sila_kryt": ("Siła krytyka", "%"),
    "przebicie_p": ("Przebicie pancerza", ""), "przebicie_h": ("Przebicie hartu", ""),
    "wampiryzm": ("Wampiryzm", "%"), "precyzja": ("Precyzja", "%"), "egzekucja": ("Egzekucja", "%"),
    "rozprysk": ("Rozprysk", "%"), "sila_stanow": ("Siła stanów", "%"), "skupienie": ("Skupienie", ""),
    "odnowa_skupienia": ("Odnowa skupienia", ""), "oszczednosc": ("Oszczędność", "%"),
    "przyspieszenie": ("Przyspieszenie", ""), "szybkosc": ("Szybkość", ""), "zryw": ("Zryw", "%"),
    "wyczucie": ("Wyczucie", " ms"), "tolerancja": ("Tolerancja", " ms"), "refleks": ("Refleks", " ms"),
    "opanowanie": ("Opanowanie", "%"), "rezonans": ("Rezonans", "%"), "seria": ("Seria", "%"),
    "leczenie": ("Moc leczenia", ""), "groza": ("Groza", ""), "szczescie": ("Szczęście", "%"),
}

UZYCIE = "res://skrypty/efekty/uzycie.gd"
P = "res://skrypty/efekty/przedmioty/"


def sklad(id, nazwa, cena, staty, ikona):
    return {"id": id, "nazwa": nazwa, "typ": "pasywny", "cena": cena, "staty": staty, "ikona": ikona}


def zloz(id, nazwa, cena, sklad_, staty, ikona, skrypt, bierna, **reszta):
    w = {"id": id, "nazwa": nazwa, "typ": "pasywny", "cena": cena, "sklad": sklad_, "staty": staty,
         "ikona": ikona, "skrypt": P + skrypt + ".gd", "_tekst": bierna}
    w.update(reszta)
    return w


def aktywny(id, nazwa, cena, odnowienie, cel, staty, ikona, tekst, dzialanie, sklad_=None, skrypt=UZYCIE, **reszta):
    w = {"id": id, "nazwa": nazwa, "typ": "aktywny", "cena": cena, "odnowienie": odnowienie, "cel": cel,
         "staty": staty, "ikona": ikona, "skrypt": skrypt, "_tekst": tekst}
    if sklad_:
        w["sklad"] = sklad_
    w.update(dzialanie)
    w.update(reszta)
    return w


def zuzywalny(id, nazwa, cena, ladunki, cel, ikona, tekst, dzialanie, skrypt=UZYCIE, **reszta):
    w = {"id": id, "nazwa": nazwa, "typ": "zuzywalny", "cena": cena, "ladunki": ladunki, "cel": cel,
         "ikona": ikona, "skrypt": skrypt, "_tekst": tekst}
    w.update(dzialanie)
    w.update(reszta)
    return w


KATALOG = [
    # ------------------------------------------------------------ składniki
    sklad("pierscien_bursztynu", "Pierścień z bursztynu", 85, {"moc": 8}, "przedmioty.0"),
    sklad("stary_sierp", "Stary sierp", 70, {"obrazenia": 8, "przebicie_p": 3}, "przedmioty.1"),
    sklad("zwierciadlo_cyny", "Zwierciadło z cyny", 75, {"kryt": 8}, "przedmioty.2"),
    sklad("plaszcz_z_zapinka", "Płaszcz z zapinką", 75, {"pancerz": 12}, "przedmioty.4"),
    sklad("chusta_z_lnu", "Chusta z lnu", 75, {"hart": 12}, "atrybuty.1"),
    sklad("korale_z_jarzebiny", "Korale z jarzębiny", 85, {"zycie": 35}, "dary.2"),
    sklad("kosc_rytmu", "Kość wybijająca rytm", 50, {"wyczucie": 15}, "atrybuty.11"),
    sklad("sowie_pioro", "Sowie pióro", 60, {"refleks": 10, "unik": 3}, "atrybuty.3"),
    sklad("krzemienny_grot", "Krzemienny grot", 80, {"przebicie_p": 6, "przebicie_h": 6}, "atrybuty.2"),
    sklad("gromnica", "Gromnica", 70, {"skupienie": 3}, "atrybuty.10"),
    sklad("wianek_z_ruty", "Wianek z ruty", 65, {"odnowa_skupienia": 1}, "atrybuty.4"),
    sklad("wrzeciono", "Wrzeciono", 55, {"przyspieszenie": 20}, "dary.3"),
    sklad("lapcie_z_lyka", "Łapcie z łyka", 50, {"szybkosc": 4}, "atrybuty.5"),
    sklad("bukiet_krwawnika", "Bukiet krwawnika", 50, {"leczenie": 6}, "atrybuty.6"),
    sklad("mieszek_z_kunami", "Mieszek z kunami", 55, {"szczescie": 15}, "atrybuty.9"),
    sklad("wilczy_kiel", "Wilczy kieł", 60, {"groza": 12, "zycie": 10}, "atrybuty.8"),
    sklad("galaz_tarniny", "Gałąź tarniny", 50, {"ciernie": 6}, "atrybuty.7"),

    # ------------------------------------------------- złożone: przetrwanie
    zloz("kora_debowa", "Pancerz z dębowej kory", 290, ["plaszcz_z_zapinka", "korale_z_jarzebiny"],
         {"pancerz": 22, "zycie": 50, "hart_krytyczny": 10}, "przedmioty.4", "kora",
         "Kora: każde otrzymane trafienie daje +3 Pancerza do końca walki (do 6 razy).",
         za_trafienie=3, maks=6),
    zloz("kolczasty_kozuch", "Kolczasty kożuch", 250, ["plaszcz_z_zapinka", "galaz_tarniny"],
         {"pancerz": 18, "ciernie": 10, "obrona": 6}, "atrybuty.7", "kozuch",
         "Kolce: każdy kontakt odparty czarem obronnym lub Unikiem rani napastnika za 8 + połowę Cierni.",
         kolce=8),
    zloz("wilcza_skora", "Wilcza skóra", 270, ["wilczy_kiel", "korale_z_jarzebiny"],
         {"groza": 25, "zycie": 50, "regeneracja": 3}, "atrybuty.8", "wilcza_skora",
         "Wycie: po każdej obronie zyskuje osłonę 6 + 30% Grozy.", oslona=6, z_grozy=0.3),
    zloz("lniana_oponcza", "Lniana opończa", 300, ["chusta_z_lnu", "korale_z_jarzebiny"],
         {"hart": 22, "zycie": 45, "opor": 8, "nieustepliwosc": 15}, "przedmioty.4", "oponcza",
         "Zahartowanie: dopóki nosi negatywny stan, ma +15 Pancerza i Hartu.", premia=15),

    # ------------------------------------------------------ złożone: atak
    zloz("zwierciadlo_wrozki", "Zwierciadło wróżki", 270, ["zwierciadlo_cyny", "pierscien_bursztynu"],
         {"kryt": 14, "moc": 10}, "przedmioty.2", "zwierciadlo_wrozki",
         "Wróżba: pierwsze trafienie krytyczne w czarze przywraca 1 skupienia."),
    zloz("ksiezycowy_sierp", "Księżycowy sierp", 270, ["stary_sierp", "zwierciadlo_cyny"],
         {"obrazenia": 14, "kryt": 12, "egzekucja": 10}, "przedmioty.1", "ksiezycowy_sierp",
         "Nów: kontakty przeciw celom poniżej 40% zdrowia zawsze trafiają krytycznie."),
    zloz("strzalka_piorunowa", "Strzałka piorunowa", 280, ["krzemienny_grot", "pierscien_bursztynu"],
         {"przebicie_p": 10, "przebicie_h": 10, "moc": 10}, "atrybuty.2", "strzalka_piorunowa",
         "Grom: trzeci kontakt czaru, który zrani, nakłada Rozbicie (−20 Pancerza i Hartu). Cel może go odeprzeć Oporem."),
    zloz("kiel_strzygi", "Kieł strzygi", 260, ["wilczy_kiel", "pierscien_bursztynu"],
         {"moc": 10, "wampiryzm": 7, "groza": 8}, "atrybuty.8", "kiel_strzygi",
         "Głód: zabicie wroga leczy o 15% maksymalnego zdrowia.", ulamek=0.15),
    zloz("zadlo_szerszenia", "Żądło szerszenia", 250, ["stary_sierp", "krzemienny_grot"],
         {"obrazenia": 12, "przebicie_p": 12, "rozprysk": 8}, "przedmioty.1", "zadlo",
         "Rój: trafienie krytyczne rani też sąsiadów celu w szyku za 40% obrażeń kontaktu.", udzial=0.4),

    # -------------------------------------------------- złożone: skupienie
    zloz("woskowa_swieca", "Woskowa świeca", 250, ["gromnica", "wianek_z_ruty"],
         {"skupienie": 3, "odnowa_skupienia": 1, "moc": 6, "oszczednosc": 10}, "atrybuty.10", "swieca",
         "Płomień: czary kosztujące co najmniej 3 skupienia są o 15% silniejsze.", prog=3, premia=0.15),
    zloz("kadziel_mokoszy", "Kądziel Mokoszy", 240, ["wrzeciono", "gromnica"],
         {"przyspieszenie": 35, "skupienie": 2, "wyczucie": 10}, "dary.3", "kadziel",
         "Przędza: czysty rzut (4× Perfect) skraca odnowienie pozostałych czarów o 1 turę."),

    # ---------------------------------------------- złożone: tempo i rytm
    zloz("skrzydlate_lapcie", "Skrzydlate łapcie", 210, ["lapcie_z_lyka", "sowie_pioro"],
         {"szybkosc": 6, "zryw": 10, "refleks": 10, "unik": 6}, "atrybuty.3", "lapcie",
         "Pęd: na początku walki zyskuje Impet (pierwszy czar +20%)."),
    zloz("gesle_wedrowca", "Gęśle wędrowca", 210, ["kosc_rytmu", "sowie_pioro"],
         {"wyczucie": 20, "refleks": 14, "rezonans": 5}, "atrybuty.11", "gesle",
         "Struna: każdy Perfect w rzucie i w obronie daje 3 osłony.", za_perfect=3),
    zloz("fujarka_pasterza", "Fujarka pasterza", 200, ["kosc_rytmu", "wianek_z_ruty"],
         {"wyczucie": 12, "tolerancja": 40, "seria": 6}, "atrybuty.5", "fujarka",
         "Nuta: rzut z błędem nie zeruje Serii, tylko zmniejsza ją o połowę."),
    zloz("kolatka_stroza", "Kołatka stróża", 220, ["sowie_pioro", "chusta_z_lnu"],
         {"refleks": 15, "opanowanie": 12, "hart": 10, "obrona": 6}, "atrybuty.1", "kolatka",
         "Czuwanie: każdy Perfect w obronie przywraca 1 skupienia."),

    # ------------------------------------------- złożone: wsparcie i wyprawa
    zloz("wieniec_krwawnika", "Wieniec z krwawnika", 230, ["bukiet_krwawnika", "wianek_z_ruty"],
         {"leczenie": 10, "odnowa_skupienia": 1, "przyjmowanie_leczenia": 10}, "atrybuty.6", "wieniec",
         "Dzielenie: leczenie czarem leczy też najsłabszego innego sojusznika za 35% tej wartości.", udzial=0.35),
    zloz("czara_zywej_wody", "Czara żywej wody", 260, ["bukiet_krwawnika", "korale_z_jarzebiny"],
         {"leczenie": 6, "zycie": 40, "sila_oslon": 15}, "przedmioty.5", "czara",
         "Zdrój: na początku każdej rundy daje 8 osłony sojusznikowi z najniższym zdrowiem.", oslona=8),
    zloz("torba_zielarki", "Torba zielarki", 190, ["bukiet_krwawnika", "mieszek_z_kunami"],
         {"leczenie": 6, "szczescie": 10, "zycie": 25}, "przedmioty.3", "torba",
         "Zapas: każde użycie przedmiotu aktywnego lub zużywalnego leczy o 12 i przywraca 1 skupienia.",
         leczy=12, skupienie=1),
    zloz("sakwa_skarbnika", "Sakwa skarbnika", 230, ["mieszek_z_kunami", "korale_z_jarzebiny"],
         {"szczescie": 25, "zycie": 30}, "atrybuty.9", "lup",
         "Skarbnik: każda wygrana walka daje dodatkowe 20 złota.", za_wygrana=20, za_zabicie=0),

    # -------------------------------------------------------------- aktywne
    aktywny("lipowa_tarcza", "Lipowa tarcza", 250, 3, "sojusznik",
            {"pancerz": 12, "hart": 12, "sila_oslon": 10}, "atrybuty.1",
            "daje sojusznikowi 40 osłony.", {"oslona": 40},
            sklad_=["plaszcz_z_zapinka", "chusta_z_lnu"]),
    aktywny("rog_tura", "Róg tura", 230, 4, "ja", {"groza": 10, "szybkosc": 3}, "atrybuty.8",
            "cała drużyna zyskuje Impet (następny czar +20%).", {"stan": "impet", "druzyna": True},
            sklad_=["wilczy_kiel", "lapcie_z_lyka"]),
    aktywny("krzesiwo_swarozyca", "Krzesiwo Swarożyca", 260, 3, "wrog", {"moc": 12, "skupienie": 2}, "dary.1",
            "rani wroga za 30 + 60% Mocy (duchowe).", {"obrazenia": 30, "moc_skala": 0.6, "rodzaj": "duchowe"},
            sklad_=["pierscien_bursztynu", "gromnica"]),
    aktywny("leszczynowa_rozdzka", "Leszczynowa różdżka", 220, 3, "sojusznik", {"leczenie": 8, "skupienie": 2},
            "atrybuty.6", "leczy sojusznika za 35 + Moc leczenia.", {"leczy": 35, "leczenie_skala": 1.0},
            sklad_=["bukiet_krwawnika", "gromnica"]),
    aktywny("wrzeciono_doli", "Wrzeciono Doli", 210, 5, "ja", {"przyspieszenie": 25, "wyczucie": 10}, "dary.3",
            "skraca odnowienie wszystkich czarów o 2 tury.", {"odnowienia": 2},
            sklad_=["wrzeciono", "kosc_rytmu"]),
    aktywny("wianek_kupalny", "Wianek kupalny", 230, 4, "sojusznik",
            {"opor": 12, "odnowa_skupienia": 1, "nieustepliwosc": 10}, "atrybuty.4",
            "zdejmuje z sojusznika negatywne stany i daje mu Czujność.", {"oczyszcza": True, "stan": "czujnosc"},
            sklad_=["wianek_z_ruty", "chusta_z_lnu"]),
    aktywny("makowa_kadzielnica", "Makowa kadzielnica", 260, 5, "wrog", {"sila_stanow": 10, "hart": 8},
            "przedmioty.3", "usypia wroga: traci najbliższą turę.", {"stan": "sen"}, od_pokoju=3),

    # ------------------------------------------------------------ zużywalne
    zuzywalny("mikstura_dziurawca", "Napar z dziurawca", 50, 2, "ja", "przedmioty.5",
              "leczy 45 zdrowia.", {"leczy": 45}),
    zuzywalny("napar_maku", "Napar z maku", 60, 2, "ja", "przedmioty.3",
              "przywraca 4 skupienia.", {"skupienie": 4}),
    zuzywalny("sol_gromnicza", "Sól gromniczna", 70, 1, "ja", "atrybuty.0",
              "zdejmuje negatywne stany i daje 20 osłony.", {"oczyszcza": True, "oslona": 20}),
    zuzywalny("miod_pitny", "Miód pitny", 60, 2, "sojusznik", "przedmioty.5",
              "leczy sojusznika o 30 i przywraca mu 2 skupienia.", {"leczy": 30, "skupienie": 2}),
    zuzywalny("garsc_popiolu", "Garść popiołu", 55, 2, "wrog", "dary.5",
              "oślepia wroga: jego następny czar jest o 30% słabszy i nie trafia krytycznie.", {"stan": "slepota"}),
    zuzywalny("dym_jalowca", "Dym z jałowca", 60, 1, "ja", "dary.0",
              "cała drużyna zyskuje 15 osłony.", {"oslona": 15, "druzyna": True}),
    zuzywalny("zywa_woda", "Żywa woda", 140, 1, "sojusznik", "przedmioty.5",
              "wskrzesza poległego sojusznika z 30% zdrowia.", {"wskrzesza": 0.3},
              skrypt=P + "zywa_woda.gd", od_pokoju=3),

    # ----------------------------------------------------- mityczne (unikalne)
    zloz("serce_debu", "Serce dębu Peruna", 520, ["kora_debowa", "wilczy_kiel"],
         {"zycie": 110, "pancerz": 30, "hart": 20, "groza": 25, "regeneracja": 4, "hart_krytyczny": 20},
         "dary.2", "serce_debu",
         "Święty dąb: raz na walkę śmiertelny cios zostawia 1 zdrowia i daje osłonę 30% maksymalnego zdrowia.",
         unikalny=True, od_pokoju=5, oslona=0.3),
    zloz("kostur_welesa", "Kostur Welesa", 500, ["woskowa_swieca", "pierscien_bursztynu"],
         {"moc": 30, "skupienie": 4, "odnowa_skupienia": 1, "przebicie_h": 12, "oszczednosc": 15},
         "dary.0", "kostur",
         "Zaświaty: co trzeci czar w walce jest o 40% silniejszy.", unikalny=True, od_pokoju=5, co_ile=3, premia=0.4),
    zloz("luk_dziewanny", "Łuk Dziewanny", 500, ["ksiezycowy_sierp", "zwierciadlo_cyny"],
         {"kryt": 25, "sila_kryt": 30, "obrazenia": 16, "precyzja": 12}, "dary.4", "luk",
         "Łowy: każde trafienie krytyczne daje +8% Siły krytyka do końca walki (do 6 razy).",
         unikalny=True, od_pokoju=4, za_kryt=8, maks=6),
    zloz("struna_striboga", "Struna Striboga", 460, ["gesle_wedrowca", "kosc_rytmu"],
         {"wyczucie": 35, "refleks": 20, "rezonans": 8, "seria": 8, "opanowanie": 10}, "dary.4", "struna",
         "Wicher: czysty rzut (4× Perfect) daje każdemu sojusznikowi 1 skupienia i 10 osłony.",
         unikalny=True, od_pokoju=4, skupienie=1, oslona=10),
    zloz("zapaska_zywii", "Zapaska Żywii", 480, ["wieniec_krwawnika", "korale_z_jarzebiny"],
         {"leczenie": 20, "przyjmowanie_leczenia": 15, "sila_oslon": 20, "zycie": 40}, "dary.2", "zapaska",
         "Wiosna: na początku każdej rundy leczy całą drużynę o 5 + 30% Mocy leczenia.",
         unikalny=True, od_pokoju=4, leczy=5, z_mocy=0.3),
    aktywny("topor_peruna", "Topór Peruna", 540, 4, "wrog",
            {"moc": 25, "obrazenia": 15, "przebicie_h": 10}, "atrybuty.2",
            "piorun rani wroga za 45 + 80% Mocy (duchowe), a połowa spada na sąsiadów celu.",
            {"obrazenia": 45, "moc_skala": 0.8, "rodzaj": "duchowe", "rozprysk_udzial": 0.5},
            sklad_=["krzesiwo_swarozyca", "krzemienny_grot"], unikalny=True, od_pokoju=6),
    {"id": "pioro_raroga", "nazwa": "Pióro Raroga", "typ": "pasywny", "cena": 380,
     "staty": {"szczescie": 40, "zryw": 12, "szybkosc": 5}, "ikona": "dary.1", "skrypt": P + "lup.gd",
     "unikalny": True, "od_pokoju": 3, "za_wygrana": 30, "za_zabicie": 6,
     "_tekst": "Ognisty ptak: każda wygrana walka daje 30 złota, a każde zabicie przez nosiciela 6 złota."},
]


def liczba(v):
    return str(int(v)) if float(v).is_integer() else str(v)


def odmiana(n, jeden, kilka, wiele):
    if n == 1:
        return jeden
    if n % 10 in (2, 3, 4) and n % 100 not in (12, 13, 14):
        return kilka
    return wiele


def opis(w):
    czesci = []
    staty = w.get("staty", {})
    if staty:
        czesci.append(", ".join("%s +%s%s" % (NAZWY[k][0], liczba(v), NAZWY[k][1]) for k, v in staty.items()) + ".")
    tekst = w.pop("_tekst", "")
    if w["typ"] == "aktywny":
        n = w["odnowienie"]
        czesci.append("Aktywny (odnowienie %d %s): %s Nie kończy tury." % (n, odmiana(n, "tura", "tury", "tur"), tekst))
    elif w["typ"] == "zuzywalny":
        n = w["ladunki"]
        czesci.append("Zużywalny (%d %s): %s Nie kończy tury." % (n, odmiana(n, "ładunek", "ładunki", "ładunków"), tekst))
    elif tekst:
        czesci.append("Bierny — " + tekst)
    if w.get("unikalny"):
        czesci.append("Unikalny.")
    return " ".join(czesci)


GRUPY = [
    ("Składniki", lambda w: w["typ"] == "pasywny" and "sklad" not in w and "skrypt" not in w),
    ("Złożone (bierne)", lambda w: w["typ"] == "pasywny" and "sklad" in w and not w.get("unikalny")),
    ("Aktywne", lambda w: w["typ"] == "aktywny" and not w.get("unikalny")),
    ("Zużywalne", lambda w: w["typ"] == "zuzywalny"),
    ("Mityczne (unikalne)", lambda w: w.get("unikalny")),
]


def spis(wynik):
    nazwy = {w["id"]: w["nazwa"] for w in wynik}
    linie = ["# Katalog przedmiotów", "",
             "Plik generowany przez `narzedzia/przedmioty.py` z tych samych danych co `dane/przedmioty.json`. "
             "Zasady działania pól są w `docs/PROJEKT.md`.", "",
             "Ekonomia: start 150 złota, 132–330 złota za walkę (pokój 1–10), wspólna sakiewka drużyny. "
             "Przez całą wyprawę drużyna wydaje ok. 2100 złota: 5–7 przedmiotów złożonych, jeden mityczny i zapasy.", ""]
    for tytul, warunek in GRUPY:
        grupa = [w for w in wynik if warunek(w)]
        linie += ["## %s (%d)" % (tytul, len(grupa)), "", "| Przedmiot | Cena | Skład | Od pokoju | Działanie |",
                  "|---|---|---|---|---|"]
        for w in grupa:
            sk = " + ".join(nazwy[s] for s in w.get("sklad", [])) or "—"
            cel = {"sojusznik": " · cel: sojusznik", "wrog": " · cel: wróg"}.get(w.get("cel", "ja"), "")
            linie.append("| **%s** `%s`%s | %d | %s | %d | %s |" % (
                w["nazwa"], w["id"], cel, w["cena"], sk, w.get("od_pokoju", 1), w["opis"]))
        linie.append("")
    return "\n".join(linie)


def main():
    korzen = pathlib.Path(__file__).resolve().parent.parent
    wynik = []
    for w in KATALOG:
        w = dict(w)
        w["ikona"] = "res://zasoby/ikony/przedmioty/%s.webp" % w["id"]
        w["opis"] = opis(w)
        wynik.append(w)
    linie = ",\n ".join(json.dumps(w, ensure_ascii=False) for w in wynik)
    (korzen / "dane" / "przedmioty.json").write_text("[\n " + linie + "\n]\n", encoding="utf-8", newline="\n")
    (korzen / "docs" / "PRZEDMIOTY.md").write_text(spis(wynik), encoding="utf-8", newline="\n")
    print("Przedmiotów:", len(wynik))


if __name__ == "__main__":
    main()
