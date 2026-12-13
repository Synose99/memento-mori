extends Control
## Pierwszy kadr wyprawy. Oddechy i punkty świetlne korzystają z tych
## samych siatek F01, które widać później na polu walki.
const Aktor = preload("res://teatr/obsada/aktor.gd")
const Odruch = preload("res://teatr/odruch.gd")
const Tusz = preload("res://skrypty/widok/tusz_f01.gd")
const U = preload("res://skrypty/widok/oprawa.gd")
const LOGO = preload("res://zasoby/szlak/napis.webp")
const OS_TYTULU := 1192.0
const SZYK := [
	[3, 341, 631, 437, .84],
	[2, 143, 726, 402, 1.0],
	[4, 651, 715, 478, 1.0],
	[1, 382, 773, 424, 1.0],
]
var _aktorzy := {}
var _ruch := {}
var _iskry := Node2D.new()
var _blask := Vector2.ZERO
var _zar := Vector2.ZERO
var _czas := 0.0
var _oddech := 0.0
var _nacisk := 1.0
var _wybrany := 0
var _barwa := GradientTexture2D.new()
var _pyl := GradientTexture2D.new()
var _karty: Array[Jednostka] = []
var _gra: Node

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_barwa.width = 1024
	_barwa.height = 1
	_barwa.gradient = Gradient.new()
	_barwa.gradient.offsets = PackedFloat32Array([0.0, 0.4, 0.65, 1.0])
	_barwa.gradient.colors = PackedColorArray([Color("#04090730"), Color("#06090d00"), Color("#03090ab0"), Color("#020709d0")])
	_pyl.fill = GradientTexture2D.FILL_RADIAL
	_pyl.width = 192
	_pyl.height = 192
	_pyl.fill_from = Vector2(.5, .5)
	_pyl.fill_to = Vector2(1, .5)
	_pyl.gradient = Gradient.new()
	_pyl.gradient.offsets = PackedFloat32Array([0, .16, .5, 1])
	_pyl.gradient.colors = PackedColorArray([Color.WHITE, Color(1,1,1,.46), Color(1,1,1,.13), Color.TRANSPARENT])
	for nr in range(1,9):
		_karty.append(Jednostka.new(nr))
	for w in SZYK:
		var a := Aktor.new()
		a.position = Vector2(w[1], w[2])
		a.ustaw(w[0], w[3])
		add_child(a)
		Tusz.aktor(a)
		_aktorzy[w[0]] = a
		_ruch[w[0]] = Odruch.new()
		var material_aktora := ShaderMaterial.new()
		material_aktora.shader = preload("res://skrypty/widok/t155/latarnia.gdshader")
		material_aktora.set_shader_parameter("plan", w[4])
		a.material = material_aktora
		var wybor := U.pole(self, Rect2(w[1]-92, w[2]-w[3], 184, w[3]))
		wybor.mouse_filter = Control.MOUSE_FILTER_STOP
		wybor.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		wybor.mouse_entered.connect(_najazd.bind(w[0]))
		wybor.mouse_exited.connect(_najazd.bind(0))
		wybor.gui_input.connect(_sprawdz.bind(w[0]))
	_iskry.draw.connect(_maluj_iskry)
	add_child(_iskry)
	_ustaw_aktorow()
	if Ustawienia.ogranicz_ruch:
		set_process(false)

func menu(gra: Node, zapis: Dictionary) -> void:
	_gra = gra
	var y := 416.0
	var pierwszy: Button
	if not zapis.is_empty():
		pierwszy = _pozycja("Kontynuuj", y, gra.kontynuuj, true)
		var etap: String = {"sklep":"Kram", "augment":"Wybór daru"}.get(zapis.etap, Wyprawa.NAZWY_POKOI[int(zapis.pokoj) - 1])
		U.napis(self, Rect2(OS_TYTULU-275,y+71,550,26), "Pokój %d   ·   %s" % [zapis.pokoj, etap], 16, Styl.KURZ, Styl.sans(), HORIZONTAL_ALIGNMENT_CENTER)
		y += 104
		_pozycja("Nowa wyprawa", y, gra.nowa_wyprawa)
		y += 54
	else:
		pierwszy = _pozycja("Nowa wyprawa", y, gra.nowa_wyprawa, true)
		y += 96
	_pozycja("Wspólna wyprawa", y, gra.ognisko)
	_pozycja("Jak grać", y+54, gra.jak_grac)
	_pozycja("Ustawienia", y+108, gra.ustawienia)
	var proba := _pozycja("Pracownia walki", y+162, gra.otworz_probe)
	proba.tooltip_text = "F2   ·   Sprawdź czary, postacie, ekwipunek i pokoje."
	_pozycja("Wyjście", y+216, gra.wyjscie)
	pierwszy.grab_focus()
	var wersja: String = ProjectSettings.get_setting("application/config/version", "0.3.0")
	U.napis(self, Rect2(1260, 834, 278, 28), "v" + wersja, 15, Styl.POPIOL, Styl.sans(), HORIZONTAL_ALIGNMENT_RIGHT)
	U.pokaz(self)

