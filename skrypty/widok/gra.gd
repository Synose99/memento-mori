extends Node
## Ekrany gry: menu, walka, nagroda i augment, sklep, koniec wyprawy.
## Opcje uruchomienia: --autopilot (gra sama), --zrzuty=<katalog> (zrzuty
## ekranu co 1,5 s), --pokoj=<n> (start od pokoju n).

const Wejscie = preload("res://skrypty/widok/t155/wejscie.gd")
const Szkola = preload("res://skrypty/widok/t155/szkola.gd")
const Dary = preload("res://skrypty/widok/t155/dary.gd")
const Kram = preload("res://skrypty/widok/t155/kram.gd")
const Szlak = preload("res://skrypty/widok/t155/szlak.gd")
const Krag = preload("res://skrypty/siec/krag.gd")
const Ognisko = preload("res://skrypty/siec/ognisko.gd")
const Zapis = preload("res://skrypty/rdzen/zapis.gd")
const BitwaWidok = preload("res://skrypty/widok/bitwa_widok.gd")
const U = preload("res://skrypty/widok/oprawa.gd")
const Proba = preload("res://f01/proba_gry.gd")
const Model = preload("res://f01/bitwa_probna.gd")
const Pracownia = preload("res://f01/pracownia.gd")
const Karta = preload("res://skrypty/widok/karta.gd")

const Dzwieki = preload("res://skrypty/widok/dzwieki.gd")
var dzwieki := Dzwieki.new()
var _powrot_do_menu := false
var wyprawa: Wyprawa
var ekran: BitwaWidok
var warstwa := CanvasLayer.new()
var okna := CanvasLayer.new()
var okno: Control
var strona := "menu"
var _parkowanie := {}
var _po_rytuale := false
var _zamykanie := false
var _link := ""
var _f2 := false
var _profil := false
var _blad_zapisu := false
var krag := Krag.new()
var _oferta: Array
var _kupiec: Kram
var _dary: Dary
var _wszyscy: Label
var autopilot := false
var _zrzuty := ""
var _start_pokoj := 1
var _licznik_zrzutow := 0
var _od_razu := false

func _ready() -> void:
	Katalog.wczytaj()
	add_child(warstwa)
	add_child(dzwieki)
	krag.name = "Krag"
	add_child(krag)
	krag.rozpoczecie.connect(_wspolna)
	krag.przerwano.connect(_utrata)
	krag.odblokowano.connect(_odblokuj)
	krag.rozkaz.connect(_zdalnie)
	okna.layer = 30
	add_child(okna)
	get_tree().auto_accept_quit = false
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if a == "--autopilot": autopilot = true
		elif a.begins_with("--zrzuty="): _zrzuty = a.get_slice("=", 1)
		elif a.begins_with("--pokoj="): _start_pokoj = int(a.get_slice("=", 1))
		elif a == "--start": _od_razu = true
		elif a == "--proba": _f2 = true
		elif a.begins_with("--link=#proba1="): _link = a.trim_prefix("--link=")
		elif a.begins_with("--zakoncz-po="):
			get_tree().create_timer(maxf(0.5, float(a.get_slice("=", 1)))).timeout.connect(wyjscie)
	if _zrzuty != "":
		DirAccess.make_dir_recursive_absolute(_zrzuty)
		var t := Timer.new()
		t.wait_time = 1.5
		t.autostart = true
		t.timeout.connect(_zrzut)
		add_child(t)
	_profil = get_tree().current_scene == self and not (_od_razu or _f2 or autopilot or _link != "" or _zrzuty != "")
	if _link or _f2:
		menu()
		if _link:
			var s := Proba.nowa(_link)
			if not s.is_empty():
				_przechowaj()
				wyprawa = s.wyprawa
				walka(s.bitwa)
				return
		otworz_probe()
	elif autopilot or _od_razu:
		nowa_wyprawa()
	else:
		menu()

