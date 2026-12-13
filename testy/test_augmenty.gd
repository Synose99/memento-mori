extends "res://testy/przypadek.gd"
## Dowód, że każdy augment działa: dla każdego wpisu z dane/augmenty.json
## istnieje scenariusz, który rozgrywa się dwa razy z tym samym ziarnem,
## bez augmentu i z nim. Miara rośnie, gdy drużynie idzie lepiej, więc
## wynik z augmentem musi być wyższy. Nowy augment bez scenariusza oblewa test.

const ATLASY := ["dary", "atrybuty", "przedmioty", "szeptucha", "guslarz", "bartnik", "strazniczka",
	"augmenty_1", "augmenty_2", "augmenty_3", "augmenty_4", "augmenty_5", "augmenty_6", "augmenty_7"]

var b: Bitwa
var sz: Jednostka   # Szeptucha, pole 0
var gu: Jednostka   # Guślarz, pole 1
var st: Jednostka   # Strażniczka, pole 2
var ba: Jednostka   # Bartnik, pole 3
var po: Jednostka   # Południca, pole 0
var zm: Jednostka   # Zmora, pole 1
var wo: Jednostka   # Wodnik, pole 2
var le: Jednostka   # Leszy, pole 3

func _przygotuj(ziarno := 13) -> void:
	b = walka(ziarno)
	sz = jednostka(b, 1); gu = jednostka(b, 2); ba = jednostka(b, 3); st = jednostka(b, 4)
	le = jednostka(b, 5); wo = jednostka(b, 6); po = jednostka(b, 7); zm = jednostka(b, 8)
	for j in b.wszyscy():
		j.baza.zycie = 9999
		j.hp = 9999

func _ubytek(lista: Array) -> float:
	var s := 0.0
	for j in lista:
		s += 9999.0 - j.hp
	return s

func _ma(j: Jednostka, stan: String) -> float:
	return 1.0 if j.stany.has(stan) else 0.0

func _bez_oporu() -> void:
	for j in b.wszyscy():
		j.baza.opor = 0

