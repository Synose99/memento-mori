extends "res://testy/przypadek.gd"
## Katalog przedmiotów: każdy przedmiot ma mierzalny wpływ, ścieżki
## składania się zgadzają, aktywne i zużywalne liczą odnowienie i ładunki.
##
## Bierne zdolności (skrypt przedmiotu pasywnego) sprawdza scenariusz w
## _miara_biernej(): ten sam wpis z skryptem i bez niego musi dać inny
## wynik. Nowy skrypt bierny bez scenariusza oblewa test.

const TYPY := ["pasywny", "aktywny", "zuzywalny"]
const CELE := ["ja", "sojusznik", "wrog"]

func _wpisy() -> Array:
	Katalog.wczytaj()
	return Katalog.przedmioty.values()

func _wpis(id: String) -> Dictionary:
	return Katalog.przedmioty[id]

## Kopia wpisu bez zachowania (do porównania „ze skryptem / bez”).
func _wersja(wpis: Dictionary, ze_skryptem: bool) -> Dictionary:
	var w: Dictionary = wpis.duplicate(true)
	if not ze_skryptem:
		w.erase("skrypt")
	return w

# ------------------------------------------------------------- dane

func test_pola_i_typy() -> void:
	var ile := _wpisy().size()
	sprawdz(ile >= 40 and ile <= 60, "liczba przedmiotów %d" % ile)
	for w in _wpisy():
		var id: String = w.id
		for pole in ["nazwa", "opis", "typ", "cena", "ikona"]:
			sprawdz(w.has(pole), "%s: brak pola %s" % [id, pole])
		sprawdz(w.get("typ") in TYPY, "%s: typ %s" % [id, w.get("typ")])
		sprawdz(String(w.get("cel", "ja")) in CELE, "%s: cel %s" % [id, w.get("cel")])
		for k in w.get("staty", {}):
			sprawdz(Staty.istnieje(k), "%s: nieznana statystyka %s" % [id, k])
			sprawdz(String(w.opis).contains(Staty.nazwa(k)), "%s: opis bez %s" % [id, Staty.nazwa(k)])
		var s: String = w.get("skrypt", "")
		sprawdz(s == "" or ResourceLoader.exists(s), "%s: brak skryptu %s" % [id, s])
		if w.typ == "aktywny":
			sprawdz(int(w.get("odnowienie", 0)) > 0, id + ": aktywny bez odnowienia")
		if w.typ == "zuzywalny":
			sprawdz(int(w.get("ladunki", 0)) > 0, id + ": zużywalny bez ładunków")
		if w.typ != "pasywny":
			sprawdz(s != "", id + ": użycie bez skryptu")
		if w.get("unikalny", false):
			sprawdz(int(w.get("od_pokoju", 1)) >= 3, id + ": unikalny dostępny od pierwszego pokoju")

func test_ikony_istnieja() -> void:
	var pola := {"atrybuty": 12}
	for w in _wpisy():
		var k: String = w.ikona
		if k.begins_with("res://"):
			sprawdz(ResourceLoader.exists(k), "%s: brak ikony %s" % [w.id, k])
			continue
		var czesci := k.split(".")
		sprawdz(czesci.size() == 2 and ResourceLoader.exists("res://zasoby/ikony/%s.webp" % czesci[0]),
			"%s: atlas %s" % [w.id, k])
		if czesci.size() == 2:
			sprawdz(int(czesci[1]) >= 0 and int(czesci[1]) < int(pola.get(czesci[0], 6)), "%s: pole %s" % [w.id, k])

func test_pokryte_kategorie_statystyk() -> void:
	var kategorie := {}
	for w in _wpisy():
		for k in w.get("staty", {}):
			kategorie[Staty.definicja(k)[2]] = true
	for k in Staty.KATEGORIE:
		sprawdz(kategorie.has(k), "żaden przedmiot nie daje statystyk z kategorii " + k)

func test_ceny_pod_ekonomie_wyprawy() -> void:
	for w in _wpisy():
		var c := int(w.cena)
		if w.typ == "zuzywalny":
			sprawdz(c >= 40 and c <= 150, "%s: cena zużywalnego %d" % [w.id, c])
		elif not w.has("sklad") and not w.get("unikalny", false) and w.typ == "pasywny" and not w.has("skrypt"):
			sprawdz(c >= 45 and c <= 110, "%s: cena składnika %d" % [w.id, c])
		elif w.get("unikalny", false):
			sprawdz(c >= 350 and c <= 600, "%s: cena mitycznego %d" % [w.id, c])
		else:
			sprawdz(c >= 180 and c <= 320, "%s: cena złożonego %d" % [w.id, c])
	# Pierwszy sklep (150 złota startu) musi pozwolić coś kupić.
	var w := Wyprawa.new(3)
	var tanie := w.oferta_sklepu().filter(func(p: Dictionary) -> bool: return int(p.cena) <= 150)
	sprawdz(tanie.size() >= 10, "tanich przedmiotów na start: %d" % tanie.size())

