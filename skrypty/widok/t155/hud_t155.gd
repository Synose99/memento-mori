extends "res://skrypty/widok/hud.gd"
## Zamiennik widoku, z publicznym kontraktem Hud. Zachowuje sygnały i metody
## kontrolera, tworzenie kart jednostek oraz log bitwy z aktualnej gry.
const Pasek = preload("res://skrypty/widok/t155/belka.gd")
const Reka = preload("res://skrypty/widok/t155/wachlarz.gd")
var belka := Pasek.new()
var wachlarz := Reka.new()
var opis := Opis.new()
var wynik := Ocena.new()
var _wybor := false
var _zanikanie: Tween
var _blisko := false
var _pole_widoku
var _obrona_tytul: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = Styl.motyw()
	for panel: Control in [gora, dol]:
		panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.size = Vector2(1600, 900)
		add_child(panel)
	gora.add_child(belka)
	dol.add_child(wachlarz)
	gora.add_child(wynik)
	wynik.position = Vector2(677, 161)
	wynik.size = Vector2(246, 40)
	wynik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for grupa in [belka, wachlarz]:
		grupa.pokaz_opis.connect(_opis)
		grupa.schowaj_opis.connect(opis.hide)
	wachlarz.czar_wybrany.connect(czar_wybrany.emit)
	wachlarz.przedmiot_wybrany.connect(przedmiot_wybrany.emit)
	wachlarz.karta_pod_kursorem.connect(karta_pod_kursorem.emit)
	belka.pokaz_karte.connect(przelacz_karte)
	belka.przelacz_dziennik.connect(func() -> void: dziennik.visible = not dziennik.visible)
	for l: Label in [baner, podpowiedz]:
		gora.add_child(l)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", Styl.czcionka())
		l.add_theme_constant_override("outline_size", 5)
		l.add_theme_color_override("font_outline_color", Color(0,0,0,0.93))
	baner.position = Vector2(430, 162)
	baner.size = Vector2(740, 38)
	baner.modulate.a = 0
	podpowiedz.position = Vector2(387, 203)
	podpowiedz.size = Vector2(826, 32)
	podpowiedz.add_theme_color_override("font_color", Styl.PAPIER)
	_zbuduj_obrone()
	_zbuduj_okna()
	for panel: Panel in [dziennik, karta]:
		panel.visibility_changed.connect(_zmiana_okna.bind(panel))
	add_child(opis)
	opis.hide()

func _zmiana_okna(panel: Panel) -> void:
	opis.hide()
	if _blisko and panel.visible:
		panel.hide()
		return
	if panel.visible:
		if panel == karta:
			dziennik.hide()
		else:
			karta.hide()
			_dziennik_tekst.scroll_to_line(0)
			U.pokaz(dziennik)
	elif panel == karta:
		karta_zamknieta.emit()
	_cien.visible = karta.visible or dziennik.visible

func powiaz_pole(p) -> void:
	_pole_widoku = p
	belka.wskazano.connect(p.zaznacz_portret)
	p.najechano.connect(belka.podswietl)
	p.najechano.connect(_nad_jednostka)

func _nad_jednostka(j: Jednostka) -> void:
	if j == null or _blisko:
		opis.hide()
		return
	var t := "Zdrowie %d / %d   ·   Osłona %d   ·   Szybkość %d" % [ceili(j.hp), roundi(j.stat("zycie")), ceili(j.oslona), roundi(j.stat("szybkosc"))]
	if j.straznik:
		t += "\n" + j.regula()
	var z: Dictionary = bitwa.zamiary.get(j, {})
	if not j.bohater() and not z.is_empty() and z.get("cel") != null:
		t += "\nZamiar  ·  %s  →  %s" % [bitwa.czary(j)[int(z.nr) - 1].nazwa, z.cel.nazwa()]
	var stany: PackedStringArray = []
	for k in j.stany:
		stany.append("%s (%d)" % [Katalog.stan(k).get("nazwa", k), int(j.stany[k])])
	if not stany.is_empty():
		t += "\n" + "  ·  ".join(stany)
	if _pole_widoku.zaznaczalne.has(j):
		t += "\nWskazany cel"
	elif _pole_widoku.zaznaczalne.is_empty():
		t += "\nShift + kliknięcie  ·  Karta postaci"
	_opis(j.nazwa(), t, Styl.portret(j.id), _pole_widoku.pozycja(j))

