extends Node2D
## Zbliżenie podczas czaru: tylko rzucający i cel, malarskie efekty F01
## z teatru, znaki QTE przy dłoni i liczby trafień.

const Obraz = preload("res://teatr/obraz.gd")
const TuszF01 = preload("res://skrypty/widok/tusz_f01.gd")

## Przesunięcia znaków QTE względem dłoni rzucającego (z areny przeglądarkowej).
const UKLADY := [
	[Vector2(93, -86), Vector2(185, 42), Vector2(90, 182), Vector2(271, -85)],
	[Vector2(78, 112), Vector2(205, 207), Vector2(253, 40), Vector2(142, -95)],
	[Vector2(158, 120), Vector2(78, -26), Vector2(195, -124), Vector2(291, 14)],
	[Vector2(89, 179), Vector2(215, 75), Vector2(110, -42), Vector2(264, -82)],
	[Vector2(131, -109), Vector2(263, 23), Vector2(189, 167), Vector2(56, 84)]]
const OSLONY := [[Vector2(118, -116), Vector2(210, 14), Vector2(102, 164)],
	[Vector2(141, 158), Vector2(210, 13), Vector2(104, -109)],
	[Vector2(219, -89), Vector2(116, 36), Vector2(229, 163)]]
const ZNAKI := {"press": "Naciśnij", "hold": "Trzymaj", "release": "Puść"}

var tlo := Sprite2D.new()
var obraz
var znaki := Znaki.new()
var malatura := preload("res://teatr/warianty.gd").new()
var liczby := Node2D.new()
var pokoj := 1
var akcja: Dictionary
var rytm: Rytm
var bohater_id := 1
var potwor_id := 5
var reakcje := ["none", "none", "none"]
var _czas_startu := 0.0
var _punkty: Dictionary = {}

func _ready() -> void:
	tlo.centered = false
	tlo.z_index = -30
	add_child(tlo)
	obraz = Obraz.new()
	add_child(obraz)
	liczby.z_index = 20
	add_child(liczby)
	znaki.z_index = 30
	znaki.zblizenie = self
	add_child(znaki)

func przygotuj(a: Dictionary, r: Rytm, numer_pokoju: int, lekko: bool) -> void:
	akcja = a
	rytm = r
	pokoj = numer_pokoju
	var tex: Texture2D = load("res://zasoby/tla/%02d.webp" % pokoj)
	tlo.texture = tex
	tlo.scale = Vector2(1600.0 / tex.get_width(), 900.0 / tex.get_height()) * 1.06
	tlo.position = Vector2(-48, -40)
	var kto: Jednostka = a.kto
	var cel: Jednostka = a.cel
	bohater_id = kto.id if kto.bohater() else cel.id
	potwor_id = cel.id if kto.bohater() else kto.id
	reakcje = ["none", "none", "none"]
	obraz.jakosc(lekko)
	_ustaw_obraz(0.0, 1.0, 0.0)
	for plotno: SubViewport in obraz.plotna:
		plotno.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	TuszF01.aktor(obraz.lewy)
	TuszF01.aktor(obraz.prawy)
	preload("res://skrypty/widok/t155/korona.gd").ustaw(obraz.prawy, cel if a.atak else kto, obraz.WYS[potwor_id-1])
	for c in liczby.get_children():
		c.queue_free()
	znaki.zacznij(a, r)

func _tryb() -> String:
	if akcja.atak:
		return "cast"
	return "dodge" if akcja.tryb == "unik" else "block"

func _ustaw_obraz(f: float, moc: float, czas: float) -> void:
	var kto: Jednostka = akcja.kto
	var oceny_kontaktow := [null, null, null]
	if not akcja.atak and rytm != null:
		oceny_kontaktow = rytm.oceny.duplicate()
	var bohater: Jednostka = kto if kto.bohater() else akcja.cel
	var potwor: Jednostka = akcja.cel if kto.bohater() else kto
	var skala := float(akcja.get("wariant", {}).get("skala", 1.0))
	obraz.ustaw(bohater_id, potwor_id, kto.id, int(akcja.nr), f, clampf(moc * skala, 0.0, 1.25), czas, pokoj,
		_tryb(), reakcje, oceny_kontaktow, bohater.zyje(), potwor.zyje())
	malatura.pokaz_akcje(obraz, get_parent().get("bitwa"), akcja, _tryb(), f, oceny_kontaktow)
	_punkty = obraz.punkty()

