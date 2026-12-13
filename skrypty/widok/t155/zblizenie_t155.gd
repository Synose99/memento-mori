extends "res://skrypty/widok/zblizenie.gd"
## Wariant T/155 zbliżenia. Podmiana widoku zachowuje teatr,
## zegar, rozliczanie kontaktów i sygnały dźwiękowe bieżącej wersji gry.

const Baza = preload("res://skrypty/widok/zblizenie.gd")


func _ready() -> void:
	# Baza tworzy Znaki przed _ready, ale dopiero w _ready dołącza je do sceny.
	znaki.free()
	znaki = Pieczecie.new()
	super._ready()


class Pieczecie extends Baza.Znaki:
	## Oś F01 w zbliżeniu leży w (400, 735). Strefy wolne od dłoni
	## i twarzy znajdują się po dwóch stronach sylwetki bohatera.
	const OS_POSTACI := 400.0
	const ZLOTY := Color("#f3c67d")
	const KREM := Color("#fff1d2")
	const OBRYS := Color("#171419")
	const NASTEPNY := Color("#a5c7c9")
	const LEWA := Vector2(157, 423)
	const PRAWA := Vector2(664, 423)
	var _rama: Texture2D
	var _barwa := Color.WHITE
	var _klawisze: Array[String] = []
	var _szerokosci: Array[float] = []
	var _szerokosc_linii := 0.0
	var _tytul := ""
	var _podtytul := ""
	var _stopien := ""
	var _ostatni: Dictionary = {}


	func zacznij(a: Dictionary, r: Rytm) -> void:
		super.zacznij(a, r)
		ms = 0.0
		f = 0.0
		_podpis_do = 0.0
		_ostatni = {}
		_stopien = ""
		var wariant: Dictionary = a.get("wariant", {})
		var nr_ramy := 0
		if a.atak:
			_tytul = str(a.czar.nazwa)
			_podtytul = str(wariant.get("nazwa", ""))
		else:
			_tytul = str(a.obrona.nazwa)
			_podtytul = "Przeciw · " + str(a.czar.nazwa)
			nr_ramy = int(Styl.OBRECZE_OBRON.get(a.obrona.get("id", ""), 2))
		_rama = Styl.ikona("kregi.%d" % nr_ramy)
		# Ciemny pigment zachowujemy na wewnętrznej krawędzi. Łuki muszą
		# pozostać jasne także przy granatowych i fioletowych augmentach.
		_barwa = kolor.lerp(KREM, 0.42 if kolor.get_luminance() < 0.32 else 0.23)
		_klawisze.clear()
		_szerokosci.clear()
		_szerokosc_linii = 0.0
		for krok: Dictionary in r.kroki:
			var tekst := Rytm.etykieta(str(krok.key))
			if krok.kind == "release":
				tekst += " ↑"
			elif krok.kind == "hold":
				tekst += " ↓"
			var szer := maxf(24.0, Styl.szerokosc(tekst, 19, Styl.sans(true)) + 6.0)
			_klawisze.append(tekst)
			_szerokosci.append(szer)
			_szerokosc_linii += szer
		_szerokosc_linii += 26.0 * (_klawisze.size() - 1)
		queue_redraw()


	func ocena(wiersz: Dictionary) -> void:
		super.ocena(wiersz)
		_ostatni = wiersz
		_stopien = str(wiersz.grade)


	# W przerwie między oknami widać już następny klawisz. Łuki ruszają
	# dopiero od kroki[i].from, dokładnie w chwili otwarcia wejścia.
	func _biezacy() -> int:
		if rytm.trzyma(ms):
			return 1
		var teraz := rytm.aktywny(ms)
		if teraz >= 0:
			return teraz
		for i in range(rytm.kroki.size()):
			if rytm.oceny[i] == null:
				return i
		return -1


	func _draw() -> void:
		if rytm == null:
			return
		var i := _biezacy()
		_naglowek(i)
		var przygotowanie: bool = not akcja.atak and f < float(akcja.czar.t[4]) - 61.0
		if i >= 0 and not przygotowanie:
			if i + 1 < rytm.kroki.size():
				_znak(i + 1, LEWA, false)
			_znak(i, PRAWA, true)
		# Rozbłysk jest niezależny od nadejścia kolejnego znaku.
		for efekt: Dictionary in _blyski:
			var t := (ms - float(efekt.od)) / 330.0
			if t >= 0.0 and t < 1.0:
				var c: Color = Styl.OCENY[efekt.ocena]
				draw_arc(PRAWA, 45.0 + 29.0 * t, 0.0, TAU, 56, Color(c, 0.85 * (1.0 - t)), 4.0 - 3.0 * t, true)
		_stopka(i, przygotowanie)


	func _naglowek(aktywny: int) -> void:
		var px := 31 if Styl.szerokosc(_tytul, 31) < 510.0 else 26
		var y := 130.0
		if not _podtytul.is_empty():
			_napis(Vector2(OS_POSTACI, 87), _podtytul, 17, Styl.ZLOTO, Styl.sans(true), 640.0)
		Styl.tytul(self, Vector2(OS_POSTACI, y), _tytul, px, KREM, 0.54)
		var x := OS_POSTACI - _szerokosc_linii * 0.5
		for i in range(_klawisze.size()):
			var szer := _szerokosci[i]
			var srodek := x + szer * 0.5
			var c := Color("#d6d4c8")
			var ocena_kroku: Variant = rytm.oceny[i]
			if i == aktywny:
				c = KREM
				_kreska(Vector2(srodek, y + 55.0), szer * 0.65, _barwa, 2.4)
			elif ocena_kroku != null:
				c = Styl.OCENY[ocena_kroku]
				_romb(Vector2(srodek, y + 55.0), 3.2, c)
			_napis(Vector2(srodek, y + 45.0), _klawisze[i], 19, c, Styl.sans(true), szer)
			if i < _klawisze.size() - 1:
				_kreska(Vector2(x + szer + 13, y + 38.0), 8.0, Styl.ZLOTO, 1.0)
			x += szer + 26.0


	func _znak(i: int, p: Vector2, teraz: bool) -> void:
		var krok: Dictionary = rytm.kroki[i]
		var at := float(krok.at)
		var start := float(krok.from)
		var otwarty := ms >= start
		var przytrzymany := teraz and i == 1 and rytm.trzyma(ms)
		var koniec := teraz and rytm.czeka_na_puszczenie(ms)
		var puszczenie: bool = akcja.atak and i == 3
		var bez_chwytu: bool = puszczenie and teraz and not rytm.wcisniety() and rytm.auto == "manual"
		var w_oknie := teraz and otwarty and not przytrzymany and not koniec and absf(at - ms) <= rytm.okno_perfect
		var r := 45.0 if teraz else 35.0
		var c := _barwa if teraz else NASTEPNY
		var alfa := 1.0 if teraz else 0.76
		if teraz:
			for n in range(4):
				draw_circle(p, r + 5.0 + 6.0 * n, Color(kolor, 0.11 if w_oknie else 0.042), true, -1.0, true)
		draw_circle(p + Vector2(0, 3), r + 1.0, Color(0.01, 0.015, 0.01, 0.65 * alfa), true, -1.0, true)
		draw_circle(p, r - 3.0, Color(0.026, 0.046, 0.05, 0.92 * alfa), true, -1.0, true)
		if w_oknie:
			draw_circle(p, r - 5.0, Color(c, 0.23), true, -1.0, true)
		var promien_ramy := r * 1.1
		if _rama != null:
			draw_texture_rect(_rama, Rect2(p - Vector2.ONE * promien_ramy, Vector2.ONE * promien_ramy * 2.0), false, Color(Color.WHITE, alfa))
		draw_arc(p, r - 6, 0.0, TAU, 64, Color(c, alfa * 0.64), 1.15, true)
		for j in range(24):
			var dir := Vector2.from_angle(j * TAU / 24.0)
			var q := p + dir * (r + 3.0)
			if j % 6 == 0:
				_romb(q + dir * 4.0, 3.2 if teraz else 2.3, Color(c, alfa))
			else:
				draw_line(q - dir * 2, q, Color(c, 0.6 * alfa), 1.0, true)
		if przytrzymany:
			var u := clampf((ms - at) / maxf(1.0, rytm.trzymaj_do - at), 0.0, 1.0)
			draw_arc(p, r, -PI * 0.5, TAU * u - PI * 0.5, 68, Color(c, 0.97), 5.0, true)
		elif teraz and otwarty and not koniec:
			var reszta := clampf((at - ms) / maxf(at - start, 1.0), 0.0, 1.0)
			var promien := r * (1.0 + 0.60 * reszta)
			for j in range(2):
				var kat := float(j) * PI
				draw_arc(p, promien, kat - 1.21, kat + 1.21, 36, Color(OBRYS, 0.84), 7.0, true)
				draw_arc(p, promien, kat - 1.21, kat + 1.21, 36, KREM if w_oknie else c, 3.8, true)
		var etykieta := Rytm.etykieta(str(krok.key))
		var duzy := etykieta.length() == 1
		var rozmiar := (35 if teraz else 28) if duzy else (19 if teraz else 15)
		var ff := Styl.czcionka(true) if duzy else Styl.sans(true)
		_napis(p + Vector2(0, 8 if duzy else 3), etykieta, rozmiar, Color(KREM, alfa), ff, r * 2.0)
		var glif := "hold" if bez_chwytu else str(krok.kind)
		if przytrzymany or (teraz and puszczenie and not otwarty and not bez_chwytu):
			for x in [-3.0, 3.0]:
				draw_line(p + Vector2(x, 16), p + Vector2(x, 25), c, 2.5, true)
		else:
			_glif(p + Vector2(0, r * 0.48), glif, Color(c, alfa))
		var et := "Potem"
		if teraz:
			if bez_chwytu:
				et = "Chwyć i puść"
			elif przytrzymany or (puszczenie and not otwarty):
				et = "Trzymaj"
			elif not otwarty:
				et = "Przygotuj"
			else:
				et = str(Baza.ZNAKI[krok.kind])
		var txt := p + Vector2(0, 104 if teraz else 84)
		var szer := Styl.szerokosc(et, 18, Styl.sans(true))
		draw_rect(Rect2(txt - Vector2(szer * 0.5 + 9.0, 23), Vector2(szer + 18, 32)), Color(0.02, 0.035, 0.035, 0.69 * alfa))
		_napis(txt, et, 18, Color(KREM, alfa), Styl.sans(true), 180.0)


	func _stopka(i: int, przygotowanie: bool) -> void:
		var moc := "Moc %d%%" % roundi(rytm.moc * 100.0) if akcja.atak else "Odparte %d z 3" % int(akcja.odparte)
		if rytm.auto != "manual":
			moc += "   ·   Automat"
		var rada := ""
		if przygotowanie:
			rada = "Przygotuj się do obrony"
		elif i >= 0:
			if rytm.trzyma(ms):
				rada = "Trzymaj klawisz do wypełnienia obwodu"
			elif akcja.atak and i == 3:
				rada = "Puść Spację, gdy łuki dotkną obręczy"
				if not rytm.wcisniety() and rytm.auto == "manual":
					rada = "Naciśnij i puść Spację"
				elif rytm.czeka_na_puszczenie(ms):
					rada = "Puść Spację"
			else:
				rada = "Naciśnij, gdy łuki dotkną obręczy"
		if not _ostatni.is_empty() and (ms < _podpis_do or i < 0):
			var c: Color = Styl.OCENY[_stopien]
			_napis(Vector2(OS_POSTACI, 773), _podpis, 23, c, Styl.czcionka(true), 620.0)
			_kreska(Vector2(OS_POSTACI, 786), 93, c, 2.0)
			draw_line(Vector2(OS_POSTACI, 781), Vector2(OS_POSTACI, 791), KREM, 1.0, true)
			if str(_ostatni.reason) == "":
				var delta := clampf(float(_ostatni.offset) / maxf(rytm.okno_good * 1.2, 1.0), -1.0, 1.0)
				_romb(Vector2(OS_POSTACI + 88 * delta, 786), 4.3, c)
		if not rada.is_empty() and rytm.auto == "manual":
			_napis(Vector2(OS_POSTACI, 817), rada, 18, KREM, Styl.sans(true), 690.0)
		_napis(Vector2(OS_POSTACI, 851), moc, 17, Styl.ZLOTO, Styl.sans(), 640.0)


	func _kreska(p: Vector2, polowa: float, c: Color, grubosc: float) -> void:
		for j in range(-5, 5):
			var od := p + Vector2(j * polowa / 5.0, 0)
			var do_ := od + Vector2(polowa / 5.0, 0)
			draw_line(od, do_, Color(c, 1.0 - absf((j + 0.5) / 5.0)), grubosc)


	func _romb(p: Vector2, r: float, c: Color) -> void:
		draw_colored_polygon(PackedVector2Array([p + Vector2.UP * r, p + Vector2.RIGHT * r, p + Vector2.DOWN * r, p + Vector2.LEFT * r]), c)


	func _napis(p: Vector2, tekst: String, px: int, c: Color, font: Font, szer: float) -> void:
		Styl.tekst(self, p - Vector2(szer * 0.5, 0), tekst, px, c, HORIZONTAL_ALIGNMENT_CENTER, szer, font, 4)