func _zrzut() -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png("%s/%04d.png" % [_zrzuty, _licznik_zrzutow])
		_licznik_zrzutow += 1

func _wyczysc(nazwa: String) -> void:
	strona = nazwa
	_kupiec = null
	_dary = null
	_wszyscy = null
	if ekran != null:
		if ekran.stan != "koniec":
			ekran.przerwij()
		ekran.queue_free()
		ekran = null
	U.oproznij(warstwa)
	if w_probie() and nazwa != "walka":
		var znacznik := U.przycisk(warstwa, Rect2(18, 849, 182, 36), "Próba  ·  F2", otworz_probe, 15)
		znacznik.z_index = 50

func _tlo(numer: int, przyciemnienie := 0.45) -> void:
	var t := TextureRect.new()
	t.texture = load("res://zasoby/tla/%02d.webp" % numer)
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	warstwa.add_child(t)
	preload("res://skrypty/szlak_t155/szlak.gd").dekoracja(t, numer)
	var c := ColorRect.new()
	c.color = Color(0, 0, 0, przyciemnienie)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	warstwa.add_child(c)

func _korzen() -> Control:
	var k := Control.new()
	k.set_anchors_preset(Control.PRESET_FULL_RECT)
	k.theme = Styl.motyw()
	warstwa.add_child(k)
	return k

# ---------------------------------------------------------------- menu

func menu() -> void:
	if w_probie():
		_wroc_z_proby()
		return
	if krag.polaczony or strona == "ognisko":
		krag.zamknij()
	_wyczysc("menu")
	if _powrot_do_menu:
		dzwieki.scena("powrot", wyprawa.pokoj)
		_powrot_do_menu = false
	else:
		dzwieki.scena("menu")
	if wyprawa:
		wyprawa.zamknij()
		wyprawa = null
	_tlo(1, 0.02)
	var czolo := Wejscie.new()
	czolo.theme = Styl.motyw()
	warstwa.add_child(czolo)
	czolo.menu(self, Zapis.wczytaj() if _profil else {})

func jak_grac() -> void:
	dzwieki.ui("otworz")
	_wyczysc("pomoc")
	_tlo(3, 0.26)
	var szkola := Szkola.new()
	warstwa.add_child(szkola)
	szkola.ustaw(self)

func trening(nr: int) -> void:
	_przechowaj()
	wyprawa = Proba.projekt(3)
	var b := wyprawa.bitwa as Model
	b.darmowe = true
	b.bez_odnowien = true
	b.niesmiertelne_potwory = true
	b.niesmiertelni_bohaterowie = true
	b.tempo = 0.75
	b.rozpocznij()
	b.nastepny(4, true)
	walka(b)
	ekran.trening = nr

