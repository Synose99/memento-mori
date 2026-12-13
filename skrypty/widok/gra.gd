extends Node
## Ekrany gry: menu, walka, nagroda i augment, sklep, koniec wyprawy.
## Opcje uruchomienia: --autopilot (gra sama), --zrzuty=<katalog> (zrzuty
## ekranu co 1,5 s), --pokoj=<n> (start od pokoju n).

const BitwaWidok = preload("res://skrypty/widok/bitwa_widok.gd")

const Dzwieki = preload("res://skrypty/widok/dzwieki.gd")
var dzwieki := Dzwieki.new()
var _powrot_do_menu := false
var wyprawa: Wyprawa
var ekran: Node
var warstwa := CanvasLayer.new()
var autopilot := false
var _zrzuty := ""
var _start_pokoj := 1
var _licznik_zrzutow := 0
var _od_razu := false

func _ready() -> void:
	Katalog.wczytaj()
	add_child(warstwa)
	add_child(dzwieki)
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if a == "--autopilot": autopilot = true
		elif a.begins_with("--zrzuty="): _zrzuty = a.get_slice("=", 1)
		elif a.begins_with("--pokoj="): _start_pokoj = int(a.get_slice("=", 1))
		elif a == "--start": _od_razu = true
	if _zrzuty != "":
		DirAccess.make_dir_recursive_absolute(_zrzuty)
		var t := Timer.new()
		t.wait_time = 1.5
		t.autostart = true
		t.timeout.connect(_zrzut)
		add_child(t)
	if autopilot or _od_razu:
		nowa_wyprawa()
	else:
		menu()

func _zrzut() -> void:
	var img := get_viewport().get_texture().get_image()
	if img != null:
		img.save_png("%s/%04d.png" % [_zrzuty, _licznik_zrzutow])
		_licznik_zrzutow += 1

func _wyczysc() -> void:
	if ekran != null:
		ekran.queue_free()
		ekran = null
	for c in warstwa.get_children():
		c.queue_free()

func _tlo(numer: int, przyciemnienie := 0.45) -> void:
	var t := TextureRect.new()
	t.texture = load("res://zasoby/tla/%02d.webp" % numer)
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	warstwa.add_child(t)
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

func _przycisk(rodzic: Node, tekst: String, akcja: Callable, szer := 320) -> Button:
	var b := Button.new()
	b.text = tekst
	b.custom_minimum_size = Vector2(szer, 54)
	b.add_theme_font_size_override("font_size", 24)
	b.mouse_entered.connect(func() -> void: dzwieki.ui("karta"))
	b.pressed.connect(akcja)
	rodzic.add_child(b)
	return b

# ---------------------------------------------------------------- menu

func menu() -> void:
	_wyczysc()
	if _powrot_do_menu:
		dzwieki.scena("powrot", wyprawa.pokoj)
		_powrot_do_menu = false
	else:
		dzwieki.scena("menu")
	_tlo(1, 0.35)
	var k := _korzen()
	var postacie := HBoxContainer.new()
	postacie.position = Vector2(120, 210)
	postacie.add_theme_constant_override("separation", -60)
	k.add_child(postacie)
	for id in [1, 2, 3, 4]:
		var p := TextureRect.new()
		p.texture = load("res://teatr/obrazy/F01-%03d.png" % id)
		p.custom_minimum_size = Vector2(240, 360)
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		postacie.add_child(p)
	var tytul := Styl.napis("Memento Mori", 92, Styl.PERGAMIN, true)
	tytul.position = Vector2(860, 150)
	tytul.add_theme_constant_override("outline_size", 12)
	k.add_child(tytul)
	var pod := Styl.napis("Szlak popiołu", 36, Styl.ZLOTO)
	pod.position = Vector2(868, 262)
	k.add_child(pod)
	var v := VBoxContainer.new()
	v.position = Vector2(870, 360)
	v.add_theme_constant_override("separation", 14)
	k.add_child(v)
	_przycisk(v, "Nowa wyprawa", nowa_wyprawa)
	_przycisk(v, "Jak grać", jak_grac)
	_przycisk(v, "Ustawienia", ustawienia)
	_przycisk(v, "Wyjście", func() -> void: get_tree().quit())
	var wersja := Styl.napis("wersja %s" % ProjectSettings.get_setting("application/config/version", "0"), 16, Styl.POPIOL)
	wersja.position = Vector2(1440, 860)
	k.add_child(wersja)

