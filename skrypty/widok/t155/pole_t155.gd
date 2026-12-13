extends "res://skrypty/widok/pole.gd"
## Nowe położenia zestawu F01. Dziedziczymy obsługę siatki, ruch, kamerę,
## wybór celów, sortowanie, cienie i zdarzenia oryginalnego pola.
const SZYK := [Vector2(106, 600), Vector2(292, 648), Vector2(488, 600), Vector2(692, 646)]
const ROZMIAR := [246.0, 268.0, 252.0, 274.0]
var portret: Jednostka
var podloze: GradientTexture2D

func _ready() -> void:
	super._ready()
	podloze = GradientTexture2D.new()
	podloze.width = 4
	podloze.height = 256
	podloze.fill_from = Vector2.ZERO
	podloze.fill_to = Vector2.DOWN
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.4, 0.74, 1.0])
	g.colors = PackedColorArray([Color("#05070800"), Color("#0507085b"), Color("#050708ff"), Color("#050708ff")])
	podloze.gradient = g

func pozycja(j: Jednostka) -> Vector2:
	var p: Vector2 = SZYK[j.slot]
	return p if j.bohater() else Vector2(1600.0 - p.x, p.y)

func wysokosc(j: Jednostka) -> float:
	return ROZMIAR[j.slot] * (1.08 if j.id == 5 else (1.05 if j.straznik else 1.0))

func ustaw(b: Bitwa, numer_pokoju: int, nakladka: Control) -> void:
	super.ustaw(b, numer_pokoju, nakladka)
	# Poziom terenu pod stopami jak w pokoju T/155. Ciemny dół uzupełnia HUD.
	tlo.position.y = -66
	tlo.modulate = Color(1.46, 1.46, 1.46, 1.0)
	for j: Jednostka in tabliczki:
		preload("res://skrypty/widok/t155/korona.gd").ustaw(aktorzy[j],j,wysokosc(j))
		var stara: Control = tabliczki[j]
		stara.hide()
		stara.queue_free()
		var nowa := Metryka.new()
		nowa.jednostka = j
		nowa.pole = self
		nakladka.add_child(nowa)
		tabliczki[j] = nowa
		nowa.position = nowa.pozycja_docelowa()
		nowa.odswiez()

# Podpis i zamiar należą do tego samego pola wyboru co model.
func jednostka_pod(p: Vector2) -> Jednostka:
	var z_modelu := super.jednostka_pod(p)
	if z_modelu:
		return z_modelu
	for j: Jednostka in tabliczki:
		if not j.zyje() and not zaznaczalne.has(j):
			continue
		var r := Rect2(tabliczki[j].position, Vector2(168, 71))
		if not j.bohater():
			r = r.grow_side(SIDE_TOP, 28)
		if r.has_point(p):
			return j
	return null

func zaznacz_portret(j: Jednostka) -> void:
	portret = j

func _draw() -> void:
	draw_texture_rect(podloze, Rect2(0, 602, 1600, 298), false)
	Styl.naroznik(self, Vector2(14, 886), 1, -1)
	Styl.naroznik(self, Vector2(1586, 886), -1, -1)
	for j: Jednostka in aktorzy:
		if not j.zyje() and not zaznaczalne.has(j):
			continue
		var cel := zaznaczalne.has(j)
		var wybrany_cel := cel and podswietlony == j
		if not cel and j != aktywny and j != portret:
			continue
		var barwa := Styl.ZLOTO if j == aktywny else Styl.SZALWIA
		if cel:
			barwa = Color("#f27749") if aktywny and aktywny.bohater() != j.bohater() else Styl.SKUPIENIE
		_sygnet(pozycja(j), minf(94, wysokosc(j) * .36), barwa, not cel or wybrany_cel)

## Urwane złocenia pod stopami, trzy nacięcia odpowiadają trzem kontaktom.
func _sygnet(p: Vector2, r: float, kolor: Color, mocny: bool) -> void:
	var t := 0.0 if Ustawienia.ogranicz_ruch else czas
	var a := .92 + .08*sin(t*3) if mocny else .45
	draw_set_transform(p,0,Vector2(1,.23))
	for i in 5:
		draw_circle(Vector2.ZERO, r-i*12, Color(kolor, a*.032))
	draw_arc(Vector2.ZERO, r, 0, TAU, 64, Color(kolor,a*.48), 2.4, true)
	for i in 3:
		var u := TAU*i/3.0 + t*.31
		draw_arc(Vector2.ZERO, r, u, u+1.37, 26, Color(kolor, a), 4.8, true)
	if mocny:
		draw_arc(Vector2.ZERO,r-7,0,PI,40,Color(kolor, .64),1.8,true)
	draw_set_transform(Vector2.ZERO)
	if mocny:
		var v := p + Vector2(0, r*.23 + 2.0)
		draw_colored_polygon(PackedVector2Array([v+Vector2(-10,0), v+Vector2(0,-6), v+Vector2(10,0), v+Vector2(0,6)]), Color("#13100e"))
		for x in [-16,0,16]:
			var s := Vector2(x, 0)
			var l := 5.5 if x == 0 else 2.7
			draw_set_transform(v+s, PI/4)
			draw_rect(Rect2(-l,-l,2*l,2*l),kolor, x != 0,1.5 if x == 0 else -1.0,true)
		draw_set_transform(Vector2.ZERO)