func _pozycja(tekst: String, y: float, akcja: Callable, glowny := false) -> Button:
	var r := Rect2(OS_TYTULU-192, y, 384, 66 if glowny else 50)
	var b := U.przycisk(self, r, tekst, akcja, 27 if glowny else 23, glowny)
	b.add_theme_font_override("font", Styl.czcionka())
	if not glowny:
		for s in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.add_theme_color_override("font_focus_color", Styl.ZLOTO)
		b.draw.connect(func() -> void:
			if b.has_focus() or b.is_hovered():
				for x in [36, 348]:
					b.draw_set_transform(Vector2(x, 25), PI/4)
					b.draw_rect(Rect2(-4,-4,8,8), Styl.ZLOTO, false, 1.6, true)
				b.draw_set_transform(Vector2.ZERO)
			Styl._linia_zanikajaca(b, Vector2(27, 52), Vector2(192, 52), U.LINIA)
			Styl._linia_zanikajaca(b, Vector2(357, 52), Vector2(192, 52), U.LINIA))
	else:
		b.draw.connect(func() -> void:
			for x in [29, 355]:
				b.draw_set_transform(Vector2(x, 33), PI/4)
				b.draw_rect(Rect2(-6,-6,12,12), Styl.ZLOTO, false, 1.3, true)
				b.draw_rect(Rect2(-2,-2,4,4), Styl.ZLOTO)
			b.draw_set_transform(Vector2.ZERO))
	b.mouse_entered.connect(func() -> void:
		b.grab_focus()
		_gra.dzwieki.ui("karta"))
	return b

func _najazd(nr: int) -> void:
	_wybrany = nr
	if nr and _gra:
		_gra.dzwieki.ui("karta")
	for i in _aktorzy:
		_aktorzy[i].self_modulate = Color(1.16,1.1,1.04) if nr == i else Color.WHITE
	_iskry.queue_redraw()

func _sprawdz(e: InputEvent, nr: int) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_gra.karta_druzyny(_karty[nr-1], _karty)

func _ustaw_aktorow() -> void:
	for id in _aktorzy:
		_aktorzy[id].naloz(_ruch[id].oblicz(id, {}, 0, 1, "none", [], [], _czas, true))
	_blask = _aktorzy[2].position + _aktorzy[2].punkt("rekwizyt")
	_zar = _aktorzy[4].position + _aktorzy[4].punkt("dlon") + Vector2(8,-11)
	for a in _aktorzy.values():
		a.material.set_shader_parameter("swiatlo", _blask)
		a.material.set_shader_parameter("zar", _zar)
		a.material.set_shader_parameter("sila", _nacisk)

func _process(delta: float) -> void:
	_czas += delta
	_oddech += delta
	_nacisk = .94 + .08*sin(11*_czas) + .09*sin(17*_czas)
	if _oddech >= 1.0/24:
		_oddech = fmod(_oddech, 1.0/24)
		_ustaw_aktorow()
	_iskry.queue_redraw()

func _draw() -> void:
	draw_texture_rect(_barwa, Rect2(0, 0, 1600, 900), false)
	for w in SZYK:
		draw_texture_rect(_pyl, Rect2(w[1]-325, w[2]-70, 650, 158), false, Color(0,.007,.01,.95))
		draw_texture_rect(_pyl, Rect2(w[1]-160, w[2]-26, 320, 56), false, Color(0,0,0,.97))
		var a: Aktor = _aktorzy[w[0]]
		for klucz in ["stopa", "tyl"]:
			var stopa := a.position + a.punkt(klucz)
			draw_texture_rect(_pyl, Rect2(stopa.x-102, w[2]-15, 204, 38), false, Color.BLACK)
			draw_texture_rect(_pyl, Rect2(stopa.x-64, w[2]-7, 128, 15), false, Color.BLACK)
	draw_texture_rect(LOGO, Rect2(OS_TYTULU-350, 63, 700, 283), false)
	var g := Styl.paproc(Styl.ZLOTO, .91)
	draw_texture(g, Vector2(OS_TYTULU - 294, 340))
	draw_texture_rect(g, Rect2(OS_TYTULU + 152, 340, -142, 36), false)
	Styl.tekst(self, Vector2(OS_TYTULU-164, 365), "SZLAK POPIOŁU", 20, Styl.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, 328, Styl.kapitaliki())
	for x in [1, -1]:
		for y in [1, -1]:
			Styl.naroznik(self, Vector2(22 if x > 0 else 1578, 22 if y > 0 else 878), x, y)

func _maluj_iskry() -> void:
	var c := _iskry
	for p: Vector2 in [_blask, _zar]:
		var promien := 115.0 if p == _blask else 54.0
		c.draw_texture_rect(_pyl, Rect2(p-Vector2.ONE*promien, Vector2.ONE*promien*2), false, Color(1,.48,.10,.33*_nacisk))
		c.draw_texture_rect(_pyl, Rect2(p-Vector2(16,16), Vector2(32,32)), false, Color(1,.84,.32,.9*_nacisk))
	for i in range(74):
		var t := fposmod(_czas * (.035 + (i%7) * .007) + i * .658, 1)
		var p := Vector2(fposmod(i*187.2, 961) + 57*sin(t*4.2+i), 831 - t * (364 + i%6*87))
		if i < 21:
			p = _zar + Vector2(t*86 + 13*sin(i+t*7), -t*125)
		var a := sin(t*PI) * (.76+.23*cos(_czas*3+i)) * (.5 if i >= 21 else 1.0)
		c.draw_texture_rect(_pyl, Rect2(p-Vector2(7,7), Vector2(14,14)), false, Color(1,.39,.08,a*.57))
		c.draw_line(p, p+Vector2(1.3,-1.5-i%4), Color(1,.73,.3,a), .8+i%3*.36, true)
	if _wybrany:
		var j := _karty[_wybrany - 1]
		Styl.tytul(c, Vector2(411, 825), j.nazwa(), 27, Styl.PAPIER, .63)
		Styl.tekst(c, Vector2(126, 860), "%s   ·   Kliknij, by otworzyć kartę" % j.dane.sztuka, 16, Styl.ZLOTO, HORIZONTAL_ALIGNMENT_CENTER, 570, Styl.sans())