func jak_grac() -> void:
	dzwieki.ui("otworz")
	_wyczysc()
	_tlo(3, 0.6)
	var k := _korzen()
	var p := PanelContainer.new()
	p.position = Vector2(220, 80)
	p.size = Vector2(1160, 720)
	k.add_child(p)
	var t := RichTextLabel.new()
	t.bbcode_enabled = true
	t.add_theme_font_size_override("normal_font_size", 21)
	t.add_theme_font_size_override("bold_font_size", 21)
	t.text = """[font_size=36][b]Jak grać[/b][/font_size]

[b]Szyk.[/b] Każda strona ma dwa skrajne pola dystansowe i dwa pola zwarcia przy środku. Postać walcząca wręcz sięga tylko pól zwarcia przeciwnika (gdy padną, sięga tyłu). Postać dystansowa celuje w każdego.

[b]Tura bohatera.[/b] Wybierz czar (1–5), potem cel (klik albo ←/→ i Enter). Kamera zbliża się do rzucającego i celu.

[b]Rytuał.[/b] Kręgi zbiegają się do obwódki. Pierwszy znak: naciśnij. Drugi: przytrzymaj, aż obwód się wypełni. Trzeci: chwyć Spację. Czwarty: puść Spację w chwili domknięcia. Im lepszy rytm, tym silniejszy czar.

[b]Obrona.[/b] Gdy potwór atakuje, wybierz czar obronny postaci (Q) albo Unik (E), potem trafiaj w trzy kontakty. Czar obronny kosztuje 1 skupienia i ma premię zależną od bohatera.

[b]Przedmioty.[/b] Pasywne działają same. Aktywne i zużywalne użyjesz w swojej turze (klik albo Z–N), nie kończąc tury.

[b]Augmenty.[/b] Po niektórych pokojach wybierasz jeden z trzech. Zmieniają działanie i wygląd czarów.

[b]Statystyki.[/b] Tab pokazuje wszystkie 38 statystyk postaci pod kursorem. Każda działa — opis po najechaniu.

[b]Skróty.[/b] L dziennik · Tab karta · Esc cofnij · F2 autopilot (podgląd)."""
	p.add_child(t)
	var b := _przycisk(k, "Wróć", menu, 200)
	b.position = Vector2(700, 820)

func ustawienia() -> void:
	dzwieki.ui("otworz")
	_wyczysc()
	_tlo(5, 0.6)
	var k := _korzen()
	var v := VBoxContainer.new()
	v.position = Vector2(560, 92)
	v.add_theme_constant_override("separation", 11)
	k.add_child(v)
	v.add_child(Styl.napis("Ustawienia", 44, Styl.PERGAMIN, true))
	var g := HSlider.new()
	g.min_value = 0
	g.max_value = 1
	g.step = 0.05
	g.value = Ustawienia.glosnosc
	g.custom_minimum_size = Vector2(480, 30)
	g.value_changed.connect(func(x: float) -> void: Ustawienia.glosnosc = x; Ustawienia.zapisz())
	v.add_child(Styl.napis("Głośność", 22))
	v.add_child(g)
	dzwieki.opcje(v)
	var pe := CheckButton.new()
	pe.text = "Pełny ekran"
	pe.button_pressed = Ustawienia.pelny_ekran
	pe.toggled.connect(func(x: bool) -> void: Ustawienia.pelny_ekran = x; Ustawienia.zapisz())
	v.add_child(pe)
	var lek := CheckButton.new()
	lek.text = "Lżejsze efekty (słabszy komputer)"
	lek.button_pressed = Ustawienia.jakosc_lekka
	lek.toggled.connect(func(x: bool) -> void: Ustawienia.jakosc_lekka = x; Ustawienia.zapisz())
	v.add_child(lek)
	_przycisk(v, "Wróć", menu, 200)