func ustawienia() -> void:
	dzwieki.ui("otworz")
	_wyczysc("opcje")
	_tlo(2, 0.26)
	var k := _korzen()
	U.tytul(k, Rect2(0, 71, 1600, 84), "Ustawienia", 49)
	var p := U.panel(k, Rect2(185, 191, 1230, 521))
	U.linia(p, Rect2(619, 37, 1, 445))
	U.podpis(p, Rect2(35, 31, 546, 38), "Dźwięk")
	U.podpis(p, Rect2(667, 31, 512, 38), "Obraz i rytm")
	var v := VBoxContainer.new()
	v.position = Vector2(55, 96)
	v.add_theme_constant_override("separation", 20)
	p.add_child(v)
	var g := HSlider.new()
	g.min_value = 0
	g.max_value = 1
	g.step = 0.05
	g.value = Ustawienia.glosnosc
	g.custom_minimum_size = Vector2(502, 30)
	g.value_changed.connect(func(x: float) -> void: Ustawienia.glosnosc = x; Ustawienia.zapisz())
	v.add_child(Styl.napis("Głośność", 22))
	v.add_child(g)
	dzwieki.opcje(v)
	var klucze := ["pelny_ekran", "jakosc_lekka", "ogranicz_ruch", "stale_znaki"]
	var nazwy := ["Pełny ekran", "Lżejsze efekty i uproszczony ruch aktorów", "Ogranicz ruch kamery i tła", "Stałe położenie znaków QTE"]
	for i in range(klucze.size()):
		var klucz: String = klucze[i]
		var opcja := CheckBox.new()
		opcja.text = nazwy[i]
		opcja.button_pressed = Ustawienia.get(klucz)
		opcja.toggled.connect(func(x: bool) -> void:
			Ustawienia.set(klucz, x)
			Ustawienia.zapisz())
		p.add_child(opcja)
		opcja.position = Vector2(679, 87 + 57*i)
		opcja.size = Vector2(485, 44)
		opcja.add_theme_font_size_override("font_size", 18)
	U.napis(p, Rect2(679, 334, 258, 40), "Tempo rytuałów", 21, Styl.PAPIER, Styl.czcionka())
	var tempo := OptionButton.new()
	var wartosci := [.5, .75, 1.0, 1.25, 1.5, 2.0]
	for t in wartosci:
		tempo.add_item("×" + str(t).replace(".", ","))
	tempo.select(wartosci.find(Ustawienia.tempo_rytualow))
	tempo.item_selected.connect(func(i: int) -> void:
		Ustawienia.tempo_rytualow = wartosci[i]
		Ustawienia.zapisz())
	p.add_child(tempo)
	tempo.position = Vector2(988, 334)
	tempo.size = Vector2(169, 40)
	U.opis(p, Rect2(680, 391, 500, 93), "Niższe tempo daje więcej czasu na gesty. Ruch postaci, dźwięk i trafienia zwalniają razem.", 17)
	U.przycisk(k, Rect2(638, 763, 324, 63), "Wróć", _zamknij_strone, 23, true)
	U.pokaz(k)

# ------------------------------------------------------------- wyprawa

func _zapisz(etap: String, nagroda := 0) -> void:
	if _profil and not w_probie() and not krag.trwa:
		_blad_zapisu = not Zapis.zapisz(wyprawa, etap, nagroda)
		if _blad_zapisu:
			push_warning("Nie udało się zachować postępu w user://szlak.json")

func kontynuuj() -> void:
	var d := Zapis.wczytaj()
	var w := Zapis.odtworz(d)
	if not w:
		dzwieki.ui("odmowa")
		return
	wyprawa = w
	_sklep_bohater = 0
	dzwieki.scena("wybor")
	match d.etap:
		"walka": walka()
		"augment": wybor_augmentu(int(d.nagroda))
		"sklep": sklep(int(d.nagroda))

func nowa_wyprawa(potwierdzone := false) -> void:
	if not potwierdzone and _profil and not w_probie() and not Zapis.wczytaj().is_empty():
		_wstrzymaj()
		var p := U.panel(okno, Rect2(514, 322, 572, 256))
		U.tytul(p, Rect2(16, 24, 540, 50), "Rozpocząć od nowa?", 29)
		U.tytul(p, Rect2(16, 81, 540, 33), "Nowa wyprawa zastąpi zapisaną.", 20, Styl.KURZ)
		U.przycisk(p, Rect2(39, 157, 218, 55), "Wróć", _wznow).grab_focus()
		U.przycisk(p, Rect2(274, 157, 260, 55), "Nowa wyprawa", nowa_wyprawa.bind(true), 20, true)
		return
	if okno:
		_wznow()
	if wyprawa:
		wyprawa.zamknij()
	_powrot_do_menu = false
	_sklep_bohater = 0
	dzwieki.scena("wybor")
	wyprawa = Wyprawa.new()
	wyprawa.pokoj = clampi(_start_pokoj, 1, Wyprawa.POKOJE)
	walka()

