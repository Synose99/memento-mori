extends Panel
## Ten sam arkusz otwierany w bitwie, kramie i księdze drużyny.
const U = preload("res://skrypty/widok/oprawa.gd")
const WYMIAR := Vector2(1360, 750)
const KOLUMNY := [[0, 3], [1, 5], [2, 4]]
var osoby: Array[Jednostka] = []
var wybrany: Jednostka
var _opis: Label
var _podstawa := ""

func _ready() -> void:
	position = (Vector2(1600, 900) - WYMIAR) / 2
	size = WYMIAR
	add_theme_stylebox_override("panel", Styl.panel())
	mouse_filter = Control.MOUSE_FILTER_STOP

func pokaz(j: Jednostka, lista: Array) -> void:
	wybrany = j
	osoby.assign(lista)
	U.oproznij(self)
	U.ikona(self, Rect2(1293, 24, 43, 40), "close", "Zamknij · Esc", hide)
	_podstawa = j.regula() if j.straznik else j.dane.opis
	if not j.stany.is_empty():
		var stany := PackedStringArray()
		for k in j.stany:
			stany.append("%s (%d)" % [Katalog.stan(k).nazwa, j.stany[k]])
		_podstawa = "Stany: " + " · ".join(stany)
	_opis = U.opis(self, Rect2(378, 652, 930, 74), _podstawa, 17, Styl.PAPIER)
	U.linia(self, Rect2(351, 30, 1, 688))
	U.linia(self, Rect2(379, 96, 939, 1))
	U.linia(self, Rect2(379, 642, 939, 1))
	U.tytul(self, Rect2(20, 31, 316, 50), j.nazwa(), 36)
	U.podpis(self, Rect2(18, 85, 320, 24), j.dane.sztuka, 13)
	var portret := TextureRect.new()
	portret.texture = load("res://zasoby/f01_kontur/karty/F01-%03d.png" % j.id)
	portret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(portret)
	portret.position = Vector2(27, 121)
	portret.size = Vector2(304, 405)
	_wskaz(portret, "%s   ·   %s\n%s" % [j.nazwa(), j.rola.capitalize(), j.dane.opis])
	U.tytul(self, Rect2(18, 527, 320, 34), "%d / %d HP   ·   %d osłony" % [ceili(j.hp), j.stat("zycie"), ceili(j.oslona)], 19, Styl.SZALWIA)
	U.napis(self, Rect2(18, 562, 320, 29), "%s   ·   %d / %d skupienia" % [j.rola.capitalize(), j.sk, j.stat("skupienie")], 16, Styl.SKUPIENIE, Styl.sans(), HORIZONTAL_ALIGNMENT_CENTER)
	U.podpis(self, Rect2(18, 615, 320, 23), "Rytuały", 12)
	for c: Dictionary in Katalog.czary_postaci(j.id):
		var r := Rect2(32 + 59 * (c.nr - 1), 648, 58, 58)
		var grafika := Styl.ikona_czaru(c)
		var kadr := U.obraz(self, r, grafika)
		_wskaz(kadr, "%s   ·   %s   ·   Koszt %d   ·   Odnowienie %d\n%s" % [c.nazwa, Katalog.stan(c.stan).nazwa, c.koszt, c.odnowienie, c.opis])
	U.podpis(self, Rect2(372, 32, 228, 37), "Karta postaci", 14)
	for i in range(osoby.size()):
		var osoba := osoby[i]
		var r := Rect2(631 + i * 73, 19, 64, 64)
		var port := U.obraz(self, r, Styl.portret(osoba.id, 64, "romb"), "romb", "")
		port.modulate = Color.WHITE if j == osoba else Color(0.84, 0.81, 0.78, 0.8)
		port.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		port.mouse_filter = Control.MOUSE_FILTER_STOP
		port.tooltip_text = osoba.nazwa()
		port.gui_input.connect(_zmien.bind(osoba))
		if j == osoba:
			U.linia(self, Rect2(r.position.x, 88, 64, 2), Styl.ZLOTO)
	for kol in range(3):
		var x := 378 + kol * 320
		var y := 104
		for nr in KOLUMNY[kol]:
			var kat: String = Staty.KATEGORIE[nr]
			U.napis(self, Rect2(x, y, 300, 34), kat.to_upper(), 13, Styl.ZLOTO, Styl.kapitaliki())
			y += 35
			for wpis in Staty.LISTA:
				if wpis[2] != kat:
					continue
				_statystyka(Rect2(x, y, 294, 24), j, wpis[0])
				y += 24
			y += 8
	U.podpis(self, Rect2(376, 535, 400, 24), "Przedmioty", 13)
	U.podpis(self, Rect2(875, 535, 407, 24), "Augmenty", 13)
	for i in range(6):
		var p: Dictionary = j.przedmioty[i].wpis if i < j.przedmioty.size() else {}
		var a: Dictionary = j.augmenty[i].dane if i < j.augmenty.size() else {}
		_gniazdo(Rect2(382 + 66*i, 565, 60, 60), p, false)
		_gniazdo(Rect2(885 + 66*i, 565, 60, 60), a, true)
	if not visible:
		show()
		U.pokaz(self)
	queue_redraw()

func _zmien(e: InputEvent, j: Jednostka) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		pokaz(j, osoby.duplicate())

func _gniazdo(r: Rect2, dane: Dictionary, dar: bool) -> void:
	if dane.is_empty():
		U.linia(self, r.grow(-8), Color(0, 0, 0, 0.2))
		U.tytul(self, r, "·", 20, Styl.BRZEG)
	else:
		var c := U.obraz(self, r, Styl.ikona_wpisu(dane), "kolo" if dar else "kwadrat", "kregi.0" if dar else "ramy.4")
		_wskaz(c, "%s   ·   %s" % [dane.nazwa, dane.opis])

func _statystyka(r: Rect2, j: Jednostka, k: String) -> void:
	var lin := U.pole(self, r)
	var v := j.stat(k)
	var baza := float(j.baza[k])
	var barwa := Styl.PAPIER if is_equal_approx(v, baza) else (Styl.SZALWIA if v > baza else Styl.ZAR)
	U.napis(lin, Rect2(0, 0, 216, 24), Staty.nazwa(k), 16, Styl.KURZ)
	U.napis(lin, Rect2(210, 0, 84, 24), Staty.format(k, v), 16, barwa, Styl.sans(true), HORIZONTAL_ALIGNMENT_RIGHT)
	U.linia(lin, Rect2(0, 24, 294, 1), Color(Styl.MOSIADZ, 0.12))
	_wskaz(lin, "%s   ·   Baza: %s   ·   Obecnie: %s\n%s" % [Staty.nazwa(k), Staty.format(k, baza), Staty.format(k, v), Staty.opis(k)])

func _wskaz(c: Control, tekst: String) -> void:
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.mouse_default_cursor_shape = Control.CURSOR_HELP
	c.mouse_entered.connect(func() -> void:
		_opis.text = tekst
		c.modulate = Color(1.26, 1.22, 1.12))
	c.mouse_exited.connect(func() -> void:
		_opis.text = _podstawa
		c.modulate = Color.WHITE)

func _draw() -> void:
	if wybrany:
		Styl.rysuj_pasek(self, Rect2(63, 517, 228, 7), wybrany.procent_zycia(), 2 if wybrany.bohater() else 0, 4)