# ------------------------------------------------------------- wyprawa

func nowa_wyprawa() -> void:
	_powrot_do_menu = false
	dzwieki.scena("wybor")
	wyprawa = Wyprawa.new()
	wyprawa.pokoj = clampi(_start_pokoj, 1, Wyprawa.POKOJE)
	walka()

func walka() -> void:
	_wyczysc()
	var b = BitwaWidok.new()
	b.dzwieki = dzwieki
	b.autopilot = autopilot
	ekran = b
	add_child(b)
	b.koniec.connect(_po_walce)
	b.rozpocznij(wyprawa)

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
	dzwieki.scena("augment", wyprawa.pokoj)
	_wyczysc()
	_tlo(wyprawa.pokoj, 0.62)
	var k := _korzen()
	var t := Styl.napis("Zwycięstwo · +%d złota" % zloto, 40, Styl.ZLOTO, true)
	t.position = Vector2(0, 70)
	t.size = Vector2(1600, 60)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_child(t)
	var p := Styl.napis("Wybierz augment", 28, Styl.PERGAMIN)
	p.position = Vector2(0, 130)
	p.size = Vector2(1600, 40)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_child(p)
	var oferta := wyprawa.oferta_augmentow()
	if oferta.is_empty():
		sklep(0)
		return
	var rzad := HBoxContainer.new()
	rzad.position = Vector2(170, 200)
	rzad.add_theme_constant_override("separation", 40)
	k.add_child(rzad)
	var kolory := {"srebrny": Color("#c8ccd4"), "zloty": Color("#e6c463"), "pryzmatyczny": Color("#d79cff")}
	for a in oferta:
		var karta := PanelContainer.new()
		karta.custom_minimum_size = Vector2(380, 520)
		var kol: Color = kolory.get(a.get("rzadkosc", "srebrny"), Color.WHITE)
		karta.add_theme_stylebox_override("panel", Styl.ramka(Styl.TLO_JASNE, kol, 3, 10))
		rzad.add_child(karta)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 10)
		karta.add_child(v)
		var ik := TextureRect.new()
		ik.texture = Styl.ikona_wpisu(a, "dary.0")
		ik.custom_minimum_size = Vector2(150, 150)
		ik.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ik.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v.add_child(ik)
		var n := Styl.napis(a.nazwa, 28, kol, true)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.autowrap_mode = TextServer.AUTOWRAP_WORD
		v.add_child(n)
		var r := Styl.napis(String(a.get("rzadkosc", "srebrny")).capitalize(), 16, Styl.POPIOL)
		r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(r)
		var o := RichTextLabel.new()
		o.bbcode_enabled = true
		o.fit_content = true
		o.custom_minimum_size = Vector2(340, 150)
		o.add_theme_font_size_override("normal_font_size", 19)
		o.text = String(a.get("opis", ""))
		v.add_child(o)
		var dla := int(a.get("dla", 0))
		var przyciski := HBoxContainer.new()
		przyciski.alignment = BoxContainer.ALIGNMENT_CENTER
		przyciski.add_theme_constant_override("separation", 6)
		v.add_child(przyciski)
		for j in wyprawa.druzyna:
			if dla != 0 and j.id != dla:
				continue
			var b := Button.new()
			b.icon = Styl.portret(j.id)
			b.expand_icon = true
			b.custom_minimum_size = Vector2(76, 76) if dla == 0 else Vector2(300, 64)
			b.text = "" if dla == 0 else "Weź dla: " + j.nazwa()
			b.tooltip_text = "Daj: " + j.nazwa()
			var wpis: Dictionary = a
			var cel := j
			b.mouse_entered.connect(func() -> void: dzwieki.ui("karta"))
			b.pressed.connect(func() -> void:
				wyprawa.wez_augment(wpis, cel)
				dzwieki.dar(wpis)
				sklep(0))
			przyciski.add_child(b)
	if autopilot:
		await get_tree().create_timer(3.2).timeout
		var a0: Dictionary = oferta[0]
		var cel0: Jednostka = wyprawa.druzyna[0]
		for j in wyprawa.druzyna:
			if int(a0.get("dla", 0)) == j.id: cel0 = j
		wyprawa.wez_augment(a0, cel0)
		dzwieki.dar(a0)
		sklep(0)