# ---------------------------------------------------- ścieżki składania

func test_sciezki_skladania() -> void:
	for w in _wpisy():
		if not w.has("sklad"):
			continue
		var sklad: Array = w.sklad
		sprawdz(sklad.size() >= 2 and sklad.size() <= 3, "%s: %d składników" % [w.id, sklad.size()])
		var suma := 0
		var widziane := {}
		for s in sklad:
			sprawdz(Katalog.przedmioty.has(s), "%s: brak składnika %s" % [w.id, s])
			sprawdz(not widziane.has(s), "%s: składnik %s dwa razy" % [w.id, s])
			widziane[s] = true
			if Katalog.przedmioty.has(s):
				var sk: Dictionary = Katalog.przedmioty[s]
				suma += int(sk.cena)
				sprawdz(sk.typ != "zuzywalny", "%s: zużywalny składnik %s" % [w.id, s])
				sprawdz(int(sk.get("od_pokoju", 1)) <= int(w.get("od_pokoju", 1)), "%s: składnik %s dostępny później" % [w.id, s])
		sprawdz(int(w.cena) > suma, "%s: cena %d nie większa od składników %d" % [w.id, int(w.cena), suma])
		sprawdz(w.has("skrypt"), w.id + ": złożony bez unikalnej zdolności")

func test_skladanie_w_sklepie() -> void:
	var w := Wyprawa.new(4)
	w.zloto = 2000
	var j := w.druzyna[2]
	var kora := _wpis("kora_debowa")
	var pelna := w.cena(kora, j)
	sprawdz(w.kup(_wpis("plaszcz_z_zapinka"), j), "kupno płaszcza")
	sprawdz(w.kup(_wpis("korale_z_jarzebiny"), j), "kupno korali")
	var cena := w.cena(kora, j)
	sprawdz(cena == pelna - 75 - 85, "cena ze składnikami %d" % cena)
	var zloto := w.zloto
	sprawdz(w.kup(kora, j), "złożenie")
	sprawdz(w.zloto == zloto - cena, "zapłacono %d" % (zloto - w.zloto))
	sprawdz(j.przedmioty.size() == 1 and j.przedmioty[0].wpis.id == "kora_debowa", "składniki zniknęły")
	# Mityczny ze złożonego.
	sprawdz(w.cena(_wpis("serce_debu"), j) == 520 - 290, "mityczny liczy złożony składnik")

func test_unikalny_raz_na_postac() -> void:
	var w := Wyprawa.new(4)
	w.zloto = 5000
	var j := w.druzyna[0]
	sprawdz(w.kup(_wpis("pioro_raroga"), j), "pierwszy unikalny")
	sprawdz(w.moze_kupic(_wpis("pioro_raroga"), j) == "Już posiada", "drugi tego samego")

func test_oferta_wg_pokoju() -> void:
	var w := Wyprawa.new(4)
	var ids := w.oferta_sklepu().map(func(p: Dictionary) -> String: return p.id)
	sprawdz(not ids.has("serce_debu") and not ids.has("topor_peruna"), "mityczne w pierwszym sklepie")
	w.pokoj = 6
	ids = w.oferta_sklepu().map(func(p: Dictionary) -> String: return p.id)
	sprawdz(ids.has("serce_debu") and ids.has("topor_peruna"), "mityczne w pokoju 6")

# ------------------------------------------------------------- wpływ

## Statystyki postaci z przedmiotem i bez niego.
func _roznica_statow(wpis: Dictionary) -> bool:
	var a := Jednostka.new(1)
	var b := Jednostka.new(1)
	b.dodaj_przedmiot(_wersja(wpis, false))
	for k in Staty.klucze():
		if a.stat(k) != b.stat(k):
			return true
	return false