## Rozgrywa scenariusz augmentu. z: czy właściciel ma augment.
## Zwraca miarę, która rośnie, gdy drużynie idzie lepiej.
func _miara(id: String, z: bool) -> float:
	_przygotuj()
	var wpis: Dictionary = Katalog.augmenty[id]
	var wlasciciel: Jednostka = {1: sz, 2: gu, 3: ba, 4: st}.get(int(wpis.get("dla", 0)), gu)
	match id:
		"czolo_szyku", "kora_brzozy", "zywa_woda", "odczynianie_uroku", "woda_pamieta_twarz":
			wlasciciel = {"czolo_szyku": ba}.get(id, sz)
		"nadmiar_ziela":
			wlasciciel = st
	if z:
		wlasciciel.dodaj_augment(wpis)
	match id:
		# --- Szeptucha
		"rozsiew_paproci":
			_bez_oporu()
			b.rozegraj_auto(sz, 1, wo)
			return _ubytek([zm, le]) + 1000.0 * (_ma(zm, "cisza") + _ma(le, "cisza"))
		"szew_dla_sasiada":
			sz.hp = 100; gu.hp = 100
			b.rozegraj_auto(sz, 3, le)
			return gu.hp
		"makowe_pole":
			_bez_oporu()
			b.rozegraj_auto(sz, 2, wo)
			return _ma(zm, "sen") + _ma(le, "sen")
		"parzaca_pokrzywa", "zaduszny_ogien", "przeprawa_przez_ogien":
			var kto: Jednostka = {"parzaca_pokrzywa": sz, "zaduszny_ogien": gu}.get(id, st)
			var nr: int = {"parzaca_pokrzywa": 4, "zaduszny_ogien": 1}.get(id, 4)
			b.rozegraj_auto(kto, nr, le)
			var po_czarze := le.hp
			b._start_tury(le)
			return po_czarze - le.hp
		"rosa_dla_wszystkich":
			b.rozegraj_auto(sz, 5, le)
			return gu.oslona
		"zielnik_pelni":
			gu.hp = 100
			var suma := 0.0
			for k in range(3):
				sz.odnowienia.clear()
				suma += b.rozegraj_auto(sz, 1, le).obrazenia
			return gu.hp + suma
		# --- Guślarz
		"kruki_do_pary", "dwie_dusze":
			b.rozegraj_auto(gu, 3 if id == "kruki_do_pary" else 1, le)
			return _ubytek([po, zm, wo])
		"latarnia_z_kosci":
			le.baza.zycie = 1000; le.hp = 150; gu.sk = 3
			b.rozegraj_auto(gu, 5, le)
			return 100.0 * gu.sk - le.hp
		"kondukt_widm":
			b.rozegraj_auto(gu, 2, le)
			return sz.oslona + ba.oslona + st.oslona
		"cien_za_cien":
			_bez_oporu()
			le.stany.wiezy = 2
			var a := b.rozegraj_auto(gu, 4, le)
			return a.obrazenia + 1000.0 * _ma(le, "paraliz")
		"ostatnie_slowo":
			le.stany = {"cisza": 1, "wiezy": 2}
			return b.rozegraj_auto(gu, 1, le).obrazenia
		# --- Bartnik
		"znak_wywiadowczyn":
			b.rozegraj_auto(ba, 1, wo)
			return b.rozegraj_auto(gu, 1, wo).obrazenia
		"wosk_na_dwoje":
			b.rozegraj_auto(ba, 2, le)
			return st.oslona
		"lepki_roj":
			_bez_oporu()
			b.rozegraj_auto(ba, 3, wo)
			return _ma(zm, "wiezy") + _ma(le, "wiezy")
		"dym_nad_laka":
			_bez_oporu()
			b.rozegraj_auto(ba, 4, wo)
			return _ubytek([le]) + 1000.0 * _ma(le, "strach")
		"dlug_z_procentem":
			ba.hp = 3000
			return b.rozegraj_auto(ba, 5, le).obrazenia
		"krolowa_roju":
			b.rozegraj_auto(le, 1, ba, "perfect", "obrona_3")
			var przed := _ubytek(b.potwory)
			b.rozegraj_auto(ba, 1, le)
			return _ubytek(b.potwory) - przed
		# --- Strażniczka
		"rozzarzone_pekniecie", "grad_po_gradzie":
			if id == "grad_po_gradzie":
				gu.seria = 3
				b.rozegraj_auto(gu, 1, wo)
			else:
				b.rozegraj_auto(st, 1, wo)
			return _ubytek([zm, le])
		"naczynia_na_cudzy_zar":
			le.oslona = 30
			b.rozegraj_auto(st, 3, le)
			return st.oslona
		"ognisko_domowe":
			st.hp = 100; gu.hp = 100; ba.hp = 100
			b.rozegraj_auto(st, 5, le)
			return gu.hp + ba.hp
		"opiekunka_pieca":
			sz.baza.unik = 0
			b.rozegraj_auto(zm, 1, sz, "bad", "unik")
			return sz.hp
		"serce_pieca":
			st.oslona = 50; st.baza.unik = 0
			b.rozegraj_auto(le, 1, st, "miss", "unik")
			var przed := le.hp
			b.rozegraj_auto(st, 1, le)
			return przed - le.hp
		# --- Ogólne
		"pierwsza_kropla":
			var suma := 0.0
			for k in range(30):
				suma += b.rozegraj_auto(gu, 1, le).obrazenia
			return suma
		"dlugi_oddech":
			b.rozegraj_auto(gu, 1, le)
			return gu.oslona
		"ramie_w_ramie":
			return b.rozegraj_auto(gu, 1, le).obrazenia
		"skok_przez_ognisko":
			b.nowa_runda()
			b._start_tury(gu)
			return b.rozegraj_auto(gu, 1, le).obrazenia + gu.stat("szybkosc")
		"kora_brzozy":
			sz.baza.zycie = 112; sz.hp = 112; sz.baza.unik = 0
			b.rozegraj_auto(le, 1, sz, "miss", "unik")
			return sz.hp + sz.oslona
		"stypa":
			le.hp = 1; gu.sk = 2; gu.odnowienia = {2: 3}
			b.rozegraj_auto(gu, 1, le)
			return gu.sk - gu.odnowienia[2]
		"woda_pamieta_twarz":
			b.rozegraj_auto(le, 1, sz, "perfect", "unik")
			return 9999.0 - le.hp
		"echo_kurhanu":
			var suma := 0.0
			for k in range(3):
				suma += b.rozegraj_auto(gu, 1, le).obrazenia
			return suma
		"czolo_szyku":
			ba.baza.unik = 0
			b.rozegraj_auto(le, 1, ba, "miss", "unik")
			return ba.hp + ba.stat("groza")
		"nadmiar_ziela":
			b.rozegraj_auto(st, 5, le)
			return st.oslona
		"babie_lato":
			_bez_oporu()
			b.rozegraj_auto(gu, 4, le)
			return float(le.stany.get("wiezy", 0))
		"kolowrotek":
			b.rozegraj_auto(gu, 2, le)
			return gu.sk * 10.0 - gu.odnowienia.get(2, 0)
		"odczynianie_uroku":
			_bez_oporu(); sz.baza.unik = 0
			b.rozegraj_auto(zm, 1, sz, "miss", "unik")
			b._start_tury(zm)
			return _ma(zm, "cisza") - _ma(sz, "cisza")
		"zywa_woda":
			sz.baza.zycie = 112; sz.hp = 1; sz.baza.unik = 0
			b.rozegraj_auto(le, 1, sz, "miss", "unik")
			return sz.hp
	return NAN