# ---------------------------------------------------------------- sklep

var _sklep_bohater := 0

func sklep(zloto: int) -> void:
	dzwieki.scena("sklep", wyprawa.pokoj)
	_wyczysc()
	_tlo(wyprawa.pokoj, 0.66)
	var k := _korzen()
	var naglowek := Styl.napis("Kram wędrownego handlarza" + ("   ·   +%d złota za walkę" % zloto if zloto > 0 else ""), 34, Styl.PERGAMIN, true)
	naglowek.position = Vector2(40, 24)
	k.add_child(naglowek)
	var zl := Styl.napis("%d złota" % wyprawa.zloto, 30, Styl.ZLOTO, true)
	zl.position = Vector2(1300, 28)
	zl.size = Vector2(260, 40)
	zl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	k.add_child(zl)
	var j := wyprawa.druzyna[_sklep_bohater]
	# Wybór bohatera.
	var bohaterowie := HBoxContainer.new()
	bohaterowie.position = Vector2(40, 84)
	bohaterowie.add_theme_constant_override("separation", 10)
	k.add_child(bohaterowie)
	for i in range(wyprawa.druzyna.size()):
		var h := wyprawa.druzyna[i]
		var b := Button.new()
		b.icon = Styl.portret(h.id)
		b.expand_icon = true
		b.custom_minimum_size = Vector2(230, 70)
		b.text = "%s\n%d/%d HP" % [h.nazwa(), roundi(h.hp), roundi(h.stat("zycie"))]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 17)
		if i == _sklep_bohater:
			b.add_theme_stylebox_override("normal", Styl.ramka(Color(0.24, 0.18, 0.1, 0.95), Styl.ZLOTO, 3))
		var idx := i
		b.pressed.connect(func() -> void: _sklep_bohater = idx; sklep(zloto))
		bohaterowie.add_child(b)
	# Ekwipunek bohatera.
	var eq := HBoxContainer.new()
	eq.position = Vector2(40, 172)
	eq.add_theme_constant_override("separation", 8)
	k.add_child(eq)
	eq.add_child(Styl.napis("Ekwipunek %s (klik = sprzedaj za 60%%):" % j.nazwa(), 19, Styl.POPIOL))
	for i in range(Wyprawa.MIEJSCA):
		var s := Button.new()
		s.custom_minimum_size = Vector2(58, 58)
		s.expand_icon = true
		if i < j.przedmioty.size():
			var p: Dictionary = j.przedmioty[i]
			s.icon = Styl.ikona_wpisu(p.wpis)
			s.tooltip_text = "%s\n%s\nSprzedaj za %d" % [p.wpis.nazwa, p.wpis.get("opis", ""), roundi(int(p.wpis.cena) * 0.6)]
			var idx := i
			s.pressed.connect(func() -> void:
				dzwieki.ui("cofnij" if wyprawa.sprzedaj(j, idx) > 0 else "odmowa")
				sklep(zloto))
		else:
			s.disabled = true
		eq.add_child(s)
	# Lista towarów.
	var przewijanie := ScrollContainer.new()
	przewijanie.position = Vector2(40, 246)
	przewijanie.size = Vector2(1520, 560)
	k.add_child(przewijanie)
	var siatka := GridContainer.new()
	siatka.columns = 4
	siatka.add_theme_constant_override("h_separation", 12)
	siatka.add_theme_constant_override("v_separation", 12)
	przewijanie.add_child(siatka)
	var nazwy_typow := {"pasywny": "pasywny", "aktywny": "aktywny", "zuzywalny": "zużywalny"}
	for wpis in wyprawa.oferta_sklepu():
		var b := Button.new()
		b.custom_minimum_size = Vector2(370, 108)
		b.icon = Styl.ikona_wpisu(wpis)
		b.expand_icon = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD
		b.add_theme_font_size_override("font_size", 16)
		var c := wyprawa.cena(wpis, j)
		var sklad := ""
		if wpis.has("sklad") and not wpis.sklad.is_empty():
			var nazwy: Array[String] = []
			for s in wpis.sklad:
				nazwy.append(String(Katalog.przedmioty.get(s, {"nazwa": s}).nazwa))
			sklad = "\nZ: " + ", ".join(nazwy)
		b.text = "%s  ·  %d zł\n%s%s" % [wpis.nazwa, c, nazwy_typow.get(wpis.get("typ", "pasywny"), ""), sklad]
		var powod := wyprawa.moze_kupic(wpis, j)
		b.tooltip_text = "%s (%s)\n%s%s%s" % [wpis.nazwa, nazwy_typow.get(wpis.get("typ", "pasywny"), ""), wpis.get("opis", ""), sklad, ("\n\n" + powod) if powod != "" else ""]
		b.disabled = powod != ""
		var w: Dictionary = wpis
		b.mouse_entered.connect(func() -> void: dzwieki.ui("karta"))
		b.pressed.connect(func() -> void:
			if wyprawa.kup(w, j):
				dzwieki.sprzet(w)
			else:
				dzwieki.ui("odmowa")
			sklep(zloto))
		siatka.add_child(b)
	var dalej := _przycisk(k, "Dalej: pokój %d ›" % (wyprawa.pokoj + 1), func() -> void: wyprawa.nastepny_pokoj(); walka(), 300)
	dalej.position = Vector2(1260, 826)
	var karta := _przycisk(k, "Karta postaci", func() -> void: _karta_sklep(j), 220)
	karta.position = Vector2(40, 826)
	if autopilot:
		await get_tree().create_timer(3.2).timeout
		for wpis in wyprawa.oferta_sklepu():
			if wyprawa.moze_kupic(wpis, j) == "":
				if wyprawa.kup(wpis, j):
					dzwieki.sprzet(wpis)
				break
		wyprawa.nastepny_pokoj()
		walka()