func test_kazdy_przedmiot_ma_wplyw() -> void:
	for w in _wpisy():
		var id: String = w.id
		var wplyw := false
		if not w.get("staty", {}).is_empty():
			var r := _roznica_statow(w)
			sprawdz(r, id + ": staty bez wpływu")
			wplyw = wplyw or r
		if w.typ != "pasywny":
			var r := _uzycie_zmienia_stan(w)
			sprawdz(r, id + ": użycie niczego nie zmienia")
			wplyw = wplyw or r
		elif w.has("skrypt"):
			var z := _miara_biernej(w, true)
			var bez := _miara_biernej(w, false)
			sprawdz(not is_nan(z), id + ": brak scenariusza dla " + String(w.skrypt).get_file())
			sprawdz(is_nan(z) or z != bez, "%s: bierna bez wpływu (%s → %s)" % [id, str(bez), str(z)])
			wplyw = wplyw or (not is_nan(z) and z != bez)
		sprawdz(wplyw, id + ": brak jakiegokolwiek wpływu")

## Stan wszystkich postaci jako tekst.
func _zdjecie(b: Bitwa) -> String:
	var t := ""
	for j in b.wszyscy():
		var st: Array = j.stany.keys()
		st.sort()
		var odn := 0
		for v in j.odnowienia.values():
			odn += int(v)
		t += "%d:%d/%d/%d/%s/%d|" % [j.id, roundi(j.hp), roundi(j.sk), roundi(j.oslona), ",".join(st), odn]
	return t

## Pole bitwy do testu użycia: drużyna ranna, bez skupienia, z odnowieniami
## i Ciszą, Strażniczka poległa.
func _pole_uzycia() -> Bitwa:
	var b := walka(13)
	for j in b.bohaterowie:
		j.hp = roundf(j.stat("zycie") * 0.4)
		j.sk = 0
		j.odnowienia = {1: 3, 2: 3, 3: 3, 4: 3, 5: 3}
		j.stany = {"cisza": 1}
	jednostka(b, 4).hp = 0
	jednostka(b, 4).stany.clear()
	return b

func _uzycie_zmienia_stan(wpis: Dictionary) -> bool:
	var b := _pole_uzycia()
	var j := jednostka(b, 1)
	j.dodaj_przedmiot(wpis)
	var przed := _zdjecie(b)
	if b.mozna_uzyc(j, 0) != "":
		bledy.append("%s: nie można użyć (%s)" % [wpis.id, b.mozna_uzyc(j, 0)])
		return false
	b.uzyj_przedmiotu(j, 0)
	return _zdjecie(b) != przed

func test_aktywne_licza_odnowienie() -> void:
	for w in _wpisy():
		if w.typ != "aktywny":
			continue
		var b := _pole_uzycia()
		var j := jednostka(b, 1)
		j.dodaj_przedmiot(w)
		b.uzyj_przedmiotu(j, 0)
		var odn := int(w.odnowienie)
		sprawdz(j.przedmioty[0].odnowienie == odn, "%s: odnowienie %d" % [w.id, j.przedmioty[0].odnowienie])
		sprawdz(b.mozna_uzyc(j, 0).begins_with("Odnowienie"), w.id + ": użycie w odnowieniu")
		sprawdz(b.uzyj_przedmiotu(j, 0) == "" and j.przedmioty[0].odnowienie == odn, w.id + ": drugie użycie przeszło")
		for k in range(odn):
			sprawdz(b.mozna_uzyc(j, 0) != "", "%s: gotowy po %d turach" % [w.id, k])
			b._start_tury(j)
		sprawdz(b.mozna_uzyc(j, 0) == "", "%s: niegotowy po %d turach: %s" % [w.id, odn, b.mozna_uzyc(j, 0)])

func test_zuzywalne_licza_ladunki_i_lacza_sie() -> void:
	for w in _wpisy():
		if w.typ != "zuzywalny":
			continue
		var wy := Wyprawa.new(5)
		wy.zloto = 1000
		var j := wy.druzyna[0]
		wy.kup(w, j)
		wy.kup(w, j)
		var lad := int(w.ladunki)
		sprawdz(j.przedmioty.size() == 1, "%s: zajmuje %d miejsc" % [w.id, j.przedmioty.size()])
		sprawdz(j.przedmioty[0].ladunki == 2 * lad, "%s: ładunki %d" % [w.id, j.przedmioty[0].ladunki])
		var b := _pole_uzycia()
		var sz := jednostka(b, 1)
		sz.przedmioty.clear()
		var p := sz.dodaj_przedmiot(w)
		p.ladunki = 2
		b.uzyj_przedmiotu(sz, 0)
		sprawdz(sz.przedmioty.size() == 1 and sz.przedmioty[0].ladunki == 1, w.id + ": ładunek nie ubył")
		if b.mozna_uzyc(sz, 0) == "":
			b.uzyj_przedmiotu(sz, 0)
			sprawdz(sz.przedmioty.is_empty(), w.id + ": pusty nie znika")