func walka(gotowa: Model = null) -> void:
	_wyczysc("walka")
	_zapisz("walka")
	if w_probie() and gotowa == null:
		gotowa = Proba.kolejna(wyprawa)
		gotowa.rozpocznij()
	var b = BitwaWidok.new()
	if krag.trwa:
		b.siec = krag
	b.dzwieki = dzwieki
	b.autopilot = autopilot
	ekran = b
	add_child(b)
	b.koniec.connect(_po_walce)
	b.pauza.connect(pauza)
	b.otworz_probe.connect(otworz_probe)
	b.koniec_rytualu.connect(_granica_akcji)
	b.rozpocznij(wyprawa, gotowa)

func _po_walce(wynik: String) -> void:
	if wynik != "wygrana":
		koniec_wyprawy(false)
		return
	var z := wyprawa.po_wygranej()
	if wyprawa.pokoj >= Wyprawa.POKOJE:
		koniec_wyprawy(true)
		return
	if wyprawa.czas_na_augment():
		wybor_augmentu(z)
	else:
		sklep(z)

func wybor_augmentu(zloto: int) -> void:
	_zapisz("augment", zloto)
	dzwieki.scena("augment", wyprawa.pokoj)
	_wyczysc("augment")
	var oferta := wyprawa.oferta_augmentow()
	_oferta = oferta
	if oferta.is_empty():
		sklep(0)
		return
	_tlo(wyprawa.pokoj, 0.33)
	var k := Dary.new()
	_dary = k
	warstwa.add_child(k)
	k.ustaw(wyprawa, oferta, zloto, dzwieki)
	k.wybrano.connect(func(d: Dictionary, j: Jednostka) -> void:
		if krag.trwa:
			if not krag.moja_tura():
				return
			krag.wyslij("dar", j.id, d.id)
		_przyjmij(k, d, j))
	if krag.trwa:
		_oczekiwanie()
		krag.punkt("augment", 0, str(oferta.map(func(a: Dictionary) -> String: return a.id)))
	if autopilot:
		await k.create_tween().tween_interval(3.2).finished
		if not is_instance_valid(k) or not k.is_inside_tree():
			return
		var a0: Dictionary = oferta[0]
		var cel0: Jednostka = wyprawa.druzyna[0]
		for j in wyprawa.druzyna:
			if int(a0.get("dla", 0)) == j.id: cel0 = j
		_przyjmij(k, a0, cel0)

func _przyjmij(k: Control, wpis: Dictionary, cel: Jednostka) -> void:
	if not is_instance_valid(k) or not k.is_inside_tree() or k.get_parent() != warstwa or strona != "augment":
		return
	wyprawa.wez_augment(wpis, cel)
	dzwieki.dar(wpis)
	sklep(0)

# ---------------------------------------------------------------- sklep

var _sklep_bohater := 0

func sklep(zloto: int) -> void:
	_zapisz("sklep", zloto)
	dzwieki.scena("sklep", wyprawa.pokoj)
	_wyczysc("sklep")
	_tlo(wyprawa.pokoj, 0.38)
	var k := Kram.new()
	warstwa.add_child(k)
	k.ustaw(wyprawa, _sklep_bohater, zloto, dzwieki)
	k.karta.connect(_karta_sklep)
	k.zmiana_bohatera.connect(func(i: int) -> void: _sklep_bohater = i)
	k.transakcja.connect(_zapisz.bind("sklep", 0))
	k.dalej.connect(func() -> void:
		if krag.trwa:
			if not krag.moja_tura():
				return
			krag.wyslij("dalej", 0)
		_dalej())
	if krag.trwa:
		_kupiec = k
		k.handel.connect(krag.wyslij)
		k.daj_sterowanie(false)
		_oczekiwanie()
		krag.punkt("sklep", 0, str([wyprawa.pokoj,wyprawa.zloto,wyprawa.wybrane_augmenty]))
	if autopilot:
		await k.create_tween().tween_interval(3.2).finished
		if not is_instance_valid(k) or not k.is_inside_tree() or k.get_parent() != warstwa:
			return
		var j := wyprawa.druzyna[_sklep_bohater]
		for wpis in wyprawa.oferta_sklepu():
			if wyprawa.moze_kupic(wpis, j) == "":
				if wyprawa.kup(wpis, j):
					dzwieki.sprzet(wpis)
				break
		_dalej()

