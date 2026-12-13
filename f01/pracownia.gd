extends Control
## F2. Formularz trzyma osobny szkic. Dopiero decyzja „Rozegraj” przekazuje
## go grze. Ani lista wrogów, ani RNG wyprawy nie są modyfikowane w edytorze.
signal decyzja(cel: String)
const U := preload("res://skrypty/widok/oprawa.gd")
const Proba := preload("res://f01/proba_gry.gd")
const Model := preload("res://f01/bitwa_probna.gd")
const TEMPA := [0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
const OCENY := ["manual", "perfect", "good", "bad", "miss"]
const ZAKLADKI := ["Statystyki", "Stany i rany", "Przedmioty", "Augmenty"]

var szkic: Wyprawa
var model: Model
var autopilot := false
var id := 1
var tura := 1
var wybrany_czar := 0
var cel := 0
var petla := false
var _dzwieki: Node
var _arkusz: Panel
var _rzad: Control
var _dane: Control
var _tresc: Control
var _rozkaz: Control
var _start: OptionButton
var _status: Label
var _zakladka := 0
var _kat := 0
var _w_probie := false
var _warunki: Control
var _liczby := {}
var _info := ""

func otworz(wzor: Wyprawa, trwa_walka: bool, w_probie: bool, audio: Node, pomiar: String, si: bool) -> void:
	_dzwieki = audio
	_w_probie = w_probie
	autopilot = si and w_probie
	theme = Styl.motyw()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	U.zaslona(self, 0.81)
	_arkusz = U.panel(self, Rect2(55, 31, 1490, 838))
	_arkusz.name = "Arkusz"
	szkic = Proba.projekt(wzor.pokoj if wzor else 1, wzor, trwa_walka)
	model = szkic.bitwa
	if trwa_walka and wzor.bitwa.aktywny != null and wzor.bitwa.aktywny.zyje():
		id = wzor.bitwa.aktywny.id
		tura = id
	if w_probie and wzor.bitwa is Model:
		var b := wzor.bitwa as Model
		if b.powtarzaj_id != 0:
			tura = b.powtarzaj_id
			petla = true
		if b.wymuszone.has(b.osoba(tura)):
			var z: Dictionary = b.wymuszone[b.osoba(tura)]
			wybrany_czar = z.nr
			cel = z.cel.id
	U.napis(_arkusz, Rect2(32, 16, 425, 52), "Pracownia walki", 35, Styl.PAPIER, Styl.czcionka())
	U.podpis(_arkusz, Rect2(318, 29, 175, 32), "F2  ·  Próba", 13, Styl.SZALWIA)
	U.napis(_arkusz, Rect2(515, 26, 645, 36), "Osobna wyprawa. Zmiany zadziałają po rozpoczęciu próby.", 16, Styl.KURZ)
	U.przycisk(_arkusz, Rect2(1193, 22, 193, 40), "Ustawienia bazowe", _resetuj, 16)
	U.ikona(_arkusz, Rect2(1414, 22, 44, 40), "close", "Zamknij · Esc / F2", _wybierz.bind("wznow"))
	_rzad = U.pole(_arkusz, Rect2(32, 84, 1428, 88))
	U.linia(_arkusz, Rect2(32, 185, 1426, 1))
	U.linia(_arkusz, Rect2(916, 203, 1, 521))
	_dane = U.pole(_arkusz, Rect2(32, 203, 857, 506))
	_warunki = U.pole(_arkusz, Rect2(943, 202, 517, 522))
	_status = U.napis(_arkusz, Rect2(36, 687, 859, 39), "", 16, Styl.SZALWIA)
	_info = pomiar.replace("\n", "    ·    ") if pomiar != "" else "Wybierz portret, ustaw parametry i rozegraj nową próbę."
	_status.tooltip_text = pomiar
	U.linia(_arkusz, Rect2(32, 737, 1426, 1))
	for i in range(4):
		U.przycisk(_arkusz, Rect2(32 + 139*i, 762, 129, 50), ["Wygrana", "Porażka", "Kram", "Dary"][i],
			_wybierz.bind(["wygrana", "przegrana", "sklep", "augment"][i]), 17)
	if w_probie:
		U.przycisk(_arkusz, Rect2(682, 762, 226, 50), "Zakończ próbę", _wybierz.bind("wyjdz"))
	U.przycisk(_arkusz, Rect2(932, 762, 184, 50), "Wznów" if w_probie else "Wróć", _wybierz.bind("wznow"))
	var graj := U.przycisk(_arkusz, Rect2(1134, 756, 325, 62), "Rozegraj próbę", _wybierz.bind("walka"), 23, true)
	graj.name = "Rozegraj"
	graj.icon = U.IKONY.svg("play", Styl.ZLOTO, 22)
	_rysuj()
	U.pokaz(_arkusz)

func _rysuj() -> void:
	_postacie()
	_osoba()
	_ustawienia()
	_komunikat(_info)

func _resetuj() -> void:
	var nr := szkic.pokoj
	szkic.zamknij()
	szkic = Proba.projekt(nr)
	model = szkic.bitwa
	id = 1
	tura = 1
	cel = 0
	wybrany_czar = 0
	autopilot = false
	petla = false
	_rysuj()

func _postacie() -> void:
	U.oproznij(_rzad)
	for j in model.wszyscy():
		var x := 176 * (j.id-1) + (18 if j.id > 4 else 0)
		var b := U.przycisk(_rzad, Rect2(x, 0, 169, 82), "", _wybierz_osobe.bind(j.id))
		b.name = "Osoba%d" % j.id
		var kolor := Styl.SZALWIA if j.bohater() else Styl.ZAR
		if j.id == id:
			b.add_theme_stylebox_override("normal", Styl.ramka(kolor.darkened(0.81), kolor, 2, 4))
		U.obraz(b, Rect2(6, 10, 61, 61), Styl.portret(j.id, 64), "kolo", "kregi.0" if j.bohater() else "kregi.3")
		U.napis(b, Rect2(71, 13, 97, 27), j.nazwa(), 16, kolor, Styl.czcionka())
		U.napis(b, Rect2(71, 43, 90, 23), "%d HP" % ceili(j.hp) if j.zyje() else "0 HP", 15)

func _wybierz_osobe(nr: int) -> void:
	id = nr
	_dzwieki.ui("karta")
	_postacie()
	_osoba()

func _osoba() -> void:
	U.oproznij(_dane)
	var j := model.osoba(id)
	U.napis(_dane, Rect2(0, 15, 175, 41), j.nazwa(), 26, Styl.PAPIER, Styl.czcionka())
	_liczby.clear()
	for i in 3:
		var k: String = ["hp", "sk", "oslona"][i]
		var x := 174 + i*148
		U.napis(_dane, Rect2(x, -5, 139, 24), ["Zdrowie", "Skupienie", "Osłona"][i], 15, Styl.KURZ)
		var max_v := float([j.stat("zycie"), j.stat("skupienie"), 9999][i])
		var s := _liczba(_dane, Rect2(x, 23, 130, 37), 0, max_v, j.get(k))
		_liczby[k] = s
		s.value_changed.connect(_zmien_pole.bind(k))
	U.przycisk(_dane, Rect2(627, 17, 108, 44), "Ulecz", _ulecz, 16)
	U.przycisk(_dane, Rect2(744, 17, 111, 44), "Oczyść", _oczysc, 16).tooltip_text = "Usuń wszystkie stany, rany i odnowienia."
	for i in range(ZAKLADKI.size()):
		var b := U.przycisk(_dane, Rect2(i * 216, 82, 206, 45), ZAKLADKI[i], _zmien_karte.bind(i), 17)
		if _zakladka == i:
			b.add_theme_stylebox_override("normal", Styl.przycisk_tlo(false))
	_tresc = U.pole(_dane, Rect2(0, 145, 858, 336))
	match _zakladka:
		0: _statystyki(j)
		1: _stany(j)
		_: _ekwipunek(j, _zakladka == 3)

func _zmien_karte(nr: int) -> void:
	_zakladka = nr
	_osoba()
	_komunikat(_info)

func _zmien_pole(ile: float, k: String) -> void:
	var j := model.osoba(id)
	var pola := {}
	if k in ["hp", "sk", "oslona"]:
		pola[k] = ile
	else:
		pola.staty = {}
		pola.staty[k] = ile
	var blad := model.ustaw(id, pola)
	if not blad.is_empty():
		_komunikat(blad, true)
		return
	for klucz in ["hp", "sk"]:
		var s: SpinBox = _liczby[klucz]
		s.max_value = j.stat("zycie" if klucz == "hp" else "skupienie")
		s.set_value_no_signal(j.get(klucz))
	if pola.has("staty"):
		_komunikat("%s   ·   %s: %s po premiach" % [j.nazwa(), Staty.nazwa(k), Staty.format(k, j.stat(k))])
	if k == "hp" or k == "zycie":
		_postacie()
		_plan_ataku()

func _ulecz() -> void:
	var j := model.osoba(id)
	model.ustaw(id, {"hp":j.stat("zycie"), "sk":j.stat("skupienie")})
	_rysuj()

func _oczysc() -> void:
	model.ustaw(id, {"oczysc":true, "odnow":true})
	_osoba()
	_komunikat("Usunięto stany, rany i odnowienia.")

func _statystyki(j: Jednostka) -> void:
	for i in range(Staty.KATEGORIE.size()):
		var b := U.przycisk(_tresc, Rect2(0, i*52, 187, 44), Staty.KATEGORIE[i], _kategoria.bind(i), 16)
		if i == _kat:
			b.add_theme_color_override("font_color", Styl.SZALWIA)
			b.add_theme_stylebox_override("normal", Styl.ramka(Color("#17302b"), Styl.SZALWIA, 1, 2))
	var n := 0
	for wpis in Staty.LISTA:
		if wpis[2] != Staty.KATEGORIE[_kat]:
			continue
		var k: String = wpis[0]
		var x := 215 + 327 * (n % 2)
		var y := 1 + 52 * floori(n / 2.0)
		var nazwa := U.napis(_tresc, Rect2(x, y, 193, 39), Staty.nazwa(k), 16)
		var s := _liczba(_tresc, Rect2(x+196, y, 111, 39), wpis[4], wpis[5], j.baza[k])
		s.name = k
		s.value_changed.connect(_zmien_pole.bind(k))
		nazwa.tooltip_text = "%s\nBaza: %s    ·    W grze: %s" % [wpis[7], Staty.format(k, j.baza[k]), Staty.format(k, j.stat(k))]
		nazwa.mouse_filter = Control.MOUSE_FILTER_STOP
		s.tooltip_text = nazwa.tooltip_text
		n += 1

func _kategoria(nr: int) -> void:
	_kat = nr
	_osoba()

func _stany(j: Jednostka) -> void:
	U.napis(_tresc, Rect2(0, 0, 51, 37), "Tury", 16)
	var tury := _liczba(_tresc, Rect2(51, 0, 90, 37), 1, 99, 2)
	U.napis(_tresc, Rect2(162, 0, 125, 37), "Obrażenia rany", 16)
	var rana := _liczba(_tresc, Rect2(291, 0, 97, 37), 1, 9999, 5)
	U.napis(_tresc, Rect2(412, 0, 66, 37), "Źródło", 16)
	var zrodlo := _lista(_tresc, Rect2(481, 0, 192, 37), _nazwy(model.wszyscy()), 4 if j.bohater() else 0)
	U.napis(_tresc, Rect2(686, 0, 170, 37), "Kliknij: dodaj / usuń", 15, Styl.KURZ)
	var i := 0
	for k: String in Katalog.stany:
		var d := Katalog.stan(k)
		var r := Rect2((i % 4)*216, 64 + floori(i/4.0)*62, 207, 53)
		var b := U.przycisk(_tresc, r, d.nazwa, _stan.bind(k, tury, rana, zrodlo), 15)
		b.tooltip_text = d.opis
		if j.stany.has(k):
			b.text += " · %d" % j.stany[k]
			b.add_theme_stylebox_override("normal", Styl.przycisk_tlo(false, true))
		i += 1

func _stan(k: String, tury: SpinBox, rana: SpinBox, zrodlo: OptionButton) -> void:
	var j := model.osoba(id)
	var ile := 0 if j.stany.has(k) else int(tury.value)
	var blad := model.stan(id, k, ile, rana.value, zrodlo.selected + 1)
	if not blad.is_empty():
		_komunikat(blad, true)
		return
	_komunikat(("Nadano: " if ile else "Usunięto: ") + str(Katalog.stan(k).nazwa))
	var parametry := [tury.value, rana.value, zrodlo.selected]
	_osoba()
	var i := 0
	for c in _tresc.get_children():
		if c is SpinBox:
			c.value = parametry[i]
			i += 1
		elif c is OptionButton:
			c.select(parametry[2])

func _ekwipunek(j: Jednostka, dar: bool) -> void:
	if dar and not j.bohater():
		U.tytul(_tresc, Rect2(0, 94, 850, 53), "Augmenty otrzymują bohaterowie.", 24)
		return
	var pozycje: Array = j.augmenty if dar else j.przedmioty
	U.napis(_tresc, Rect2(0, 0, 400, 29), "Wybierz, by dodać. Kliknij wyposażony, by zdjąć.", 16, Styl.KURZ)
	for i in range(pozycje.size()):
		var p: Dictionary = pozycje[i].dane if dar else pozycje[i].wpis
		var r := Rect2(438 + i*69, 0, 60, 60)
		var b := U.przycisk(_tresc, r, "", _zdejmij.bind(i, dar))
		b.tooltip_text = "Zdejmij: " + str(p.nazwa)
		U.obraz(b, Rect2(1,1,58,58), Styl.ikona_wpisu(p), "kolo" if dar else "kwadrat", "kregi.0" if dar else "ramy.4")
	var szukaj := LineEdit.new()
	szukaj.placeholder_text = "Szukaj po nazwie lub działaniu…"
	szukaj.clear_button_enabled = true
	_tresc.add_child(szukaj)
	szukaj.position = Vector2(0, 33)
	szukaj.size = Vector2(405, 35)
	var scroll := ScrollContainer.new()
	_tresc.add_child(scroll)
	scroll.position = Vector2(0, 82)
	scroll.size = Vector2(855, 244)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var lista := GridContainer.new()
	lista.columns = 3
	lista.add_theme_constant_override("h_separation", 7)
	lista.add_theme_constant_override("v_separation", 6)
	scroll.add_child(lista)
	var katalog := Katalog.augmenty if dar else Katalog.przedmioty
	for d: Dictionary in katalog.values():
		if int(d.get("dla", 0)) not in [0, id]:
			continue
		var przycisk := U.przycisk(lista, Rect2(), "", _dodaj.bind(d, dar, szukaj, scroll), 14)
		przycisk.custom_minimum_size = Vector2(271, 66)
		U.obraz(przycisk, Rect2(4, 5, 56, 56), Styl.ikona_wpisu(d), "kolo" if dar else "kwadrat", "kregi.0" if dar else "ramy.4")
		U.opis(przycisk, Rect2(65, 4, 198, 57), d.nazwa, 16, Styl.PAPIER)
		przycisk.tooltip_text = "%s\n%s" % [d.nazwa, str(d.opis).replace(". ", ".\n")]
		przycisk.set_meta("filtr", przycisk.tooltip_text.to_lower())
	szukaj.text_changed.connect(func(filtr: String) -> void:
		for b in lista.get_children():
			b.visible = filtr.is_empty() or filtr.to_lower() in str(b.get_meta("filtr"))
		scroll.scroll_vertical = 0)

func _dodaj(d: Dictionary, dar: bool, szukaj: LineEdit, scroll: ScrollContainer) -> void:
	var j := model.osoba(id)
	if dar and j.augmenty.size() >= 6:
		_komunikat("Zdejmij jeden z sześciu augmentów.", true)
		return
	var blad := model.dodaj(id, d.id, dar)
	if not blad.is_empty():
		_komunikat(blad, true)
		return
	if dar:
		_dzwieki.dar(d)
	else:
		_dzwieki.sprzet(d)
	_komunikat("%s   ·   %s" % [j.nazwa(), d.nazwa])
	var filtr := szukaj.text
	var rolka := scroll.scroll_vertical
	_osoba()
	for c in _tresc.get_children():
		if c is LineEdit:
			c.text = filtr
			c.text_changed.emit(filtr)
		if c is ScrollContainer:
			c.set_deferred("scroll_vertical", rolka)

func _zdejmij(i: int, dar: bool) -> void:
	var j := model.osoba(id)
	if dar:
		j.augmenty.remove_at(i)
	else:
		j.przedmioty.remove_at(i)
	model.ustaw(id, {})
	_postacie()
	_osoba()
	_dzwieki.ui("cofnij")

func _ustawienia() -> void:
	U.oproznij(_warunki)
	var p := _warunki
	U.napis(p, Rect2(0, 0, 127, 40), "Pokój", 17, Styl.KURZ)
	var nazwy := []
	for i in range(Wyprawa.POKOJE):
		nazwy.append("%02d    %s" % [i+1, Wyprawa.NAZWY_POKOI[i]])
	var pokoj := _lista(p, Rect2(132, 0, 383, 40), nazwy, szkic.pokoj - 1)
	pokoj.item_selected.connect(_zmien_pokoj)
	U.napis(p, Rect2(0, 52, 125, 40), "Pierwsza tura", 17, Styl.KURZ)
	_start = _lista(p, Rect2(132, 52, 198, 40), ["Według kolejki"] + _nazwy(model.wszyscy()), tura)
	_start.item_selected.connect(_zmien_ture)
	_opcja(Rect2(351, 52, 170, 40), "Powtarzaj", petla, func(x: bool) -> void: petla = x)
	_rozkaz = U.pole(p, Rect2(0, 104, 516, 44))
	_plan_ataku()
	U.linia(p, Rect2(0, 162, 515, 1))
	U.napis(p, Rect2(0, 178, 73, 40), "QTE", 17, Styl.KURZ)
	var tryb := _lista(p, Rect2(66, 178, 210, 40), ["Ręczne", "Auto · Perfect", "Auto · Good", "Auto · Bad", "Auto · Miss"], OCENY.find(model.ocena))
	tryb.item_selected.connect(func(i: int) -> void: model.ocena = OCENY[i])
	U.napis(p, Rect2(301, 178, 70, 40), "Tempo", 17, Styl.KURZ)
	var tempo := _lista(p, Rect2(375, 178, 140, 40), ["×0,25", "×0,50", "×0,75", "×1", "×1,25", "×1,5", "×2"], TEMPA.find(model.tempo))
	tempo.item_selected.connect(func(i: int) -> void: model.tempo = TEMPA[i])
	U.napis(p, Rect2(0, 230, 130, 40), "Złoto", 17, Styl.KURZ)
	_liczba(p, Rect2(66, 230, 139, 40), 0, 99999, szkic.zloto).value_changed.connect(func(v: float) -> void: szkic.zloto = int(v))
	U.napis(p, Rect2(224, 230, 161, 40), "Moc wroga  ×", 17, Styl.KURZ)
	_liczba(p, Rect2(375, 230, 140, 40), .25, 4, model.trudnosc, .01).value_changed.connect(func(v: float) -> void: model.trudnosc = v)
	U.linia(p, Rect2(0, 286, 515, 1))
	var nazwy_flag := ["Bohaterowie nie giną", "Potwory nie giną", "Darmowe czary", "Bez odnowień czarów", "Pokaż pomiary"]
	var flagi := ["niesmiertelni_bohaterowie", "niesmiertelne_potwory", "darmowe", "bez_odnowien", "pomiary"]
	for i in range(flagi.size()):
		var k: String = flagi[i]
		_opcja(Rect2(i%2 * 258, 301 + 42*floori(i/2.0), 258, 40), nazwy_flag[i], model.get(k), func(x: bool) -> void: model.set(k, x))
	_opcja(Rect2(258, 385, 258, 40), "Autopilot decyzji", autopilot, func(x: bool) -> void: autopilot = x)
	U.opis(p, Rect2(4, 433, 508, 77), "Autopilot wybiera akcje. Tryb QTE określa, kto wykonuje gesty. Powtarzanie wstawia wybraną postać na początek każdej kolejnej tury.", 15)

func _zmien_pokoj(i: int) -> void:
	var nowy := Proba.projekt(i+1, szkic)
	szkic.zamknij()
	szkic = nowy
	model = szkic.bitwa
	_rysuj()
	_komunikat("Nowy pokój: zachowano drużynę. Przeciwnicy i stany zostały odnowione.")

func _zmien_ture(i: int) -> void:
	tura = i
	wybrany_czar = 0
	cel = 0
	_plan_ataku()
	if tura:
		_wybierz_osobe(tura)

func _plan_ataku() -> void:
	U.oproznij(_rozkaz)
	if tura == 0 or tura <= 4:
		U.napis(_rozkaz, Rect2(0, 0, 516, 39), "Wybierz turę potwora, by wymusić jego czar i cel.", 16, Styl.KURZ)
		return
	var j := model.osoba(tura)
	var cele := model.cele(j)
	if cele.is_empty():
		U.napis(_rozkaz, Rect2(0, 0, 516, 39), "Brak żywego celu.", 16, Styl.ZAR)
		return
	var czary := ["Decyzja potwora"]
	for c: Dictionary in model.czary(j):
		czary.append("%d · %s" % [c.nr, c.nazwa])
	var wybor := _lista(_rozkaz, Rect2(0, 0, 296, 40), czary, wybrany_czar)
	var indeks := maxi(0, cele.find(model.osoba(cel)))
	cel = cele[indeks].id
	var wskaz := _lista(_rozkaz, Rect2(307, 0, 208, 40), _nazwy(cele), indeks)
	wskaz.disabled = wybrany_czar == 0
	wskaz.item_selected.connect(func(i: int) -> void: cel = cele[i].id)
	wybor.item_selected.connect(func(i: int) -> void:
		wybrany_czar = i
		wskaz.disabled = i == 0)

func _opcja(r: Rect2, tekst: String, co: bool, akcja: Callable) -> void:
	var b := CheckBox.new()
	b.text = tekst
	b.button_pressed = co
	b.toggled.connect(akcja)
	_warunki.add_child(b)
	b.position = r.position
	b.size = r.size
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _liczba(p: Control, r: Rect2, od: float, do_: float, ile: float, krok := 1.0) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = od
	s.max_value = do_
	s.step = krok
	s.value = ile
	s.get_line_edit().select_all_on_focus = true
	p.add_child(s)
	s.position = r.position
	s.size = r.size
	return s

func _lista(p: Control, r: Rect2, lista: Array, wybrane: int) -> OptionButton:
	var b := OptionButton.new()
	b.fit_to_longest_item = false
	b.clip_text = true
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for t in lista:
		b.add_item(t)
	b.select(maxi(0, wybrane))
	p.add_child(b)
	b.position = r.position
	b.size = r.size
	return b

func _nazwy(lista: Array) -> Array:
	return lista.map(func(j: Jednostka) -> String: return j.nazwa())

func _komunikat(tekst: String, blad := false) -> void:
	_status.text = tekst
	_status.add_theme_color_override("font_color", Styl.ZAR if blad else Styl.SZALWIA)
	if blad:
		_dzwieki.ui("odmowa")

func _wybierz(akcja: String) -> void:
	if akcja == "walka":
		if model.wynik() != "":
			_komunikat("Przywróć zdrowie przynajmniej jednej postaci po każdej stronie.", true)
			return
		if tura != 0 and not model.osoba(tura).zyje():
			_komunikat("Wybierz żywą postać na pierwszą turę.", true)
			return
		if tura > 4 and wybrany_czar > 0 and not model.cele(model.osoba(tura)).has(model.osoba(cel)):
			_komunikat("Wybierz cel w zasięgu.", true)
			return
	szkic.wybrane_augmenty.clear()
	for j in szkic.druzyna:
		for d in j.augmenty:
			szkic.wybrane_augmenty.append(d.dane.id)
	decyzja.emit(akcja)
