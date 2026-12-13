extends Node2D
## Pole bitwy widziane z oddali: tło pokoju, ośmioro aktorów w szyku,
## tabliczki zdrowia, zamiary potworów i zaznaczanie celów.

signal klik(j: Jednostka)
signal najechano(j: Jednostka)

const TuszF01 = preload("res://skrypty/widok/tusz_f01.gd")
const AktorPola = preload("res://skrypty/widok/aktor_pola.gd")
const Odruch = preload("res://teatr/odruch.gd")

## Pozycje stóp (x, y) i wysokość postaci dla pól 0–3. Bohaterowie po lewej.
const POLA_BOHATEROW := [Vector2(118, 662), Vector2(292, 716), Vector2(492, 664), Vector2(652, 722)]
const WYSOKOSC := [262.0, 290.0, 266.0, 294.0]

var bitwa: Bitwa
var pokoj := 1
var tlo := Sprite2D.new()
var warstwa := Node2D.new()
var aktorzy: Dictionary = {}   ## Jednostka -> AktorPola
var ruchy: Dictionary = {}     ## Jednostka -> Odruch
var cienie: Dictionary = {}
var tabliczki: Dictionary = {} ## Jednostka -> Control
var zaznaczalne: Array = []
var wybrany: Jednostka
var podswietlony: Jednostka
var _pod_mysza: Jednostka
var aktywny: Jednostka
var czas := 0.0
var _klatka := 0
var _zadania: Array = []
var hud_warstwa: Control

func _ready() -> void:
	tlo.centered = false
	tlo.z_index = -20
	add_child(tlo)
	add_child(warstwa)
	warstwa.y_sort_enabled = true

func ustaw(b: Bitwa, numer_pokoju: int, nakladka: Control) -> void:
	bitwa = b
	pokoj = numer_pokoju
	hud_warstwa = nakladka
	var tex: Texture2D = load("res://zasoby/tla/%02d.webp" % pokoj)
	tlo.texture = tex
	tlo.scale = Vector2(1600.0 / tex.get_width(), 900.0 / tex.get_height())
	for c in warstwa.get_children():
		c.queue_free()
	for t in tabliczki.values():
		t.queue_free()
	aktorzy.clear(); ruchy.clear(); cienie.clear(); tabliczki.clear()
	for j in b.wszyscy():
		var a = AktorPola.new()
		var p := pozycja(j)
		a.ustaw(j.id, wysokosc(j))
		a.position = p
		var cien := Cien.new()
		cien.promien = wysokosc(j) * 0.36
		cien.position = p
		cien.z_index = -1
		add_child(cien)
		cienie[j] = cien
		warstwa.add_child(a)
		TuszF01.aktor(a)
		aktorzy[j] = a
		ruchy[j] = Odruch.new()
		var t := Tabliczka.new()
		t.jednostka = j
		t.pole = self
		hud_warstwa.add_child(t)
		tabliczki[j] = t
	odswiez()

static func pozycja_pola(bohater: bool, slot: int) -> Vector2:
	var p: Vector2 = POLA_BOHATEROW[slot]
	return p if bohater else Vector2(1600.0 - p.x, p.y)

func pozycja(j: Jednostka) -> Vector2:
	return pozycja_pola(j.bohater(), j.slot)

func wysokosc(j: Jednostka) -> float:
	return WYSOKOSC[j.slot] * (1.08 if j.id == 5 else 1.0)

## Prostokąt kliknięcia wokół postaci (w układzie pola).
func obszar(j: Jednostka) -> Rect2:
	var p := pozycja(j)
	var h := wysokosc(j)
	return Rect2(p.x - h * 0.3, p.y - h, h * 0.6, h)

func punkt(j: Jednostka, nazwa: String) -> Vector2:
	var a = aktorzy.get(j)
	if a == null:
		return pozycja(j)
	return a.position + a.punkt(nazwa)

func odswiez() -> void:
	for t in tabliczki.values():
		t.odswiez()