func _opis(tytul: String, tresc: String, obraz: Texture2D, miejsce: Vector2) -> void:
	if not _blisko and not (karta.visible or dziennik.visible):
		opis.ustaw(tytul, tresc, obraz, miejsce.x >= 800)

func pokaz_bohatera(j: Jednostka, aktywny_wybor: bool) -> void:
	bohater = j
	_wybrany_czar = 0
	_wybor = aktywny_wybor
	dol.visible = j != null
	odswiez()

func odswiez() -> void:
	opis.hide()
	belka.odswiez(bitwa, wyprawa, bohater)
	wachlarz.odswiez(bitwa, bohater, _wybor, _wybrany_czar)
	if _blisko:
		_blisko = false
		for panel: Control in [gora, dol]:
			panel.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
		_uaktualnij_srodek()

func zblizenie_start() -> void:
	_blisko = true
	opis.hide()
	karta.hide()
	dziennik.hide()
	ukryj_obrone()
	if _pole_widoku:
		_pole_widoku.zaznacz_portret(null)
	for panel: Control in [gora, dol]:
		panel.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED

func ocen_gest(w: Dictionary) -> void:
	wynik.dane = w.duplicate()
	wynik.queue_redraw()
	_uaktualnij_srodek()

func _uaktualnij_srodek() -> void:
	var wolne := not obrona_panel.visible and not _blisko
	wynik.visible = wolne and baner.modulate.a <= 0.01
	_obrona_tytul.visible = obrona_panel.visible and baner.modulate.a <= 0.01
	podpowiedz.visible = not _blisko
	baner.visible = not _blisko

func baner_pokaz(tekst: String, kolor := Styl.PERGAMIN, czas := 1.1) -> void:
	if _zanikanie and _zanikanie.is_valid():
		_zanikanie.kill()
	baner.text = tekst
	baner.add_theme_font_size_override("font_size", _rozmiar(tekst, 29, 736))
	baner.add_theme_color_override("font_color", kolor)
	_obrona_tytul.hide()
	wynik.hide()
	_zanikanie = create_tween()
	_zanikanie.tween_property(baner, "modulate:a", 1.0, 0.14)
	_zanikanie.tween_interval(czas)
	_zanikanie.tween_property(baner, "modulate:a", 0.0, 0.24)
	_zanikanie.tween_callback(_uaktualnij_srodek)

func _rozmiar(t: String, n: int, szer: float) -> int:
	while n > 13 and Styl.szerokosc(t, n) > szer:
		n -= 1
	return n

func podpowiedz_ustaw(tekst: String) -> void:
	podpowiedz.add_theme_font_size_override("font_size", _rozmiar(tekst, 18, 814))
	podpowiedz.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	podpowiedz.text = tekst

func _zbuduj_obrone() -> void:
	obrona_panel.hide()
	dol.add_child(obrona_panel)
	obrona_panel.position = Vector2(367, 678)
	obrona_panel.size = Vector2(866, 206)
	_obrona_tytul = U.tytul(gora, Rect2(435, 162, 730, 38), "", 24, Styl.ZLOTO)
	_obrona_tytul.hide()