class Metryka extends Control:
	var jednostka: Jednostka
	var pole
	var slad := 1.0
	var czar := ""
	var cel := ""
	var ostatnie := ""
	var wskazany := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(168, 72)
		slad = jednostka.procent_zycia()

	func pozycja_docelowa() -> Vector2:
		return pole.pozycja(jednostka) - Vector2(84.0, pole.wysokosc(jednostka) + 71.0)

	func odswiez() -> void:
		czar = ""
		cel = ""
		var b: Bitwa = pole.bitwa
		var z: Dictionary = b.zamiary.get(jednostka, {})
		if not jednostka.bohater() and jednostka.zyje() and not z.is_empty():
			czar = b.czary(jednostka)[int(z.nr) - 1].nazwa
			if z.get("cel") != null:
				cel = z.cel.nazwa()
		queue_redraw()

	func _process(delta: float) -> void:
		var j := jednostka
		var a := 1.0 if j.zyje() else (0.6 if pole.zaznaczalne.has(j) else 0.0)
		modulate.a = move_toward(modulate.a, a, delta * 2.8)
		var hp := j.procent_zycia()
		var dawny := slad
		slad = maxf(hp, move_toward(slad, hp, delta * 0.42))
		var swiatlo := bool(pole.portret == j or pole.aktywny == j or (pole.podswietlony == j and pole.zaznaczalne.has(j)))
		var stan := "%d/%d/%d/%d" % [ceili(j.hp), roundi(j.sk), ceili(j.oslona), j.stany.size()]
		if not is_equal_approx(dawny, slad) or stan != ostatnie or wskazany != swiatlo:
			wskazany = swiatlo
			ostatnie = stan
			queue_redraw()

	func wiersz(t: String, y: float, px: int, kolor: Color, font: Font) -> void:
		while px > 11 and Styl.szerokosc(t, px, font) > 166.0:
			px -= 1
		Styl.tekst(self, Vector2(0, y), t, px, kolor, HORIZONTAL_ALIGNMENT_CENTER, 168.0, font, 5)

	func _draw() -> void:
		var j := jednostka
		var f := Styl.czcionka()
		if czar != "":
			wiersz(czar, -14, 16, Styl.ZLOTO, f)
			if not cel.is_empty():
				wiersz("→ " + cel, 0, 13, Styl.PAPIER, Styl.sans())
		var kolor := Styl.PAPIER if j.bohater() else Color("#ffcfaa")
		wiersz(j.nazwa(), 19, 20, Styl.SZALWIA if wskazany else kolor, f)
		Styl.rysuj_pasek(self, Rect2(21, 25, 126, 7), j.procent_zycia(), 2 if j.bohater() else 0, 1, true, slad)
		if j.oslona > 0.0:
			draw_rect(Rect2(21, 24, 126 * minf(j.oslona / maxf(1, j.stat("zycie")), 1), 3), Styl.OSLONA)
		var hp := "%d / %d" % [ceili(j.hp), roundi(j.stat("zycie"))]
		if j.oslona > 0.0:
			hp += "  +%d" % ceili(j.oslona)
		wiersz(hp, 49, 15, Styl.OSLONA if j.oslona > 0.0 else Styl.PAPIER, Styl.sans(true))
		if j.bohater():
			var fokus := clampf(j.sk / maxf(j.stat("skupienie"), 1.0), 0.0, 1.0)
			draw_rect(Rect2(34, 52, 100, 3), Color(0, 0, 0, 0.75))
			draw_rect(Rect2(34, 52, 100 * fokus, 3), Styl.SKUPIENIE)
		if not j.stany.is_empty():
			var k: String = j.stany.keys()[0]
			var s := Katalog.stan(k)
			var tekst := "%s %d" % [s.nazwa, int(j.stany[k])]
			if j.stany.size() > 1:
				tekst += "  +%d" % (j.stany.size()-1)
			wiersz(tekst, 69, 13, Styl.ZAR if s.get("negatywny", false) else Styl.SZALWIA, Styl.sans(true))