func test_cel_przedmiotu() -> void:
	var b := walka(5)
	var sz := jednostka(b, 1)
	var st := jednostka(b, 4)
	var le := jednostka(b, 5)
	# Na wroga: sojusznik nie jest celem.
	sz.dodaj_przedmiot(_wpis("garsc_popiolu"))
	sprawdz(b.uzyj_przedmiotu(sz, 0, st) == "", "popiół na sojusznika")
	sprawdz(not b.cele_przedmiotu(sz, 0).has(st) and b.cele_przedmiotu(sz, 0).has(le), "cele wroga")
	b.uzyj_przedmiotu(sz, 0, le)
	sprawdz(le.stany.has("slepota"), "Ślepota na wrogu")
	# Na sojusznika: leczy wskazanego, nie nosiciela.
	sz.przedmioty.clear()
	sz.dodaj_przedmiot(_wpis("leszczynowa_rozdzka"))
	st.hp = 40
	sz.hp = 40
	sprawdz(b.uzyj_przedmiotu(sz, 0, le) == "", "różdżka na wroga")
	b.uzyj_przedmiotu(sz, 0, st)
	sprawdz(st.hp > 40 and sz.hp == 40, "leczy wskazanego sojusznika")
	# Żywa woda: tylko polegli.
	sz.przedmioty.clear()
	sz.dodaj_przedmiot(_wpis("zywa_woda"))
	sprawdz(b.mozna_uzyc(sz, 0) == "Brak celu", "żywa woda bez poległych")
	st.hp = 0
	b.uzyj_przedmiotu(sz, 0, st)
	sprawdz(st.zyje() and sz.przedmioty.is_empty(), "wskrzeszenie")

func test_przedmiot_obrazen_konczy_walke() -> void:
	var b := walka(5)
	var gu := jednostka(b, 2)
	for p in b.potwory:
		p.hp = 0
	var ostatni := jednostka(b, 7)
	ostatni.hp = 5
	gu.dodaj_przedmiot(_wpis("krzesiwo_swarozyca"))
	gu.dodaj_przedmiot(_wpis("sakwa_skarbnika"))
	b.uzyj_przedmiotu(gu, 0, ostatni)
	sprawdz(b.wynik() == "wygrana", "wynik po krzesiwie")
	sprawdz(b.lup == 20, "łup po wygranej z przedmiotu: %d" % b.lup)

func test_lup_trafia_do_wyprawy() -> void:
	var w := Wyprawa.new(6)
	w.druzyna[0].dodaj_przedmiot(_wpis("pioro_raroga"))
	var b := w.nowa_walka()
	b._emituj("walka_koniec", {"wygrana": true})
	b._emituj("walka_koniec", {"wygrana": true})
	var bez := w.zloto_za_walke()
	sprawdz(w.po_wygranej() == bez + 30, "złoto z Pióra Raroga liczone raz")

# ----------------------------------------------------- bierne zdolności