func _dalej() -> void:
	if strona != "sklep":
		return
	if wyprawa.nastepny_pokoj():
		walka()
	else:
		koniec_wyprawy(true)

func _karta_sklep(j: Jednostka) -> void:
	karta_druzyny(j, wyprawa.druzyna)

func karta_druzyny(j: Jednostka, osoby: Array) -> void:
	if okno:
		return
	_wstrzymaj()
	var karta := Karta.new()
	okno.add_child(karta)
	karta.pokaz(j, osoby)
	karta.visibility_changed.connect(func() -> void:
		if not karta.visible and okno:
			_wznow())
	okno.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			_wznow())

# ---------------------------------------------------------------- koniec

func koniec_wyprawy(zwyciestwo: bool) -> void:
	if _profil and not w_probie() and not krag.trwa:
		Zapis.skasuj()
	_powrot_do_menu = true
	_wyczysc("koniec")
	_tlo(10 if zwyciestwo else wyprawa.pokoj, 0.34)
	var k := _korzen()
	var droga := Szlak.new()
	k.add_child(droga)
	droga.ustaw(wyprawa, "Szlak oczyszczony" if zwyciestwo else "Drużyna poległa", 0, not zwyciestwo)
	for i in range(wyprawa.druzyna.size()):
		var j := wyprawa.druzyna[i]
		var p := U.panel(k, Rect2(123+344*i,201,321,402))
		U.obraz(p,Rect2(74,24,173,173),Styl.portret(j.id,180),"kolo","kregi.0" if zwyciestwo else "kregi.2")
		U.tytul(p,Rect2(6,207,309,42),j.nazwa(),30)
		for n in range(3):
			var y := 265 + n * 40
			U.napis(p,Rect2(34,y,155,30), ["Obrażenia", "Leczenie", "Przyjęto"][n],17,Styl.KURZ)
			U.napis(p,Rect2(186,y,99,30), str(roundi([j.zadane,j.wyleczone,j.przyjete][n])),20,[Styl.ZLOTO,Styl.SZALWIA,Styl.ZAR][n],Styl.sans(true),HORIZONTAL_ALIGNMENT_RIGHT)
	if wyprawa.bitwa:
		U.podpis(k, Rect2(200,646,1200,33), "Ostatnia walka")
		var l := wyprawa.bitwa.licznik
		var i := 0
		for ocena in Styl.NAZWY_OCEN:
			U.tytul(k,Rect2(380+i*210,688,210,43),"%s   %d" % [Styl.NAZWY_OCEN[ocena], l[ocena]],26,Styl.OCENY[ocena])
			i += 1
	if krag.trwa:
		U.przycisk(k, Rect2(620,780,360,60), "Wróć do menu", menu, 22, true)
	else:
		U.przycisk(k, Rect2(469,780,318,60), "Kolejna próba" if w_probie() else "Nowa wyprawa", otworz_probe if w_probie() else nowa_wyprawa, 22, true)
		U.przycisk(k, Rect2(815,780,318,60), "Zakończ próbę" if w_probie() else "Menu", menu, 21)
	U.pokaz(k)
	if autopilot and not w_probie():
		await k.create_tween().tween_interval(2.0).finished
		wyjscie()

func _zamknij_strone() -> void:
	dzwieki.ui("zamknij")
	menu()

func _wstrzymaj() -> void:
	warstwa.process_mode = PROCESS_MODE_DISABLED
	if ekran:
		ekran.zatrzymaj(true)
	else:
		dzwieki.pauza(true)
	dzwieki.ui("otworz")
	okno = U.zaslona(okna, 0.65)
	okno.theme = Styl.motyw()