func _process(delta: float) -> void:
	if not visible:
		return
	czas += delta
	_klatka += 1
	# Co drugą klatkę liczymy ruch czworga aktorów (każdy ma 30 Hz).
	var lista: Array = []
	var i := 0
	for j in aktorzy:
		if (i + _klatka) % 2 == 0:
			var r = ruchy[j]
			var v: PackedFloat32Array = r.oblicz(j.id, {}, 0.0, 1.0, "none", [], [], czas, j.zyje())
			lista.append([aktorzy[j], v, j])
		i += 1
	if not lista.is_empty():
		var zadanie := WorkerThreadPool.add_group_task(func(k: int) -> void: lista[k][0].policz(lista[k][1]), lista.size())
		WorkerThreadPool.wait_for_group_task_completion(zadanie)
		for wpis in lista:
			wpis[0].zastosuj()
			var a = wpis[0]
			var r = ruchy[wpis[2]]
			a.modulate.a = r.alfa
			cienie[wpis[2]].modulate.a = r.alfa
	for j in aktorzy:
		var a = aktorzy[j]
		var jasny: bool = zaznaczalne.is_empty() or zaznaczalne.has(j) or j == aktywny
		var cel := Color(1, 1, 1, a.modulate.a)
		if not jasny:
			cel = Color(0.45, 0.43, 0.42, a.modulate.a)
		if j == podswietlony and zaznaczalne.has(j):
			cel = Color(1.25, 1.12, 0.95, a.modulate.a)
		a.self_modulate = a.self_modulate.lerp(cel, minf(1.0, delta * 10.0))
	for t in tabliczki.values():
		t.position = t.pozycja_docelowa()
	queue_redraw()

func _draw() -> void:
	# Znacznik aktywnej postaci i możliwych celów pod stopami.
	for j in aktorzy:
		if not j.zyje() and not zaznaczalne.has(j):
			continue
		var p := pozycja(j)
		var r := wysokosc(j) * 0.34
		if j == aktywny:
			_elipsa(p, r * 1.08, Color(1.0, 0.84, 0.45, 0.85 + 0.15 * sin(czas * 4.0)), 3.0)
		if zaznaczalne.has(j):
			var c := Color(0.95, 0.35, 0.3, 0.75) if j == podswietlony else Color(0.9, 0.55, 0.4, 0.4)
			_elipsa(p, r, c, 2.5)

func _elipsa(srodek: Vector2, r: float, kolor: Color, grubosc: float) -> void:
	draw_set_transform(srodek, 0.0, Vector2(1.0, 0.26))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 64, kolor, grubosc / 0.26 * 0.35, true)
	draw_set_transform(Vector2.ZERO)

func jednostka_pod(p: Vector2) -> Jednostka:
	var najblizszy: Jednostka = null
	var dystans := INF
	for j in aktorzy:
		if not j.zyje() and not zaznaczalne.has(j):
			continue
		var o := obszar(j)
		if o.has_point(p):
			var d := absf(p.x - o.get_center().x)
			if d < dystans:
				dystans = d
				najblizszy = j
	return najblizszy

func _unhandled_input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventMouseMotion:
		var j := jednostka_pod(get_global_mouse_position())
		# Najechanie na tło usuwa opis, ale nie wybór klawiaturą.
		if j != _pod_mysza or (j and j != podswietlony and zaznaczalne.has(j)):
			_pod_mysza = j
			if zaznaczalne.is_empty() or zaznaczalne.has(j):
				podswietlony = j
			najechano.emit(j)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var j := jednostka_pod(get_global_mouse_position())
		if j != null:
			klik.emit(j)
			get_viewport().set_input_as_handled()

## Cień kontaktowy pod stopami.
class Cien extends Node2D:
	var promien := 80.0
	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.22))
		for k in range(10):
			draw_circle(Vector2.ZERO, promien * (1.0 - k * 0.08), Color(0.01, 0.008, 0.006, 0.07))
		draw_set_transform(Vector2.ZERO)