## Wynik scenariusza dla biernej zdolności przedmiotu (ze skryptem lub bez).
func _miara_biernej(wpis: Dictionary, ze_skryptem: bool) -> float:
	var b := walka(21)
	var sz := jednostka(b, 1)
	var gu := jednostka(b, 2)
	var ba := jednostka(b, 3)
	var st := jednostka(b, 4)
	var le := jednostka(b, 5)
	var zm := jednostka(b, 8)
	for j in b.wszyscy():
		j.baza.zycie = 5000
		j.hp = 5000
		j.baza.kryt = 0
		j.baza.unik = 0
		j.baza.opor = 0
	var w := _wersja(wpis, ze_skryptem)
	match String(wpis.skrypt).get_file():
		"kora.gd":
			st.dodaj_przedmiot(w)
			for k in range(3):
				b.rozegraj_auto(le, 1, st, "bad", "unik")
				le.odnowienia.clear()
			return st.stat("pancerz")
		"kozuch.gd":
			st.dodaj_przedmiot(w)
			b.rozegraj_auto(le, 1, st, "perfect", "unik")
			return le.hp
		"wilcza_skora.gd":
			st.dodaj_przedmiot(w)
			b.rozegraj_auto(le, 1, st, "perfect", "unik")
			return st.oslona
		"oponcza.gd":
			st.dodaj_przedmiot(w)
			st.stany = {"cisza": 1}
			return st.stat("hart") + st.stat("pancerz")
		"zwierciadlo_wrozki.gd":
			gu.dodaj_przedmiot(w)
			gu.baza.kryt = 100
			gu.sk = 0
			b.rozegraj_auto(gu, 1, le, "perfect")
			return gu.sk
		"ksiezycowy_sierp.gd":
			gu.dodaj_przedmiot(w)
			gu.baza.kryt = 0
			le.hp = 1000
			return b.rozegraj_auto(gu, 1, le, "perfect").kryty
		"strzalka_piorunowa.gd":
			gu.dodaj_przedmiot(w)
			b.rozegraj_auto(gu, 4, le, "perfect")
			return 1.0 if le.stany.has("rozbicie") else 0.0
		"kiel_strzygi.gd":
			gu.dodaj_przedmiot(w)
			le.hp = 1
			gu.hp = 100
			b.rozegraj_auto(gu, 1, le, "perfect")
			return gu.hp
		"zadlo.gd":
			ba.dodaj_przedmiot(w)
			ba.baza.kryt = 100
			var sasiad: Jednostka = b.sasiedzi(le)[0]
			b.rozegraj_auto(ba, 1, le, "perfect")
			return sasiad.hp
		"swieca.gd":
			gu.dodaj_przedmiot(w)
			gu.sk = 9
			return b.rozegraj_auto(gu, 3, le, "perfect").obrazenia
		"kadziel.gd":
			gu.dodaj_przedmiot(w)
			gu.odnowienia = {3: 2, 4: 2}
			b.rozegraj_auto(gu, 1, le, "perfect")
			return gu.odnowienia[3] + gu.odnowienia[4]
		"lapcie.gd":
			gu.dodaj_przedmiot(w)
			b.rozpocznij()
			return 1.0 if gu.stany.has("impet") else 0.0
		"gesle.gd":
			gu.dodaj_przedmiot(w)
			b.rozegraj_auto(gu, 1, le, "perfect")
			return gu.oslona
		"fujarka.gd":
			gu.dodaj_przedmiot(w)
			gu.seria = 4
			b.rozegraj_auto(gu, 1, le, "good")
			return gu.seria
		"kolatka.gd":
			st.dodaj_przedmiot(w)
			st.sk = 0
			b.rozegraj_auto(le, 1, st, "perfect", "unik")
			return st.sk
		"wieniec.gd":
			st.dodaj_przedmiot(w)
			sz.hp = 100
			st.sk = 9
			b.rozegraj_auto(st, 5, le, "perfect")
			return sz.hp
		"czara.gd":
			sz.dodaj_przedmiot(w)
			gu.hp = 100
			b.nowa_runda()
			return gu.oslona
		"torba.gd":
			sz.dodaj_przedmiot(w)
			sz.dodaj_przedmiot(_wpis("garsc_popiolu"))
			sz.hp = 100
			sz.sk = 0
			b.uzyj_przedmiotu(sz, 1, le)
			return sz.hp + sz.sk * 1000.0
		"lup.gd":
			gu.dodaj_przedmiot(w)
			le.hp = 1
			b.rozegraj_auto(gu, 1, le, "perfect")
			b._emituj("walka_koniec", {"wygrana": true})
			return b.lup
		"serce_debu.gd":
			st.dodaj_przedmiot(w)
			b.rozpocznij()
			st.hp = 10
			b.zran(st, 99999, le)
			return st.hp + st.oslona
		"kostur.gd":
			gu.dodaj_przedmiot(w)
			var suma := 0.0
			for k in range(3):
				gu.odnowienia.clear()
				gu.sk = 9
				suma += b.rozegraj_auto(gu, 1, le, "perfect").obrazenia
			return suma
		"luk.gd":
			gu.dodaj_przedmiot(w)
			gu.baza.kryt = 100
			b.rozegraj_auto(gu, 1, le, "perfect")
			return gu.stat("sila_kryt")
		"struna.gd":
			gu.dodaj_przedmiot(w)
			b.rozegraj_auto(gu, 1, le, "perfect")
			return sz.oslona + st.oslona + sz.sk
		"zapaska.gd":
			sz.dodaj_przedmiot(w)
			for j in b.bohaterowie:
				j.hp = 100
			b.nowa_runda()
			var hp := 0.0
			for j in b.bohaterowie:
				hp += j.hp
			return hp
	return NAN