func _usun_okno() -> void:
	if okno:
		var stare := okno
		okno = null
		stare.hide()
		stare.queue_free()

func _wznow() -> void:
	_usun_okno()
	warstwa.process_mode = PROCESS_MODE_INHERIT
	if ekran:
		ekran.zatrzymaj(false)
		ekran.set_process_input(true)
	else:
		dzwieki.pauza(false)
	dzwieki.ui("zamknij")

func pauza() -> void:
	if okno or _zamykanie:
		return
	if krag.trwa:
		_menu_sieci()
		return
	_wstrzymaj()
	var p := U.panel(okno, Rect2(534, 208, 532, 484))
	U.podpis(p, Rect2(32, 40, 468, 34), "Próba" if w_probie() else "Szlak popiołu")
	U.tytul(p, Rect2(22, 82, 488, 54), "Wstrzymano", 39)
	U.przycisk(p, Rect2(72, 172, 388, 60), "Wznów", _wznow, 23, true).grab_focus()
	U.przycisk(p, Rect2(72, 249, 388, 51), "Pracownia walki   ·   F2", _z_pauzy_do_proby)
	U.przycisk(p, Rect2(72, 314, 388, 51), "Zakończ próbę" if w_probie() else "Wróć do menu", _porzuc)
	var uwaga := "Esc   ·   Wznów"
	if _profil and not w_probie():
		uwaga = "Nie udało się zapisać gry." if _blad_zapisu else ("Zapisano początek tego starcia." if ekran else "Zapisano postęp wyprawy.")
	U.napis(p, Rect2(12, 403, 508, 40), uwaga, 16, Styl.ZAR if _blad_zapisu else Styl.KURZ, Styl.sans(), HORIZONTAL_ALIGNMENT_CENTER)
	U.pokaz(p)

func _porzuc() -> void:
	_usun_okno()
	dzwieki.pauza(false)
	warstwa.process_mode = PROCESS_MODE_INHERIT
	_po_rytuale = false
	menu()

func _z_pauzy_do_proby() -> void:
	_wznow()
	otworz_probe()

func w_probie() -> bool:
	return not _parkowanie.is_empty()

func _granica_akcji() -> void:
	if _po_rytuale:
		_po_rytuale = false
		ekran.czeka_proba = false
		otworz_probe.call_deferred()

func otworz_probe() -> void:
	if okno or _zamykanie:
		return
	if krag.trwa:
		_menu_sieci()
		return
	if strona == "ognisko":
		return
	# Wyprawa korzysta z jednego odtwarzacza. Przejmujemy go dopiero po
	# wybrzmieniu rytuału. Już w próbie można zatrzymać dowolną klatkę.
	if ekran and ekran.stan == "zblizenie" and not w_probie():
		_po_rytuale = not _po_rytuale
		ekran.czeka_proba = _po_rytuale
		return
	_wstrzymaj()
	okno.color = Color.TRANSPARENT
	var edytor := Pracownia.new()
	okno.add_child(edytor)
	edytor.otworz(wyprawa, ekran != null, w_probie(), dzwieki, ekran.pomiary() if ekran else "", autopilot)
	edytor.decyzja.connect(_decyzja.bind(edytor))

func _przechowaj() -> void:
	_parkowanie = {"ekran":ekran, "warstwa":warstwa, "strona":strona, "wyprawa":wyprawa,
		"powrot":_powrot_do_menu, "wybor":_sklep_bohater, "si":autopilot}
	warstwa.hide()
	warstwa.process_mode = PROCESS_MODE_DISABLED
	if ekran:
		ekran.hide()
		ekran.nakladki.hide()
	ekran = null
	warstwa = CanvasLayer.new()
	add_child(warstwa)
	_powrot_do_menu = false
	_sklep_bohater = 0