func _karta_sklep(j: Jednostka) -> void:
	var hud = load("res://skrypty/widok/hud.gd").new()
	warstwa.add_child(hud)
	hud.pokaz_karte(j)
	hud.karta.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed: hud.queue_free())

# ---------------------------------------------------------------- koniec

func koniec_wyprawy(zwyciestwo: bool) -> void:
	_powrot_do_menu = true
	_wyczysc()
	_tlo(10 if zwyciestwo else wyprawa.pokoj, 0.65)
	var k := _korzen()
	var t := Styl.napis("Szlak oczyszczony" if zwyciestwo else "Memento mori", 70, Styl.ZLOTO if zwyciestwo else Styl.PERGAMIN, true)
	t.position = Vector2(0, 110)
	t.size = Vector2(1600, 90)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	k.add_child(t)
	var opis := RichTextLabel.new()
	opis.bbcode_enabled = true
	opis.position = Vector2(400, 240)
	opis.size = Vector2(800, 420)
	opis.add_theme_font_size_override("normal_font_size", 22)
	var linie: Array[String] = []
	linie.append("Pokój: %d z %d  ·  złoto: %d" % [wyprawa.pokoj, Wyprawa.POKOJE, wyprawa.zloto])
	if wyprawa.bitwa:
		var l := wyprawa.bitwa.licznik
		linie.append("Oceny w ostatniej walce: Perfect %d · Good %d · Bad %d · Miss %d" % [l.perfect, l.good, l.bad, l.miss])
	linie.append("")
	for j in wyprawa.druzyna:
		linie.append("[b]%s[/b] — zadane %d · wyleczone %d · przyjęte %d" % [j.nazwa(), roundi(j.zadane), roundi(j.wyleczone), roundi(j.przyjete)])
	opis.text = "\n".join(linie)
	k.add_child(opis)
	var v := HBoxContainer.new()
	v.position = Vector2(470, 700)
	v.add_theme_constant_override("separation", 20)
	k.add_child(v)
	_przycisk(v, "Nowa wyprawa", nowa_wyprawa)
	_przycisk(v, "Menu", menu)
	if autopilot:
		await get_tree().create_timer(2.0).timeout
		get_tree().quit()