func test_kazdy_augment_zmienia_wynik() -> void:
	Katalog.wczytaj()
	for id in Katalog.augmenty:
		var bez := _miara(id, false)
		var z := _miara(id, true)
		sprawdz(not is_nan(bez), "brak scenariusza dla " + id)
		sprawdz(is_nan(bez) or z > bez, "%s bez wpływu albo szkodzi (%s → %s)" % [id, str(bez), str(z)])

func test_wpisy_sa_kompletne() -> void:
	Katalog.wczytaj()
	sprawdz(Katalog.augmenty.size() >= 36, "za mało augmentów: %d" % Katalog.augmenty.size())
	var rzadkosci := {}
	for id in Katalog.augmenty:
		var a: Dictionary = Katalog.augmenty[id]
		for pole in ["nazwa", "opis", "rzadkosc", "dla", "czary", "skrypt", "ikona"]:
			sprawdz(a.has(pole), "%s: brak pola %s" % [id, pole])
		sprawdz(a.rzadkosc in ["srebrny", "zloty", "pryzmatyczny"], id + ": rzadkość " + str(a.rzadkosc))
		rzadkosci[a.rzadkosc] = true
		var dla := int(a.dla)
		sprawdz(dla >= 0 and dla <= 4, id + ": dla")
		for c in a.czary:
			sprawdz(Katalog.czary.has(c), id + ": nie ma czaru " + str(c))
			if Katalog.czary.has(c):
				sprawdz(int(Katalog.czary[c].kto) == dla, id + ": czar " + str(c) + " nie należy do bohatera")
		sprawdz(ResourceLoader.exists(a.skrypt), id + ": brak skryptu")
		var e := Katalog.utworz_efekt(a, "augment")
		sprawdz(e.get_script() != null and e.get_script().resource_path == a.skrypt, id + ": skrypt się nie wczytał")
		var ik: PackedStringArray = String(a.ikona).split(".")
		sprawdz(ik.size() == 2 and ik[0] in ATLASY and ik[1].is_valid_int(), id + ": ikona " + str(a.ikona))
		for k in a.get("staty", {}):
			sprawdz(Staty.istnieje(k), id + ": nieznana statystyka " + k)
		if a.has("wariant"):
			var w: Dictionary = a.wariant
			if w.has("pigment"):
				sprawdz(Color.html_is_valid(String(w.pigment)), id + ": pigment")
			if w.has("skala"):
				sprawdz(float(w.skala) >= 0.5 and float(w.skala) <= 2.0, id + ": skala")
	sprawdz(rzadkosci.size() == 3, "brakuje którejś rzadkości")