func _wroc_z_proby() -> void:
	_usun_okno()
	_wyczysc("walka")
	warstwa.queue_free()
	wyprawa.zamknij()
	ekran = _parkowanie.ekran
	warstwa = _parkowanie.warstwa
	strona = _parkowanie.strona
	wyprawa = _parkowanie.wyprawa
	_powrot_do_menu = _parkowanie.powrot
	_sklep_bohater = _parkowanie.wybor
	autopilot = _parkowanie.si
	_parkowanie.clear()
	var nazwa: String = {"walka":"walka", "sklep":"sklep", "augment":"augment", "koniec":"powrot"}.get(strona, "menu")
	dzwieki.scena(nazwa, wyprawa.pokoj if wyprawa else 1)
	warstwa.show()
	if ekran:
		ekran.show()
		ekran.nakladki.show()
	_wznow()

func _decyzja(akcja: String, edytor: Pracownia) -> void:
	if okno == null:
		return
	if akcja == "wznow" or akcja == "wyjdz":
		edytor.szkic.zamknij()
		if akcja == "wyjdz":
			_wroc_z_proby()
		else:
			_wznow()
		return
	_usun_okno()
	if not w_probie():
		_przechowaj()
	else:
		_wyczysc("walka")
		wyprawa.zamknij()
	warstwa.process_mode = PROCESS_MODE_INHERIT
	dzwieki.pauza(false)
	wyprawa = edytor.szkic
	autopilot = edytor.autopilot
	var b := edytor.model
	match akcja:
		"walka":
			var przed := dzwieki.migawka(b)
			b.rozpocznij()
			if edytor.tura > 0:
				b.nastepny(edytor.tura, edytor.petla)
				if edytor.tura > 4 and edytor.wybrany_czar > 0:
					b.zaplanuj(edytor.tura, edytor.wybrany_czar, edytor.cel, edytor.petla)
			walka(b)
			dzwieki.poczatek_walki(przed)
		"sklep": sklep(0)
		"augment": wybor_augmentu(0)
		"wygrana":
			dzwieki.zwyciestwo(wyprawa.druzyna)
			_po_walce("wygrana")
		"przegrana":
			dzwieki.scena("przegrana", wyprawa.pokoj)
			koniec_wyprawy(false)

func _input(e: InputEvent) -> void:
	if not (e is InputEventKey and e.pressed and not e.echo) or _zamykanie:
		return
	if e.physical_keycode not in [KEY_F2, KEY_ESCAPE, KEY_TAB]:
		return
	if okno:
		var edytor := okno.get_child(0) as Pracownia
		if edytor:
			if e.physical_keycode == KEY_TAB:
				return
			_decyzja("wznow", edytor)
		elif e.physical_keycode == KEY_F2:
			_z_pauzy_do_proby()
		elif e.physical_keycode != KEY_TAB or strona == "sklep":
			_wznow()
		else:
			return
	elif e.physical_keycode == KEY_F2:
		otworz_probe()
	elif e.physical_keycode == KEY_ESCAPE:
		match strona:
			"opcje", "pomoc", "ognisko": _zamknij_strone()
			"sklep", "augment": pauza()
			"koniec": menu()
			_: return
	elif strona == "sklep":
		_karta_sklep(wyprawa.druzyna[_sklep_bohater])
	else:
		return
	get_viewport().set_input_as_handled()

func _notification(co: int) -> void:
	if co == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		wyjscie()

func wyjscie() -> void:
	if _zamykanie:
		return
	_zamykanie = true
	krag.zamknij()
	if ekran:
		ekran.przerwij()
	warstwa.process_mode = PROCESS_MODE_DISABLED
	dzwieki.reset()
	# Pozwól wątkowi miksera oddać ostatnie odwołania do Ogg.
	await get_tree().create_timer(.12).timeout
	get_tree().quit()

func _exit_tree() -> void:
	if okno and okno.get_child_count() > 0:
		var p := okno.get_child(0) as Pracownia
		if p and p.szkic:
			p.szkic.zamknij()
	if wyprawa:
		wyprawa.zamknij()
	if w_probie() and _parkowanie.wyprawa:
		_parkowanie.wyprawa.zamknij()