## Tabliczka nad postacią: imię, zdrowie, osłona, skupienie, stany, zamiar.
class Tabliczka extends Control:
	var jednostka: Jednostka
	var pole
	var _hp := 1.0
	var _zamiar := ""
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(150, 64)
	func pozycja_docelowa() -> Vector2:
		var p: Vector2 = pole.pozycja(jednostka)
		var h: float = pole.wysokosc(jednostka)
		return Vector2(p.x - size.x * 0.5, p.y - h - 58)
	func odswiez() -> void:
		var b: Bitwa = pole.bitwa
		_zamiar = ""
		if not jednostka.bohater() and jednostka.zyje() and b.zamiary.has(jednostka):
			var z: Dictionary = b.zamiary[jednostka]
			if not z.is_empty():
				var c: Dictionary = b.czary(jednostka)[z.nr - 1]
				_zamiar = "%s → %s" % [c.nazwa, z.cel.nazwa()]
		queue_redraw()
	func _process(delta: float) -> void:
		_hp = lerpf(_hp, jednostka.procent_zycia(), minf(1.0, delta * 6.0))
		# Polegli znikają; pozostają w półcieniu, gdy można ich wskrzesić.
		var cel_a := 1.0 if jednostka.zyje() else (0.6 if pole.zaznaczalne.has(jednostka) else 0.0)
		modulate.a = move_toward(modulate.a, cel_a, delta * 1.5)
		queue_redraw()
	func _draw() -> void:
		var f := Styl.czcionka(true)
		var j := jednostka
		var w := size.x
		draw_string_outline(f, Vector2(0, 14), j.nazwa(), HORIZONTAL_ALIGNMENT_CENTER, w, 17, 5, Color(0, 0, 0, 0.9))
		draw_string(f, Vector2(0, 14), j.nazwa(), HORIZONTAL_ALIGNMENT_CENTER, w, 17, Styl.kolor_postaci(j.id).lightened(0.25))
		var y := 22.0
		draw_rect(Rect2(8, y, w - 16, 11), Color(0, 0, 0, 0.75))
		draw_rect(Rect2(9, y + 1, (w - 18) * clampf(_hp, 0, 1), 9), Styl.KREW)
		draw_rect(Rect2(9, y + 1, (w - 18) * clampf(j.procent_zycia(), 0, 1), 9), Styl.KREW.lightened(0.15))
		if j.oslona > 0:
			var o := clampf(j.oslona / j.stat("zycie"), 0, 1)
			draw_rect(Rect2(9, y + 1, (w - 18) * o, 4), Styl.OSLONA)
		var tekst := "%d / %d" % [roundi(j.hp), roundi(j.stat("zycie"))]
		draw_string(Styl.czcionka(), Vector2(0, y + 10), tekst, HORIZONTAL_ALIGNMENT_CENTER, w, 12, Color(1, 1, 1, 0.95))
		y += 14
		if j.bohater():
			var sk := clampf(j.sk / maxf(j.stat("skupienie"), 1), 0, 1)
			draw_rect(Rect2(8, y, w - 16, 6), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(9, y + 1, (w - 18) * sk, 4), Styl.SKUPIENIE)
			y += 8
		var x := 8.0
		for k in j.stany:
			var s := Katalog.stan(k)
			var c := Color("#d36b6b") if s.get("negatywny", false) else Color("#8fd0a0")
			var napis: String = String(s.nazwa).substr(0, 4)
			draw_string_outline(Styl.czcionka(), Vector2(x, y + 13), napis, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.9))
			draw_string(Styl.czcionka(), Vector2(x, y + 13), napis, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, c)
			x += 38
		if _zamiar != "":
			# Zamiar mieści się nad tabliczką: czcionka maleje, by nie zachodzić na sąsiada.
			var rozmiar := 14
			while rozmiar > 10 and Styl.czcionka().get_string_size(_zamiar, HORIZONTAL_ALIGNMENT_LEFT, -1, rozmiar).x > w + 24:
				rozmiar -= 1
			draw_string_outline(Styl.czcionka(), Vector2(-12, -6), _zamiar, HORIZONTAL_ALIGNMENT_CENTER, w + 24, rozmiar, 4, Color(0, 0, 0, 0.9))
			draw_string(Styl.czcionka(), Vector2(-12, -6), _zamiar, HORIZONTAL_ALIGNMENT_CENTER, w + 24, rozmiar, Color("#f0b080"))