## Klatka widoku. f: klatka animacji, ms: zegar QTE.
func klatka(f: float, ms: float, czas: float) -> void:
	_ustaw_obraz(f, rytm.moc if akcja.atak else 1.0, czas)
	znaki.ms = ms
	znaki.f = f
	znaki.queue_redraw()

func punkt(strona: String, nazwa: String) -> Vector2:
	var p: Dictionary = _punkty.get(strona, {})
	if p.has(nazwa):
		return Vector2(p[nazwa][0], p[nazwa][1])
	return Vector2(400, 380) if strona == "hero" else Vector2(1200, 380)

## Zapis reakcji kontaktu i liczby nad głowami.
func trafienie(i: int, w: Dictionary) -> void:
	var atak: bool = akcja.atak
	if atak:
		reakcje[i] = "dodge" if w.uwaga == "Unik" else "hit"
	else:
		var odparte: bool = w.uwaga in ["Obrona", "Unik"]
		reakcje[i] = ("block" if akcja.tryb == "obrona" else "dodge") if odparte else "hit"
	var cel_str := "foe" if atak else "hero"
	var rzuc_str := "hero" if atak else "foe"
	var znak := 1.0 if atak else -1.0
	var p := punkt(cel_str, "piers") + Vector2(znak * (102 + i * 26), -105 + i * 49)
	var s := punkt(rzuc_str, "piers")
	if w.uwaga != "":
		_liczba(p + Vector2(0, -40), w.uwaga, Color("#cfe6ff"), 26)
	if w.obrazenia > 0:
		_liczba(p, ("−%d!" if w.kryt else "−%d") % roundi(w.obrazenia), Color("#ffcf5a") if w.kryt else Color("#ff6a5e"), 40 if w.kryt else 34)
	if w.utrata > 0:
		_liczba(p + Vector2(0, 46), "−%d osł." % roundi(w.utrata), Styl.OSLONA, 22)
	if w.kontra > 0:
		_liczba(s + Vector2(-znak * 140, -10), "−%d" % roundi(w.kontra), Color("#ff6a5e"), 30)
	if w.oslona > 0:
		_liczba(s + Vector2(-znak * 130, 40), "+%d osł." % roundi(w.oslona), Styl.OSLONA, 24)
	if w.leczenie > 0:
		_liczba(s + Vector2(-znak * 125, -32), "+%d" % roundi(w.leczenie), Color("#8fe39b"), 30)
	if w.rozprysk > 0:
		_liczba(p + Vector2(znak * 62, 80), "Rozprysk −%d" % roundi(w.rozprysk), Color("#ffa070"), 20)

func _liczba(p: Vector2, tekst: String, kolor: Color, rozmiar: int) -> void:
	var l := Styl.napis(tekst, rozmiar, kolor, true)
	l.add_theme_constant_override("outline_size", 7)
	var szer := maxf(120, Styl.szerokosc(tekst, rozmiar, Styl.czcionka(true)) + 12)
	l.position = Vector2(clampf(p.x-szer*.5, 80,1520-szer),clampf(p.y-20, 117, 666))
	l.size = Vector2(szer, 40)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.pivot_offset = Vector2(szer*.5, 20)
	l.scale = Vector2(0.6, 0.6)
	liczby.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "scale", Vector2.ONE * 1.1, 0.12).set_trans(Tween.TRANS_BACK)
	tw.tween_property(l, "scale", Vector2.ONE, 0.1)
	tw.parallel().tween_property(l, "position:y", l.position.y - 46, 1.1).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.35)
	tw.tween_callback(l.queue_free)