# --------------------------------------------------- wspólny Szlak LAN

func ognisko() -> void:
	dzwieki.ui("otworz")
	_wyczysc("ognisko")
	_tlo(7, .25)
	var p := Ognisko.new()
	warstwa.add_child(p)
	p.ustaw(krag, _zamknij_strone)

func _wspolna(ziarno: int) -> void:
	_powrot_do_menu = false
	_sklep_bohater = 0
	autopilot = false
	dzwieki.scena("wybor")
	wyprawa = Wyprawa.new(ziarno)
	walka()

func _menu_sieci() -> void:
	if strona == "koniec" or (ekran and ekran.stan in ["przejscie","zblizenie","koniec"]):
		return
	if ekran:
		ekran.set_process_input(false)
	okno = U.zaslona(okna)
	okno.theme = Styl.motyw()
	var p := U.panel(okno,Rect2(457,183,686,534))
	U.podpis(p,Rect2(24,35,638,40),"Wspólna wyprawa")
	for i in range(krag.gracze.size()):
		var kto := krag.gracze[i]
		var nazwa := "Gospodarz" if i == 0 else "Gracz %d" % (i+1)
		if kto == krag.moj_id:
			nazwa += "  ·  Ty"
		U.napis(p,Rect2(52,99+i*57,215,49),nazwa,21,Styl.SZALWIA if kto == krag.moj_id else Styl.ZLOTO,Styl.czcionka())
		U.napis(p,Rect2(264,99+i*57,405,49),krag.role(i),19)
	U.opis(p,Rect2(55,332,576,78),"Gra sieciowa nie zatrzymuje się. Wyjście dowolnego gracza kończy wspólną wyprawę dla wszystkich.",17).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	U.przycisk(p,Rect2(53,437,270,55),"Wróć do gry",_wznow,21,true).grab_focus()
	U.przycisk(p,Rect2(338,437,295,55),"Opuść wyprawę",_porzuc)

func _utrata(opis: String) -> void:
	if _zamykanie or strona == "koniec":
		return
	_usun_okno()
	warstwa.process_mode = PROCESS_MODE_INHERIT
	dzwieki.pauza(false)
	menu()
	_wstrzymaj()
	var p := U.panel(okno, Rect2(484,282,632,336))
	U.tytul(p, Rect2(20,34,592,60), "Rozłączono", 34)
	U.opis(p,Rect2(56,112,520,88),opis,19).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	U.przycisk(p,Rect2(186,237,260,59),"Zamknij",_wznow,22,true).grab_focus()

func _oczekiwanie() -> void:
	_wszyscy = U.napis(warstwa,Rect2(24,835,207,45),"Czekasz na drużynę…",16,Styl.SZALWIA,Styl.sans(true))
	if _dary:
		_dary.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
		_dary.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED

func _odblokuj() -> void:
	if _wszyscy:
		_wszyscy.text = "Ty decydujesz" if krag.host else "Decyduje gospodarz"
	if _kupiec:
		_kupiec.daj_sterowanie(krag.host)
	if _dary and krag.host:
		_dary.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
		_dary.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED

func _zdalnie(typ: String, nr: int, arg: String) -> void:
	if okno:
		_wznow()
	if strona == "walka" and ekran and ekran.powtorz(typ,nr,arg):
		return
	if not krag.host:
		if strona == "augment" and typ == "dar" and nr in range(1,5):
			for d in _oferta:
				if d.id == arg and int(d.dla) in [0,nr]:
					if _dary != null:
						_przyjmij(_dary,d,wyprawa.druzyna[nr-1])
						return
		if strona == "sklep" and _kupiec:
			if typ == "dalej":
				_dalej()
				return
			if _kupiec.powtorz(typ,nr,arg):
				return
	krag._blad.call_deferred("Odebrano decyzję niezgodną z regułami gry.")