func pokaz_obrone(akcja: Dictionary) -> void:
	opis.hide()
	karta.hide()
	dziennik.hide()
	var cel: Jednostka = akcja.cel
	_obrona_tytul.text = "%s   ·   %s   →   %s" % [akcja.kto.nazwa(), akcja.czar.nazwa, cel.nazwa()]
	if _zanikanie:
		_zanikanie.kill()
	baner.modulate.a = 0
	_obrona_tytul.show()
	U.oproznij(obrona_panel)
	wachlarz.tryb_obrony(true)
	for wpis in bitwa.dostepne_obrony(cel):
		var o: Dictionary = wpis.obrona
		var klawisz := "Q" if o.id != "unik" else "E"
		var ikona := Styl.ikona(Styl.OBRAZY_OBRON.get(o.id, "atrybuty.3"))
		var r := Rect2(443 if o.id == "unik" else 0, 16, 423, 171)
		var b := U.przycisk(obrona_panel, r, "", obrona_wybrana.emit.bind(o.id))
		b.focus_mode = Control.FOCUS_NONE
		U.obraz(b, Rect2(18, 27, 88, 88), ikona, "kolo", "kregi.%d" % Styl.OBRECZE_OBRON[o.id])
		U.tytul(b, Rect2(24, 113, 76, 39), klawisz, 27, Styl.ZLOTO)
		U.napis(b, Rect2(119, 14, 289, 32), o.nazwa, 22, Styl.PAPIER, Styl.czcionka())
		var koszt := "Bez kosztu" if int(o.koszt) == 0 or bitwa.get("darmowe") == true else "Koszt: %d skupienia" % int(o.koszt)
		if wpis.get("awaryjny", false):
			koszt = "Ostatnia szansa"
		if wpis.powod != "":
			b.modulate = Color(0.66, 0.61, 0.57)
			b.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN
			koszt = wpis.powod
		U.napis(b, Rect2(119, 46, 286, 25), koszt, 15, Styl.SKUPIENIE if wpis.powod == "" else Styl.ZAR, Styl.sans(true))
		U.opis(b, Rect2(119, 76, 282, 80), o.opis, 15, Styl.KURZ).vertical_alignment = VERTICAL_ALIGNMENT_TOP
		b.mouse_entered.connect(karta_pod_kursorem.emit)
	obrona_panel.show()
	U.pokaz(obrona_panel)
	_uaktualnij_srodek()

func ukryj_obrone() -> void:
	obrona_panel.hide()
	_obrona_tytul.hide()
	wachlarz.tryb_obrony(false)
	opis.hide()
	_uaktualnij_srodek()

class Ocena extends Control:
	var dane: Dictionary = {}
	func _draw() -> void:
		if dane.is_empty():
			return
		var g: String = dane.grade
		var barwa: Color = Styl.OCENY.get(g, Styl.PAPIER)
		var t: String = Styl.NAZWY_OCEN.get(g, g)
		if dane.get("reason", "") == "":
			t += "   %+d ms" % int(dane.offset)
		Styl.tekst(self, Vector2(0, 22), t, 19, barwa, HORIZONTAL_ALIGNMENT_CENTER, size.x)
		draw_line(Vector2(30, 34), Vector2(216, 34), Color(Styl.MOSIADZ, .85), 2)
		draw_line(Vector2(123, 30), Vector2(123, 38), Styl.PAPIER)
		if dane.get("reason", "") == "":
			var x := 123.0 + 92.0 * clampf(float(dane.offset) / 250, -1.0, 1.0)
			draw_colored_polygon(PackedVector2Array([Vector2(x-5,34),Vector2(x,29),Vector2(x+5,34),Vector2(x,39)]),barwa)

class Opis extends Control:
	var tytul := ""
	var opis := ""
	var ikona: Texture2D
	var tlo := Styl.panel()
	var px := 16
	var nag := 23
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 45
	func ustaw(t: String, o: String, i: Texture2D, lewa: bool) -> void:
		tytul = t
		opis = o
		ikona = i
		nag = 23
		px = 17
		while nag > 14 and Styl.szerokosc(t, nag) > 418.0:
			nag -= 1
		var h := wysokosc()
		while px > 15 and h > 232.0:
			px -= 1
			h = wysokosc()
		size = Vector2(524.0, h)
		position = Vector2(12.0 if lewa else 1064.0, 12.0)
		show()
		queue_redraw()
	func wysokosc() -> float:
		var s := Styl.sans().get_multiline_string_size(opis, HORIZONTAL_ALIGNMENT_LEFT, 482, px)
		return maxf(92, s.y + 88)
	func _draw() -> void:
		draw_style_box(tlo, Rect2(Vector2.ZERO, size))
		var x := 21.0
		if ikona:
			Styl.rysuj_obraz(self, Rect2(13, 9, 54, 54), ikona, "kwadrat", "ramy.0")
			x = 77.0
		Styl.tekst(self, Vector2(x, 43), tytul, nag, Styl.ZLOTO)
		draw_line(Vector2(21, 64), Vector2(503, 64), Color(Styl.MOSIADZ, 0.43))
		draw_multiline_string(Styl.sans(), Vector2(21, 73 + Styl.sans().get_ascent(px)), opis, HORIZONTAL_ALIGNMENT_LEFT, 482, px, -1, Styl.PAPIER)