## Warstwa znaków QTE: kręgi zbiegające się do obwódki w rytmie czaru.
class Znaki extends Node2D:
	var zblizenie
	var akcja: Dictionary
	var rytm: Rytm
	var uklad: Array = []
	var ms := 0.0
	var f := 0.0
	var _zrobione: Dictionary = {}
	var _blyski: Array = []
	var _podpis := ""
	var _podpis_do := 0.0
	var kolor := Color.WHITE

	func zacznij(a: Dictionary, r: Rytm) -> void:
		akcja = a
		rytm = r
		_zrobione.clear()
		_blyski.clear()
		_podpis = ""
		var kto: Jednostka = a.kto
		var n := int(a.nr)
		if a.atak:
			uklad = zblizenie.UKLADY[(n + kto.id - 2) % 5]
			kolor = Color(a.get("wariant", {}).get("pigment", Styl.kolor_postaci(kto.id)))
		else:
			uklad = zblizenie.OSLONY[1 if a.tryb == "unik" else (0 if n % 2 == 1 else 2)]
			kolor = Color("#7fddce") if a.tryb == "unik" else Styl.kolor_postaci(a.cel.id)

	func ocena(wiersz: Dictionary) -> void:
		_zrobione[wiersz.i] = ms
		_blyski.append({"i": wiersz.i, "od": ms, "ocena": wiersz.grade})
		var szczegol: String
		if wiersz.reason == "late": szczegol = "brak reakcji"
		elif wiersz.reason == "key": szczegol = "zły klawisz"
		elif wiersz.reason == "early": szczegol = "za krótko"
		else: szczegol = ("%+d ms" % wiersz.offset)
		_podpis = "%s · %s" % [Styl.NAZWY_OCEN[wiersz.grade], szczegol]
		_podpis_do = ms + 620

	func _kotwica() -> Vector2:
		if akcja.atak:
			return zblizenie.punkt("hero", "dlon")
		return zblizenie.punkt("hero", "piers")

	func _draw() -> void:
		if rytm == null:
			return
		var otwarte: bool = akcja.atak or f >= float(akcja.czar.t[4]) - 61.0
		var f_txt := Styl.czcionka(true)
		var k := _kotwica()
		var pierwszy := rytm.aktywny(ms)
		var czeka := rytm.czeka_na_puszczenie(ms)
		if otwarte:
			for i in range(rytm.kroki.size()):
				var s: Dictionary = rytm.kroki[i]
				var p: Vector2 = k + uklad[i] * Vector2(1.0, 0.9)
				p.x = clampf(p.x, 70, 1530)
				p.y = clampf(p.y, 120, 760)
				var koniec: bool = rytm.oceny[i] != null and not (czeka and i == 3)
				var alfa := 0.5
				if i == pierwszy: alfa = 1.0
				if koniec:
					alfa = clampf(1.0 - (ms - float(_zrobione.get(i, ms)) - 115.0) / 190.0, 0.0, 1.0)
				if alfa <= 0.01:
					continue
				var aktywny := i == pierwszy
				var do_chwili: float = s.at - ms
				var okno: float = maxf(s.at - s.from, 1.0)
				var postep := clampf(1.0 - do_chwili / okno, 0.0, 1.0)
				var trzyma := rytm.trzyma(ms) and i == 1
				var na_czas := aktywny and absf(do_chwili) <= rytm.okno_perfect
				var c := kolor
				c.a = alfa
				draw_circle(p, 47, Color(0.03, 0.025, 0.02, 0.62 * alfa))
				draw_arc(p, 45, 0, TAU, 72, Color(1, 0.93, 0.78, 0.85 * alfa), 2.5, true)
				draw_arc(p, 39, 0, TAU, 72, Color(c, 0.35 * alfa), 1.2, true)
				if na_czas:
					draw_circle(p, 44, Color(c, 0.28))
				if aktywny and ms >= s.from and not trzyma and not czeka:
					var r := 45.0 * (1.0 + (1.0 - postep) * 0.94)
					draw_arc(p, r, -2.2, -0.9, 32, Color(c, 0.95), 4.0, true)
					draw_arc(p, r, 0.9, 2.2, 32, Color(c, 0.95), 4.0, true)
					draw_arc(p, r, PI - 0.6, PI + 0.6, 24, Color(c, 0.6), 3.0, true)
				if trzyma:
					var u := clampf((ms - s.at) / maxf(rytm.trzymaj_do - s.at, 1.0), 0.0, 1.0)
					draw_arc(p, 45, -PI / 2, -PI / 2 + TAU * u, 64, Color(c, 1.0), 6.0, true)
				var rodzaj: String = s.kind
				if czeka and i == 3:
					rodzaj = "release" if rytm.wcisniety() else "hold"
				_glif(p + Vector2(0, -12), rodzaj, Color(1, 0.96, 0.86, alfa))
				var etyk := Rytm.etykieta(s.key)
				draw_string_outline(f_txt, p + Vector2(-40, 26), etyk, HORIZONTAL_ALIGNMENT_CENTER, 80, 22, 5, Color(0, 0, 0, alfa))
				draw_string(f_txt, p + Vector2(-40, 26), etyk, HORIZONTAL_ALIGNMENT_CENTER, 80, 22, Color(1, 0.95, 0.82, alfa))
			for b in _blyski:
				var t := (ms - float(b.od)) / 420.0
				if t > 1.0:
					continue
				var p2: Vector2 = k + uklad[b.i] * Vector2(1.0, 0.9)
				var cc: Color = Styl.OCENY[b.ocena]
				draw_arc(p2, 45 + 40 * t, 0, TAU, 64, Color(cc, 1.0 - t), 5.0 * (1.0 - t) + 1.0, true)
		# Pasek nad sceną: nazwa, oceny, podpowiedź, moc.
		var srodek := Vector2(800, 92)
		var tytul: String = akcja.czar.nazwa if akcja.atak else "%s  ·  %s" % [akcja.obrona.nazwa, akcja.czar.nazwa]
		var wariant: Dictionary = akcja.get("wariant", {})
		if wariant.has("nazwa"):
			tytul += "  ·  " + String(wariant.nazwa)
		var kto: Jednostka = akcja.kto
		draw_string_outline(Styl.czcionka(), srodek + Vector2(-400, -34), kto.nazwa().to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 800, 16, 4, Color(0, 0, 0, 0.9))
		draw_string(Styl.czcionka(), srodek + Vector2(-400, -34), kto.nazwa().to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 800, 16, Styl.ZLOTO)
		draw_string_outline(f_txt, srodek + Vector2(-500, 0), tytul, HORIZONTAL_ALIGNMENT_CENTER, 1000, 38, 8, Color(0, 0, 0, 0.9))
		draw_string(f_txt, srodek + Vector2(-500, 0), tytul, HORIZONTAL_ALIGNMENT_CENTER, 1000, 38, Styl.PERGAMIN)
		var n := rytm.kroki.size()
		for i in range(n):
			var x := 800.0 + (i - (n - 1) * 0.5) * 30.0
			var o: Variant = rytm.oceny[i]
			var cc: Color = Color(1, 1, 1, 0.25) if o == null else Styl.OCENY[o]
			draw_circle(Vector2(x, 118), 8, Color(0, 0, 0, 0.7))
			draw_circle(Vector2(x, 118), 6, cc)
		var podpowiedz := ""
		if ms < _podpis_do:
			podpowiedz = _podpis
		elif pierwszy >= 0 and pierwszy < n:
			var s2: Dictionary = rytm.kroki[pierwszy]
			podpowiedz = "%s %s" % [zblizenie.ZNAKI[s2.kind], Rytm.etykieta(s2.key)]
		if czeka:
			podpowiedz = "Puść Spację" if rytm.wcisniety() else "Naciśnij i puść Spację"
		if rytm.trzyma(ms):
			podpowiedz = "Trzymaj " + Rytm.etykieta(rytm.kroki[1].key)
		if not akcja.atak and not otwarte:
			podpowiedz = "Przygotuj się"
		var moc := "Moc %d%%" % roundi(rytm.moc * 100) if akcja.atak else "Odparte %d z 3" % akcja.odparte
		var linia := podpowiedz + ("    ·    " if podpowiedz != "" else "") + moc
		draw_string_outline(Styl.czcionka(), Vector2(300, 154), linia, HORIZONTAL_ALIGNMENT_CENTER, 1000, 22, 5, Color(0, 0, 0, 0.9))
		draw_string(Styl.czcionka(), Vector2(300, 154), linia, HORIZONTAL_ALIGNMENT_CENTER, 1000, 22, Color(1, 0.93, 0.78))

	func _glif(p: Vector2, rodzaj: String, c: Color) -> void:
		var punkty := PackedVector2Array()
		match rodzaj:
			"press":
				punkty = [Vector2(-7, -4), Vector2(0, 3), Vector2(7, -4)]
				draw_polyline(_przesun(punkty, p), c, 3.0, true)
			"hold":
				draw_line(p + Vector2(0, -8), p + Vector2(0, 3), c, 3.0, true)
				draw_polyline(_przesun([Vector2(-6, -2), Vector2(0, 4), Vector2(6, -2)], p), c, 3.0, true)
				draw_line(p + Vector2(-8, 8), p + Vector2(8, 8), c, 3.0, true)
			"release":
				draw_line(p + Vector2(0, 7), p + Vector2(0, -4), c, 3.0, true)
				draw_polyline(_przesun([Vector2(-6, 1), Vector2(0, -5), Vector2(6, 1)], p), c, 3.0, true)
				draw_line(p + Vector2(-8, -9), p + Vector2(8, -9), c, 3.0, true)

	func _przesun(pkt: PackedVector2Array, o: Vector2) -> PackedVector2Array:
		var w := PackedVector2Array()
		for q in pkt:
			w.append(q + o)
		return w