func test_wariant_wygladu_trafia_do_czaru() -> void:
	_przygotuj()
	sz.dodaj_augment(Katalog.augmenty["rozsiew_paproci"])
	var a := b.start_czaru(sz, 1, wo)
	sprawdz(a.wariant.get("pigment") is Color, "pigment jako Color")
	sprawdz(a.wariant.get("echo", false), "echo")
	sprawdz("rozsiew_paproci" in a.wariant.get("augmenty", []), "lista augmentów w wariancie")
	var inny := b.start_czaru(sz, 3, wo)
	sprawdz(inny.wariant.is_empty(), "czar spoza augmentu bez wariantu")
	# Wariant warunkowy: Cień za cień tylko na spętanym celu.
	gu.dodaj_augment(Katalog.augmenty["cien_za_cien"])
	sprawdz(b.start_czaru(gu, 4, le).wariant.is_empty(), "Cień za cień bez Więzów")
	le.stany.wiezy = 2
	sprawdz(b.start_czaru(gu, 4, le).wariant.get("nazwa", "") == "Cień za cień", "Cień za cień na Więzach")

func test_rana_tyka_i_wygasa() -> void:
	_przygotuj()
	b.nadaj_rane(le, gu, "zar", 10, 2)
	var hp := le.hp
	b._start_tury(le)
	sprawdz(le.hp == hp - 10, "pierwsze tyknięcie")
	b._starzej(le, false)
	b._start_tury(le)
	b._starzej(le, false)
	sprawdz(le.hp == hp - 20, "drugie tyknięcie")
	b._start_tury(le)
	sprawdz(le.hp == hp - 20 and not le.rany.has("zar"), "rana wygasa po 2 turach")

func test_oferta_jednej_rzadkosci() -> void:
	for pokoj in [1, 3, 5, 7, 9]:
		for ziarno in range(1, 15):
			var w := Wyprawa.new(ziarno)
			w.pokoj = pokoj
			var o := w.oferta_augmentow()
			sprawdz(o.size() == 3, "trzy karty")
			var rz := {}
			var ids := {}
			for a in o:
				rz[a.rzadkosc] = true
				ids[a.id] = true
			sprawdz(rz.size() == 1, "pokój %d: różne rzadkości %s" % [pokoj, str(rz.keys())])
			sprawdz(ids.size() == 3, "powtórzona karta")
			if pokoj < 3:
				sprawdz(rz.has("srebrny"), "pokój %d: tylko srebrne" % pokoj)
			if pokoj >= 6:
				sprawdz(not rz.has("srebrny"), "pokój %d: bez srebrnych" % pokoj)

func test_wybrany_augment_nie_wraca() -> void:
	var w := Wyprawa.new(3)
	w.pokoj = 1
	var pierwszy: Dictionary = w.oferta_augmentow()[0]
	w.wez_augment(pierwszy, w.druzyna[0])
	for k in range(40):
		for a in w.oferta_augmentow():
			sprawdz(a.id != pierwszy.id, "wybrany augment wrócił do oferty")

func test_wlasne_ikony_augmentow_t155() -> void:
	Katalog.wczytaj()
	var przypisania := {}
	var arkusze := {}
	for id in Katalog.augmenty:
		var klucz := String(Katalog.augmenty[id].ikona)
		var ik := klucz.split(".")
		if ik.size() != 2 or not ik[0].begins_with("augmenty_") or not ik[1].is_valid_int():
			sprawdz(false, "Brak własnego pola T/155 dla " + id)
			continue
		var indeks := int(ik[1])
		var limit := 4 if ik[0] == "augmenty_7" else 6
		sprawdz(ik[0] in ATLASY and indeks >= 0 and indeks < limit, id + ": pole " + klucz)
		var lokalizacja := "%s.%d" % [ik[0], indeks]
		sprawdz(not przypisania.has(lokalizacja), id + ": powtórzone pole " + lokalizacja)
		przypisania[lokalizacja] = true
		if not arkusze.has(ik[0]):
			var sciezka := "res://zasoby/ikony/%s.webp" % ik[0]
			sprawdz(ResourceLoader.exists(sciezka), "Brak pliku " + sciezka)
			if ResourceLoader.exists(sciezka):
				var t := load(sciezka) as Texture2D
				sprawdz(t != null and t.get_size() == Vector2(768, 512), "Wymiary atlasu " + ik[0])
			arkusze[ik[0]] = true
	sprawdz(przypisania.size() == 40 and arkusze.size() == 7, "Niepełny zestaw T/155")
