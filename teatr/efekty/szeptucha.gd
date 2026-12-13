extends "res://teatr/efekty/pedzel.gd"
## F01-001 • Szeptucha. Przyrost od nasady, skręcanie i zmiana obciążenia
## są liczone w czasie partytury. Cofnięcie zachowuje położenie każdego płatka.


func maluj() -> void:
	if f <= g1 - 20 or f >= 287:
		return
	match nr:
		1: _paproc()
		2: _wysiew()
		3: _szwy()
		4: _wezel()
		5: _rosa()


# Pod źródłem światła widać jasne skosy wilgotnej ściółki i ciemne kieszenie ziemi.
# Miejsce i odcień pochodzą ze źródła, układ zagłębień nie przesuwa się za nim.
func _runo(x: float, szer: float, farb: String, jasny: String, al: float) -> void:
	if al < 0.008:
		return
	var z: Vector2 = Vector2(x, S.y - 6)
	blask(z, szer * 1.59, 78, ton(farb, 0.56 * al), -0.024)
	for i in range(63):
		var g: float = r(5072 + i)
		var p: Vector2 = Vector2(198 + 1260 * r(1328 + i), S.y - 37 + g * 83)
		var odb: float = al * maxf(0, 1.0 - absf(p.x - x) / szer)
		if odb < 0.03:
			continue
		var os: float = (r(4132 + 5 * i) - 0.48) * 0.37 - (p.x - x) * 0.00029
		var dl: float = 23 + r(812 + i) * 105
		var gr: float = 5 + g * 15 * r(i + 624)
		plama(p + Vector2(2, 6), dl, gr, ton("080e11", 0.53 * odb), os)
		plama(p, dl, gr, ton(farb, 0.39 * odb), os)
		plama(p - Vector2(dl * 0.31, gr * 0.23), dl * (0.18 + g * 0.44), gr * 0.64, ton(jasny, 0.31 * odb), os - 0.03)


# Drobiny oświetlone od tej samej strony. Zmienna szerokość odpowiada obrotowi
# ziaren, a nie losowej zmianie pigmentu między klatkami.
func _ziarno(p: Vector2, dl: float, kat: float, al: float, barwa: String = "d78639", blik: String = "ffe1a0") -> void:
	if al < 0.012 or dl < 0.16:
		return
	var szer: float = 0.22 + 0.38 * absf(cos(kat * 1.36))
	plama(p, dl, dl * szer, ton(barwa, al), kat)
	plama(p + Vector2(-0.15, -0.16) * dl, dl * 0.56, dl * szer * 0.68, ton(blik, al), kat - 0.09)


# Przy zetknięciu z podłożem część zostaje w ściółce, reszta sunie jeszcze po ziemi.
func _rzut(p: Vector2, v: Vector2, q: float, grunt: float) -> Vector2:
	var y: float = lerpf(p.y, grunt, q) - v.y * q * (1.0 - q)
	return Vector2(p.x + q * (1.23 - 0.23 * q) * v.x, minf(y, grunt))


func _odprysk(p: Vector2, at: float, szer: float, wys: float, idx: int, baza: String, zloty: String) -> void:
	if f <= at or f > at + 68:
		return
	for j in range(42):
		var k: int = idx * 59 + 5 * j
		var z: float = r(k + 3)
		var q: float = u(at + z * 5, at + 23 + 43 * r(k + 1))
		if q <= 0 or q >= 1:
			continue
		var g: float = S.y + 22 * r(k + 2)
		var v: Vector2 = Vector2((r(k) - 0.5) * szer * 2, wys * (1.3 + z * 3.2))
		var pos: Vector2 = _rzut(p, v, q, g)
		var a: float = (1.0 - smoothstep(0.60, 1.0, q)) * e(286, 263)
		var dl: float = 1.64 + 5 * r(k + 8)
		_ziarno(pos, dl, 8.2 * q * z + 4 * j, a, baza, zloty)


func _luk(a: Vector2, c: Vector2, b: Vector2, kon: Vector2, z: float = 1.0, n: int = 16) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i in range(n + 1):
		pts.append(a.bezier_interpolate(c, b, kon, z * i / n))
	return pts


func _ped(pts: PackedVector2Array, szer: float, al: float, idx: int, zimny: bool = false) -> void:
	if al < 0.01 or szer < 0.49:
		return
	var cien: Color = ton("162528" if zimny else "201817", al)
	var zielen: Color = ton("465e4d" if zimny else "73733b", al)
	var miod: Color = ton("b5b974" if zimny else "ebaf53", 0.89 * al)
	impasto(pts, szer, cien, zielen, miod, idx, 1.32 + r(idx) * 1.41)


func _lisc(p: Vector2, dl: float, kat: float, al: float, idx: int, zlozenie: float = 0.0, tint: Color = Color.WHITE) -> void:
	if dl < 2 or al < 0.01:
		return
	var s: float = -1.0 if idx % 2 == 0 else 1.0
	var szer: float = (0.73 + 0.38 * r(1791 + idx)) * s * (1.0 - 0.67 * zlozenie)
	var wym: Vector2 = Vector2(szer, 1) * dl
	olej(6, p, wym, kat - s * 0.88, al, Vector2(0.04, 0.92), tint)


# Między włóknami cienia. Podmuch jest niesymetryczny, wklęśnięcie zostaje
# jeszcze po przejściu szczytu fali.
func _opar(p: Vector2, rozmiar: float, kat: float, al: float, kolor: String, jasny: String, idx: int) -> void:
	if al < 0.01 or rozmiar < 1:
		return
	blask(p, rozmiar * 0.87, rozmiar * 0.58, ton(kolor, al * 0.39), kat)
	for j in range(5):
		var g: int = 123 + 23 * idx + j * 7
		var ruch: float = sin(f * 0.042 + idx * 4 + j)
		var pos: Vector2 = p + Vector2(0.36 * (r(g) - 0.42), 0.55 * (r(g + 3) - 0.54) + ruch * 0.024).rotated(kat) * rozmiar
		var dl: float = (0.46 + r(g + 1) * 0.45) * rozmiar
		var os: Vector2 = Vector2.from_angle(kat + 0.25 * sin(g + 0.034 * f)) * dl
		var skos: Vector2 = os.orthogonal() * (0.28 + 0.21 * r(g + 2))
		var puch: PackedVector2Array = _luk(pos - os * 0.57, pos - os * 0.16 + skos, pos - skos * 0.66, pos + os * 0.59, 1, 10)
		impasto(puch, dl * (0.16 + 0.3 * r(g + 4)), ton(kolor, al * 0.24), ton(kolor, al * 0.38), ton(jasny, al * 0.29), g, 1.38)


# Ogonek i szczyt na obrazie leżą po przekątnej. Przekładamy ją na oś
# żyłki. Obie połowy liścia otwierają się w różnym tempie, z oporem na końcu.
func _blaszka(ind: int, os: PackedVector2Array, szer: float, al: float, otw: float, tint: Color, blysk: float = -1.0) -> void:
	if al <= 0.005 or absf(szer) < 1.0 or os.size() < 3:
		return
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var prost: Rect2 = _wycinki[10 + ind]
	var grafika: Texture2D = _paleta[1]
	var wym: Vector2 = grafika.get_size()
	var n: int = 14
	var styczna: Vector2 = (os[-1] - os[0]).normalized()
	var boczny: Vector2 = styczna.rotated(PI / 2.0)
	for j in range(n + 1):
		for i in range(n + 1):
			var x: float = float(i) / n
			var y: float = 1.0 - float(j) / n
			var s: float = 0.5 * (x + y)
			var q: float = clampf((s - 0.042) / 0.85, 0.0, 1.0)
			var gi: float = q * (os.size() - 1)
			var k: int = mini(int(gi), os.size() - 2)
			var p: Vector2 = os[k].lerp(os[k + 1], gi - k)
			var fa: float = (x - y) * 0.97
			var rozw: float = smoothstep(0.0, 0.81, otw * 1.31 - 0.36 * q - 0.17 * fa)
			var fala: float = 0.11 * sin(7 * q + 0.083 * f + 2.1 * fa)
			var lewy: float = absf(fa) * (1.0 - rozw)
			var oswietlenie: float = exp(-pow((q - blysk) * 6.56, 2.0))
			var przebarwienie: Color = tint * (0.78 + 0.2 * rozw - lewy * 0.5 + fala)
			przebarwienie += Color(0.64, 0.41, 0.09) * oswietlenie
			p += boczny * szer * fa * (0.18 + 0.82 * rozw + 0.48 * fala)
			p += styczna * absf(szer) * (fa * fala - 0.52 * lewy + (s - 0.042 - 0.85 * q))
			xy.append(p)
			uv.append((prost.position + Vector2(x, 1.0 - y) * prost.size) / wym)
			kol.append(Color(przebarwienie, al))
	_trasa(xy, uv, kol, n + 1, n + 1, grafika)


# 01. Paproć pod językiem. Wodnik już podniósł wodę do palców. Wdech
# wciąga pył do krtani, pędy podpierają brodę i odcinają dopływ do dłoni.
func _wachlarz(baza: Vector2, d1: Vector2, d2: Vector2, kon: Vector2, a: float, al: float, idx: int) -> void:
	var wz: float = e(a, a + 25)
	if wz < 0.01 or al < 0.008:
		return
	var zgiecie: float = e(h3 + 13, 276) if idx < 3 else 0.0
	var ciezar: float = (0.32 * puls(a + 29, 6) - 0.18 * puls(a + 38, 6) + zgiecie) * wz
	var ruch: Vector2 = Vector2(9 * sin(f * 0.113 + 3 * idx) - 11 * ciezar, ciezar * 68 + 7 * cos(f * 0.09 + 2 * idx))
	var roz: float = 0.66 if idx == 3 else 1.0
	var prowadzenie: PackedVector2Array = _luk(baza, baza + d1, baza + d2 + ruch * 0.27, baza + kon + ruch * roz, wz)
	_ped(prowadzenie, (18 + 5 * wz) * roz, al, 71 + idx)
	var ped: PackedVector2Array = _luk(baza - d1 * 0.16, baza + d1, baza + d2 + ruch * 0.34, baza + kon * 1.09 + ruch * roz, wz)
	var zwrot: float = -1.0 if idx == 1 or idx == 3 else 1.0
	var barwa: Color = ton("a2b3a5" if idx == 2 else "fff4de")
	_blaszka(1, ped, zwrot * roz * 195 * wz, al, e(a + 2, a + 37), barwa, u(a + 7, a + 34) * 1.54 - 0.27)
	if idx == 0:
		var kielich: Vector2 = prowadzenie[-1]
		var blysk: float = w(a + 12, a + 30, h3 + 9, 255)
		var rozwin: float = e(a + 9, a + 35)
		var wys: float = (24 + 109 * rozwin + 17 * puls(h3 + 3, 5)) * wz
		blask(kielich + Vector2(-13, -33), 141, 120, ton("ff982f", blysk * 0.75))
		olej(2, kielich, Vector2(-wys * (0.54 + 0.61 * rozwin), wys), -0.18 - 0.31 * ciezar, al, Vector2(0.09, 0.94))
	else:
		var gl: Vector2 = prowadzenie[-2]
		_lisc(gl, 76 * roz * wz, zwrot - 0.2 * ciezar, al, idx + 13, 1 - wz, barwa)


func _paproc() -> void:
	var zrodlo: Vector2 = A("rekwizyt")
	var usta: Vector2 = B("oko") + Vector2(-11, 23)
	var szyja: Vector2 = usta.lerp(B("piers"), 0.28)
	var dlon: Vector2 = B("dlon")
	var az: Vector2 = Vector2(T.x - 159, T.y + 4)
	var cisnienie: float = w(g1 - 19, g2 + 5, h2 - 3, h3 + 4)
	var pylenie: float = w(g1 - 20, g2, wyrzut + 2, h1 + 4)
	var zar: float = w(h1 - 6, h2, h3 + 12, 273)
	var zalamanie: float = e(h2 - 4, h3 + 19)
	var plusk: float = puls(h3 + 15, 10)
	var gardlo: float = puls(h1, 6) + 0.78 * puls(h2, 6) + puls(h3, 8)
	var powietrze: float = u(wyrzut, h1)
	var czolo: Vector2 = tor(1, powietrze, zrodlo, usta)
	var wiatr: float = sin(PI * powietrze)
	if not przod:
		_runo(az.x + 7, 316, "286668", "81cac2", w(g1 - 10, chwyt, h3 + 20, 286))
		_runo(czolo.x, 244, "a35b22", "eebe63", 0.57 * wiatr + 0.37 * zar)
		blask(czolo, 261, 161, ton("d28b3f", wiatr * 0.59))
		blask(szyja, 318, 239, ton("d1802f", (zar * 0.47 + gardlo * 0.38) * moc))
		blask(dlon, 230, 251, ton("357877", cisnienie * 0.73))
		_wachlarz(szyja, Vector2(75, 38), Vector2(289, 4), Vector2(217, -147), h1 + 6, zar * 0.9, 2)
		if cisnienie > 0.02:
			var lej: PackedVector2Array = _luk(az + Vector2(160, 21), az + Vector2(-187, 29), dlon + Vector2(156, 98), dlon + Vector2(0, -104), e(g1 - 16, chwyt))
			olej_po_linii(8, lej, -228, cisnienie * 0.81, false, ton("90bcbc"), 6)
		_opar(az + Vector2(0, -43), 378, -0.17, 0.51 * plusk, "619291", "e3ece1", 2)
		return
	_wachlarz(zrodlo, Vector2(19, -40), Vector2(-37, -73), Vector2(58, -121), g1 - 13, pylenie, 3)
	blask(zrodlo, 114, 105, ton("dca64e", 0.57 * pylenie))
	blask(A("dlon"), 48, 62, ton("ffb446", 0.71 * pylenie))
	# Los wody: trzymana na palcach, spiętrzona, rozbita i pozostająca w koleinie.
	var staw: Vector2 = az + Vector2(-78, 4)
	var rozprysk: Vector2 = (dlon + Vector2(-19, -48)).lerp(staw, zalamanie * zalamanie)
	var fala: float = w(g1, chwyt - 5, h3 + 11, h3 + 26)
	olej(1, rozprysk, Vector2(157 + 58 * cisnienie, 136 + 85 * cisnienie), -0.57 - 2.67 * zalamanie + 0.12 * sin(f * 0.099), 0.87 * fala, Vector2(0.55, 0.52), ton("a4c6cc"), 6)
	blask(rozprysk, 96, 95, ton("77bdb7", 0.51 * fala))
	olej(2, staw, Vector2(288 + 197 * e(h3, 246), 48 + 99 * plusk), 0.031, w(h3 - 1, h3 + 16, 254, 284), Vector2(0.51, 0.74), ton("9fc4c1"), 6)
	_odprysk(staw, h3 + 10, 232, 115, 49, "2c655e", "b3e8de")
	# Niewielkie wyspy złota pojawiają się przy obracaniu pastorału.
	for i in range(83):
		var zw: float = r(12 + i)
		var start: float = wyrzut - 1 + 15 * r(i + 529)
		var lot: float = u(start, h1 + 17 * zw)
		var wirowanie: float = 3.52 * i + f * (0.028 + 0.029 * zw)
		var z: Vector2 = zrodlo + Vector2(57 + 31 * cos(wirowanie), -96 + 43 * sin(wirowanie)) * pylenie
		var sr: Vector2 = tor(1, lot, z, usta)
		var op: float = w(g1 + 50 * zw, chwyt + 19 * zw, h1 - 1 + 16 * zw, h1 + 3 + 18 * zw)
		var os: float = 10.1 * lot + wirowanie
		sr += sin(PI * lot) * Vector2(24 * cos(os), 82 * sin(os) * zw + 98 * (1 - zw))
		_ziarno(sr, 2 + 6 * r(i * 42), os, op)
		if i % 13 == 4:
			_opar(sr, 89 + 61 * zw, 0.35 - 0.64 * (1.0 - lot), 0.72 * op * sin(PI * lot), "a16c30", "ffde7f", i)
	blask(usta, 88, 59, ton("ffcc67", 0.74 * gardlo))
	blask(szyja, 60, 84, ton("c18732", 0.48 * zar), 0.52)
	_wachlarz(szyja + Vector2(10, -5), Vector2(36, 76), Vector2(-91, 156), Vector2(-193, 109), h1 + 8, 0.93 * zar, 1)
	_wachlarz(usta, Vector2(-89, 49), Vector2(-96, -81), Vector2(-239, -109), h1 - 1, w(h1 - 1, h1 + 6, h3 + 18, 277), 0)
	_odprysk(usta + Vector2(-31, 1), h2, 201, 188, 31, "97511e", "ffe292")
	# Spękane zarodnie płyną na powierzchni rozlanej inkantacji.
	for i in range(12):
		var g: float = r(80 + i)
		var q: float = u(h2 + 17 * g, 243 + g * 30)
		var pos: Vector2 = _rzut(usta + Vector2(-74 - 124 * g, -12), Vector2((r(52 + i) - 0.5) * 317, 331 + g * 149), q, staw.y + 18 * r(i + 44))
		pos.x += 43 * sin(PI * q) * sin(q * 7.1 + i)
		_lisc(pos, 24 + 38 * g, i + 6 * q, w(h2 + 17 * g, h2 + 24 * g + 6, 259, 285), i, 0.5 * absf(sin(i + 9 * q)), ton("c8bf85"))


# 02. Nocny wysiew. Wysokości i zakosy kwiatów składają się w obniżenie
# przy twarzy. Łodygi najpierw przestrzeliwują, potem uginają się pod ciężarem maku.
func _mak(x: float, y: float, wys: float, skos: float, gl: float, at: float, idx: int) -> void:
	var wz: float = e(at, at + 19 + 7 * r(idx + 2))
	var roz: float = e(at + 12, at + 25 + 8 * r(idx))
	var al: float = w(at, at + 8, 257 - r(idx) * 12, 286)
	if wz < 0.006 or al < 0.01:
		return
	var zgiecie: float = sin(f * 0.074 + x * 0.009)
	var odbicie: float = puls(at + 19, 6) - 0.41 * puls(at + 30, 7)
	var wdech: float = puls(h2 + 0.046 * absf(x - T.x), 7)
	var opad: float = e(h3 + 9 + idx, 284)
	var p: Vector2 = Vector2(x, y)
	var bok: float = 1.0 if skos > 0 else -1.0
	var pochylenie: float = skos + (T.x - x) * 0.12 * wdech + wys * (0.067 * zgiecie + 0.13 * odbicie + 0.17 * opad * bok)
	var d1: Vector2 = Vector2(-0.49 * skos, -0.22 * wys)
	var d2: Vector2 = Vector2(skos * 0.81 - 28 * zgiecie, -0.86 * wys)
	var glowa: Vector2 = Vector2(pochylenie, -wys * (1.0 + 0.046 * odbicie - 0.16 * opad) + roz * gl * 0.24)
	var lancuch: PackedVector2Array = _luk(p, p + d1, p + d2, p + glowa, wz)
	var zakres: float = 0.63 + 0.37 * roz
	var tint: Color = ton("acaaa0" if y < 720 else "f4e3d0")
	_ped(lancuch, minf(13, 5 + wys * 0.026) * wz, al, idx + 126, true)
	_lisc(lancuch[4], minf(108, wys * 0.49) * wz, -bok * (1.26 + 0.31 * opad) + 0.14 * zgiecie, al, idx, 0.44, tint)
	if wys > 184:
		_lisc(lancuch[9], 71 * wz, bok * (0.92 + 0.29 * zgiecie), al, idx + 1, 0.33, ton("c49f89"))
	var sr: Vector2 = lancuch[-1].lerp(lancuch[-2], 0.29)
	var kat: float = 0.41 * zgiecie + 0.6 * odbicie + (opad * 0.84 + 0.67 * (1 - roz)) * bok
	if idx % 6 == 2:
		olej(4, sr, Vector2(gl * bok, gl * 1.18) * wz, kat * 0.44, al, Vector2(0.06, 0.94), tint)
		return
	blask(sr - Vector2(0, 0.23 * gl), 1.3 * gl, 0.93 * gl, ton("aa3621", al * roz * (0.29 + wdech * 0.41)))
	var sz: float = gl * wz * (0.19 + 0.81 * roz) * (1.0 - 0.19 * absf(zgiecie))
	if idx % 4 == 1:
		olej(6, sr, Vector2(bok * sz, gl * wz * zakres), kat - 0.46 * bok, al, Vector2(0.29, 0.95), tint, 7)
	else:
		olej(3, sr, Vector2(bok * sz, gl * wz * zakres), kat - 0.46 * bok, al, Vector2(0.24, 0.94), tint)


func _wysiew() -> void:
	var makowki: Vector2 = A("druga") + Vector2(11, -9)
	var dlon: Vector2 = A("dlon")
	var oko: Vector2 = B("oko")
	var wdech: Vector2 = oko + Vector2(-16, 14)
	var waga: float = w(g1 - 20, g2 - 7, chwyt, wyrzut + 2)
	var siew: float = w(g1 - 7, chwyt, wyrzut, h1)
	var pole: float = w(wyrzut + 7, h1 + 6, 249, 286)
	var wysyp: float = w(h1 + 1, h2, h3 + 4, 271)
	var sen: float = w(h2 - 4, h3 + 3, 252, 285)
	var zmrok: float = w(g1, wyrzut, h3 + 2, 277)
	if not przod:
		blask(oko, 366, 296, ton("683547", 0.47 * zmrok + 0.49 * sen))
		blask(oko + Vector2(63, 23), 165, 121, ton("8c597d", 0.52 * sen))
		_runo(T.x - 150, 560, "842923", "f1833e", 0.89 * pole)
		_opar(T + Vector2(-114, -118), 575, -0.15, 0.77 * pole, "693246", "be625d", 39)
		_mak(781, 713, 175, -88, 85, h1 - 17, 7)
		_mak(892, 716, 283, -54, 91, h1 - 10, 2)
		_mak(1009, 709, 257, 12, 137, h1 - 9, 1)
		_mak(1085, 725, 309, -62, 94, h1 - 5, 3)
		_mak(1351, 715, 329, 73, 127, h1 - 6, 6)
		_mak(1410, 731, 216, 37, 89, h1 + 3, 5)
		_mak(1373, 736, 153, -40, 92, h1 + 8, 8)
	else:
		olej(4, makowki, Vector2(86, 118), -0.54 + 0.73 * e(g1, g2) + 0.23 * puls(chwyt, 6), waga, Vector2(0.08, 0.92))
		blask(makowki + Vector2(32, -40), 88, 96, ton("eca338", waga * 0.51))
		blask(dlon, 94, 72, ton("d55323", 0.74 * siew))
		for i in range(52):
			var z: float = r(256 + 5 * i)
			var q: float = u(g2 - 20 + 26 * z, chwyt + 21 * z)
			var skok: float = u(wyrzut - 6 + 13 * z, h1 - 6 + 15 * r(i + 804))
			var wiel: float = 2.4 + 5.3 * r(887 + i)
			var g: Vector2 = Vector2(776 + r(371 + i) * 662, T.y + 44 * r(i + 524) - 15)
			var p: Vector2 = makowki.lerp(dlon, q) + Vector2(52 + z * 31, -42 + 176 * sin(PI * q)) * (1.0 - q)
			p += Vector2(-11 + 24 * r(53 + i), 4 + 33 * z)
			if skok > 0:
				var torp: Vector2 = tor(2, skok, p, g)
				var upadek: float = 0.34 + 0.131 * z
				var t: float = clampf((skok - upadek) / (1.0 - upadek), 0.0, 1.0)
				torp.y = lerpf(p.y, g.y, minf(1, pow(skok / upadek, 2.0))) - (1 - t) * absf(sin(t * 3 * PI)) * (41 + 91 * r(71 + i))
				p = torp
				plama(Vector2(p.x, g.y), wiel * 2.41, 4, ton("120912", 0.77 * siew))
			var aktywny: float = w(g2 - 22 + 24 * z, g2 - 9 + 25 * z, h1 - 2, h1 + 9)
			_ziarno(p, wiel, 16 * skok + i, aktywny, "1b0e1e", "db8b5a")
		for i in range(10):
			var x: float = 663 + 80 * i + 41 * r(i + 613)
			var at: float = wyrzut + 9 + 2.8 * i
			var y: float = 739 + 34 * r(62 + i)
			var wys: float = (40 + 63 * r(137 + i)) * w(at, at + 12, 260, 285)
			olej(7, Vector2(x, y), Vector2(wys * (1.22 if i % 3 == 2 else -1.31), wys), sin(1.63 * i + f * 0.076) * 0.19, pole * 0.72, Vector2(0.06, 0.95), ton("a18173"))
		_mak(821, 747, 139, 43, 82, h1 - 13, 10)
		_mak(985, 755, 159, -55, 121, h1 - 4, 9)
		_mak(1092, 762, 91, 24, 77, h1 + 2, 11)
		_mak(1238, 749, 121, -33, 72, h1 + 5, 14)
		_mak(1322, 759, 177, 69, 108, h1 + 10, 13)
	# Po wdechu część płatków odwraca kierunek. Reszta kołysze się na tkaninie.
	for i in range(69):
		if (i % 3 == 2) != przod:
			continue
		var z: float = r(852 + i)
		var leci: float = h1 - 1 + 24 * z
		var t: float = u(leci, h3 + 21 * r(i + 57))
		var op: float = w(leci, leci + 9, h3 + 3 + 16 * r(i + 57), 248)
		if op < 0.01:
			continue
		var mak: Vector2 = Vector2(836 + 534 * r(103 + 5 * i), 474 + 172 * r(i + 728))
		var ruch: float = sin(i * 3.4 + t * 7.3)
		var p: Vector2 = mak.bezier_interpolate(mak + Vector2(-102 * ruch, -102), wdech + Vector2(-91 + 137 * ruch, -58), wdech, t)
		p += Vector2(8 + 17 * z, 42 * sin(i * 5 + t * 9)) * sin(PI * t)
		if i % 5 == 0:
			olej(7, p, Vector2(57 * (0.43 + z), (0.43 + 0.32 * ruch) * 47), 3 * i + t * 9, op * (1 - t * t), Vector2(0.5, 0.5), ton("d78e82"), 7)
		else:
			_ziarno(p, (1.4 + z * 4.1) * (1 - 0.78 * t), t * 5 + i, 0.86 * op, "914737", "ffc470")
	if przod:
		_opar(wdech + Vector2(-64, 76), 255, -1.07, 0.67 * wysyp, "a75251", "dda36c", 2)
		blask(wdech, 71, 72, ton("c7654a", 0.5 * wysyp))
		olej(7, oko, Vector2(34, 18), 0.13 + sen * 0.47, 0.81 * sen, Vector2(0.5, 0.45), ton("b27587"), 7)
		for j in range(15):
			var q: float = u(h3 - 10 + 27 * r(430 + j), 255 + 29 * r(j + 117))
			var p: Vector2 = oko + Vector2(-48 * q - 173 * r(457 + j) * q + 51 * q * cos(j + 11 * q), 372 * q * q - 58 * q)
			olej(7, p, Vector2(24 + 24 * r(17 + j), 11 + 13 * cos(j + 14 * q)), j + 4.37 * q, sin(PI * q), Vector2(0.5, 0.5), ton("dda398"), 7)


# 03. Żywe szwy. Wielki liść rozwija się od ogonka przy nadgarstku.
# Zwija się kolejno od końca każdej żyłki, niosąc w zgięciu ciepło z ramienia.
func _naczynie(q: float, od: Vector2, cel: Vector2, napor: float) -> Vector2:
	var por: Vector2 = tor(0, q, od, cel)
	var skurcz: float = sin(q * 7.24 + 1.63 - 0.091 * f) * (1.0 - 0.57 * napor)
	por.y += sin(PI * q) * (76 + 67 * skurcz - 56 * napor)
	return por


func _szwy() -> void:
	var bok: Vector2 = A("brzuch") + Vector2(32, 7)
	var chwytaj: Vector2 = A("dlon")
	var przejecie: float = e(h1 + 1, h2 + 5)
	var nasada: Vector2 = chwytaj.lerp(bok, przejecie)
	var punkt: Vector2 = B("dlon").lerp(B("piers"), 0.49) + Vector2(-9, 15)
	var mlody: float = w(g1 - 17, chwyt, wyrzut - 1, h1)
	var chwycony: float = w(h1 - 3, h1 + 8, h2 + 1, h3 + 15)
	var zerwanie: float = puls(h1 + 1, 5) + 0.56 * puls(h2 + 3, 5)
	var napor: float = w(wyrzut + 7, h1, h2 + 1, h3 + 6)
	var wstecz: float = u(h1 + 4, h3 + 1)
	var zasieg: float = e(wyrzut - 4, h1) * (1.0 - e(h1 + 7, h3 + 1))
	var mocno: float = w(wyrzut - 5, wyrzut + 7, h2 + 6, h3 + 7)
	var zrost: float = w(h2 - 7, h3 + 6, 248, 284)
	var rana: float = w(g1 - 19, g1 + 9, h2 - 2, h3 + 15)
	var fala: Vector2 = _naczynie(1.0 - wstecz, nasada, punkt, napor)
	var przyjecie: float = puls(h3 + 3, 9)
	if not przod:
		blask(punkt, 224, 179, ton("ad5e2d", 0.72 * chwycony))
		blask(bok, 253, 214, ton("a1ae5c", 0.59 * zrost + 0.37 * przyjecie))
		blask(fala, 235, 169, ton("b99134", 0.61 * mocno))
		_runo(fala.x, 332, "6e6322", "c6bb62", 0.61 * mocno)
		_runo(S.x + 47, 269, "496b4f", "dcc864", zrost)
		_runo(T.x - 108, 254, "955224", "ebae60", chwycony * 0.78)
		if mocno > 0.01:
			var tyl: PackedVector2Array = _luk(chwytaj, chwytaj + Vector2(111, -63), punkt + Vector2(-251, -155), punkt, zasieg)
			_blaszka(1, tyl, -175 * zasieg, mocno * 0.72, 0.79 * napor, ton("9ea677"))
		return
	blask(chwytaj, 129, 95, ton("c69f43", 0.56 * mlody))
	_lisc(chwytaj, 115 * mlody, 0.87 + 0.43 * e(chwyt, wyrzut), mlody, 15, 1.0 - e(g2, wyrzut))
	var rozdarcie: PackedVector2Array = _luk(bok + Vector2(-23, 53), bok + Vector2(12, 8), bok + Vector2(-11, -9), bok + Vector2(17, -48))
	impasto(rozdarcie, (24 - 17 * zrost) * rana, ton("220e14", rana), ton("581716", rana), ton("ea6538", rana), 49, 2.4)
	blask(bok, 52, 89, ton("b73421", rana * 0.52), 0.36)
	if zasieg > 0.008:
		var glowna: PackedVector2Array = PackedVector2Array()
		for j in range(25):
			glowna.append(_naczynie(zasieg * j / 24, nasada, punkt, napor))
		var szer: float = 256 * pow(zasieg, 0.72) * (1.0 - 0.44 * wstecz)
		var barwa: Color = Color.WHITE.lerp(ton("e5c193"), przejecie)
		_blaszka(6, glowna, szer, mocno, e(wyrzut - 5, h1 + 3) * (1 - 0.85 * wstecz), barwa, 1.26 - 1.74 * wstecz)
		_ped(glowna, 18 * zasieg, 0.76 * mocno, 716)
		blask(glowna[-1], 111, 95, ton("f4c767", 0.58 * mocno))
	# Pod rękawem wyraźnie zapada się miejsce pobrania. Po odciągnięciu
	# nerwów zostaje odbarwiony odcisk i więdnąca łupina.
	var pustka: float = w(h1 - 1, h1 + 6, 228, 271)
	if pustka > 0.01:
		var lot: float = e(h2 + 3, 249)
		var skora: Vector2 = punkt + Vector2(9 - 39 * lot + 21 * sin(PI * lot), 314 * lot * lot)
		blask(punkt, 66, 94, ton("332035", pustka * 0.79), 0.43)
		_lisc(skora, 69 * pustka, 2.53 + 4.65 * lot, pustka * 0.84, 11, 0.39 + 0.56 * lot, ton("9b704d"))
		var l: Vector2 = B("dlon") - punkt
		var ramie: Vector2 = B("piers") - punkt + Vector2(1, -21)
		for j in range(7):
			var kier: Vector2 = ramie if j in [0, 3, 5] else l
			var od: Vector2 = punkt + Vector2(5 * sin(j), 3 * j - 8)
			var cel: Vector2 = od + kier * (0.54 + 0.38 * r(132 + j))
			var bok1: Vector2 = Vector2(4 * sin(j), (r(j + 420) - 0.46) * 47)
			var lin: PackedVector2Array = _luk(od, od + kier * 0.29 + bok1, cel - kier * 0.41 - bok1 * 0.41, cel, e(h1 - 2 + j, h2 - 2))
			impasto(lin, 5 + 6.1 * r(27 + j), ton("3a1a1e", pustka), ton("8d4a2d", pustka), ton("ffd286", chwycony), j, 2.65)
		blask(punkt, 91, 61, ton("ffd585", 0.74 * zerwanie * moc))
	# Pęczniejące zgrubienia wędrują od podstawy smugi pod skórę.
	for j in range(13):
		var q: float = u(h1 - 1 + 13 * r(343 + j), h2 + j * 2.11)
		if q <= 0 or q >= 1:
			continue
		var z: float = sin(PI * q)
		var a: Vector2 = _naczynie(1 - q, nasada, punkt, napor)
		var b: Vector2 = _naczynie(minf(1, 1.24 - q), nasada, punkt, napor)
		var sk: Vector2 = Vector2(-6, j * 5 - 24) * z
		var soki: PackedVector2Array = _luk(b, b.lerp(a, 0.51) + sk * 2, b.lerp(a, 0.76) - sk, a + sk)
		impasto(soki, 17 * z, ton("6c351d", z), ton("cb7634", z), ton("ffec99", z), j, 2.4)
		_ziarno(a + sk, 10 * z, (a - b).angle(), z)
		blask(a + sk, 70, 51, ton("ebb949", 0.48 * z))
	# Brzegi szczeliny zbiegają się pod kolejno zaciśniętymi supełkami.
	for j in range(7):
		var chwila: float = h2 - 4 + 3.1 * j
		var q: float = e(chwila, chwila + 11)
		var al: float = w(chwila, chwila + 4, 245 + j, 275 + j)
		if al < 0.01:
			continue
		var sr: Vector2 = rozdarcie[1 + 2 * j]
		var strona: float = -1.0 if j % 2 == 0 else 1.0
		var a: Vector2 = sr + Vector2(-32 + q * 23, -12 + 8 * q) * strona
		var nic: PackedVector2Array = _luk(a, a + Vector2(-7, -33 * (1 - q)), sr + Vector2(17 * strona, -19 * (1 - q)), sr * 2 - a, q)
		_ped(nic, 8 + 4 * sin(PI * q), al, 938 + j)
		_lisc(sr, (19 + 28 * r(j + 413)) * q, strona * (0.92 + 0.29 * sin(j * 9.8 + f * 0.072)), al, j, 1 - q)
		blask(sr, 56, 38, ton("fad561", al * puls(chwila + 8, 4)))
	blask(bok, 84, 125, ton("b7d877", zrost * 0.35 + przyjecie * 0.53))
	blask(A("oko") + Vector2(0, 20), 54, 49, ton("efc570", 0.39 * puls(h3 + 14, 11)))


# 04. Węzeł zielarki. Zamiast owijać równomiernie nogi, dwa pędy podchodzą
# pod stopy z przeciwnych stron. Jeden robi podporę, drugi chwyta rękę.
func _pokrzywa(p: Vector2, wys: float, at: float, zwrot: float, idx: int) -> PackedVector2Array:
	var wz: float = e(at, at + 29)
	var al: float = w(at, at + 8, 251, 285)
	if wz < 0.02 or al < 0.01:
		return PackedVector2Array()
	var z: float = sin(f * 0.061 + idx * 1.65)
	var impuls: float = puls(h3 + 5, 6) - 0.61 * puls(h3 + 13, 8)
	var ruch: float = 0.09 * z + 0.13 * impuls + 0.23 * e(251, 285)
	var luk: Vector2 = Vector2(zwrot * (-0.14 - 0.22 * e(at + 17, at + 31)), -0.43) * wys
	var zg: Vector2 = Vector2(zwrot * (0.26 + ruch), -0.93 + 0.39 * ruch) * wys
	var wierzch: Vector2 = Vector2(zwrot * (0.48 + ruch), -0.87 + 0.24 * ruch) * wys
	var lodyga: PackedVector2Array = _luk(p, p + luk, p + zg * Vector2(0.13, 1.19), p + wierzch, wz, 26)
	if przod:
		return lodyga
	_ped(lodyga, 17 * wz, al, idx + 100)
	var tint: Color = ton("acb494" if idx == 0 else "939f80")
	for j in range(6):
		var g: int = 3 + j * 4
		var sr: Vector2 = lodyga[g]
		var wiek: float = e(at + 2.4 * j, at + 19 + 3.2 * j)
		var kat: float = (-1 if j % 2 == 0 else 1) * zwrot * (0.97 + 0.57 * wiek + 0.34 * impuls) + 0.18 * z
		var roz: float = wys * (0.164 + 0.2 * r(61 + 17 * j + idx)) * wiek
		_lisc(sr, roz, kat, al, j + idx + 7, 0.28 + 0.31 * sin(f * 0.062 + j), tint)
		if j in [1, 4]:
			var ga: Vector2 = sr + Vector2(zwrot * (21 * z - 47 * impuls), 0.92 * roz)
			var zwis: PackedVector2Array = _luk(sr, sr + Vector2(zwrot * 31, 11), sr.lerp(ga, 0.8), ga)
			_ped(zwis, 5.2, al * wiek, j)
			for k in range(12):
				var os: Vector2 = zwis[3 + k] + Vector2((r(52 + k) - 0.5) * 17, 7 * r(332 + k)) * wiek
				_ziarno(os, (4.1 + 3 * r(k + 76)) * wiek, 0.8 + k * 1.68, al, "766d32", "d3af66")
	_lisc(lodyga[-1], 0.28 * wys * wz, 1.97 * zwrot + 0.19 * z, al, idx, 0.28 * wz, tint)
	return lodyga


func _bruzda(p: Vector2, kon: Vector2, at: float, czas: float) -> void:
	var ruch: float = u(at, czas)
	var al: float = w(at - 2, at + 5, 246, 281)
	if al < 0.01:
		return
	var slady: PackedVector2Array = _luk(p, p.lerp(kon, 0.49) + Vector2(26, 23), p.lerp(kon, 0.71) - Vector2(17, 31), kon, ruch, 26)
	impasto(slady, 59, ton("100f13", al), ton("322319", al), ton("704424", al), 32, 2.63)
	blask(slady[-1] + Vector2(22, -9), 119, 62, ton("f7a839", 0.67 * w(at, at + 6, czas, czas + 16)))
	for j in range(19):
		var t: float = (j + r(j + 607)) / 19
		var uraz: float = lerpf(at, czas, t)
		if f < uraz:
			continue
		var x: float = r(j * 13 + 19)
		var sr: Vector2 = p.lerp(kon, t) + Vector2(0, -19 * x + 17 * sin(t * 11.6) + 3)
		var wyrwane: float = puls(uraz + 9, 6)
		var dl: float = (76 + 79 * r(j + 320)) * e(uraz, uraz + 8)
		var strona: float = -1 if r(191 + j) > 0.46 else 1
		var bryla: Vector2 = sr + Vector2(12, -32 * wyrwane)
		olej(9, bryla, Vector2(strona * dl, dl * (0.20 + 0.52 * wyrwane + 0.18 * x)), 0.54 * (0.6 - x) - 0.29 * wyrwane, al * (0.47 + 0.51 * r(911 + j)), Vector2(0.5, 0.31), ton("a68060"))
		if j % 3 == 2:
			var po: Vector2 = sr + Vector2(31, 11)
			var od: PackedVector2Array = _luk(sr - Vector2(131, 0), sr + Vector2(-18, -36), sr + Vector2(4, 17), po, e(uraz, uraz + 17))
			_ped(od, 12, al, j)
			_lisc(po, (26 + 51 * x) * e(uraz + 1, uraz + 16), -1.32 + 0.35 * sin(0.15 * f + 2 * t), al, 41 + j, 0.42, ton("b5ab8e"))
		for k in range(4):
			var q: float = u(uraz + k * 0.36, uraz + 17 + r(39 * j + k) * 29)
			var lot: Vector2 = _rzut(sr, Vector2((131 * r(109 + j * 4 + k) - 51) * strona, 87 + 391 * r(9 * j + k)), q, S.y + 35 * x)
			_ziarno(lot, 4 + 8.3 * r(791 + k * j), j + q * 9.16, sin(PI * q), "352518", "b7783e")


# Pasma poprowadzone po osobnych łukach. Wracające końce odnajdują
# ten sam nadgarstek po przemieszczeniu łokcia podczas drugiego szarpnięcia.
func _uchwyt(a: Vector2, b: Vector2, c: Vector2, kon: Vector2, at: float, dl: float, szer: float, idx: int, zimny: bool = false) -> void:
	var t: float = e(at, at + dl)
	var al: float = w(at, at + 5, 243 + idx % 15, 285)
	if t <= 0.01 or al < 0.01:
		return
	var petla: PackedVector2Array = _luk(a, b, c, kon, t)
	_ped(petla, szer * (0.65 + 0.35 * t), al, idx, zimny)
	var skret: float = sin(1.7 * idx + 0.083 * f)
	var szarp: float = puls(h2 + 3, 5) - 0.79 * puls(h3 + 5, 6)
	var gl: float = (0.56 + r(121 + idx) * 0.62) * szer * t
	_lisc(petla[8 + idx % 4], gl * 2.59, (-0.94 if idx % 2 == 1 else 1.48) + 0.28 * skret + 0.29 * szarp, al, idx, 0.48 - 0.37 * szarp)
	_lisc(petla[5], gl * 1.69, -1.75 + skret * 0.53, al * 0.81, idx + 31, 0.27, ton("b9a784"))
	var p: Vector2 = petla[-1]
	blask(p, 72, 49, ton("f4af48", (1.0 - t) * 0.68 * al))
	for j in range(6):
		var sr: Vector2 = petla[1 + j * 2]
		var wym: float = (0.36 + r(88 + idx + j) * 0.38) * szer
		_ziarno(sr, wym * 0.56, 1 + j * 3.36, 0.79 * al, "635325", "f9cc69")


func _wezel() -> void:
	var biodro: Vector2 = A("druga")
	var dlon: Vector2 = A("dlon")
	var nad: Vector2 = dlon.lerp(A("piers"), 0.17) + Vector2(-3, 9)
	var start: Vector2 = S + Vector2(145, 0)
	var noga: Vector2 = B("stopa") + Vector2(10, -63)
	var tyl: Vector2 = B("tyl") + Vector2(5, -81)
	var kolano: Vector2 = B("stopa").lerp(B("brzuch"), 0.53) + Vector2(-28, -11)
	var dlon_w: Vector2 = B("dlon").lerp(B("piers"), 0.084)
	var rzucenie: float = w(g1 - 20, g2 - 4, wyrzut, wyrzut + 18)
	var impuls: float = puls(h1, 5) + 0.74 * puls(h2, 6) + puls(h3, 6)
	var napor: float = w(h1 - 9, h2, h3 + 28, 284)
	var sciagniecie: float = w(h2 - 6, h3 + 1, 251, 275)
	var luz: float = 1 - 0.76 * e(h1, h2 + 3) + 0.13 * sin(f * 0.14) - 0.23 * impuls
	var l: Vector2 = noga - Vector2(49 + 66 * luz, 5)
	var pr: Vector2 = noga + Vector2(49 + 52 * luz, -18)
	var l2: Vector2 = tyl - Vector2(58 + 42 * luz, -7)
	var pr2: Vector2 = tyl + Vector2(55 + 54 * luz, -38)
	var k: Vector2 = dlon_w + Vector2(-73 + 48 * sciagniecie, 8)
	var lewa: PackedVector2Array = _pokrzywa(T + Vector2(-345, 3), 393, h1 - 14, 1, 0)
	var prawa: PackedVector2Array = _pokrzywa(T + Vector2(233, 1), 339, h1 - 5, -1, 1)
	if not przod:
		_runo(T.x - 113, 451, "805327", "dbac51", napor * 0.86 + impuls * 0.51)
		blask(B("brzuch"), 346, 256, ton("c59547", 0.49 * napor + 0.36 * impuls))
		_uchwyt(pr, pr + Vector2(27, -91), l - Vector2(71, 51), l, h1 - 12, 12, 28, 32, true)
		_uchwyt(l2, l2 + Vector2(18, -73), pr2 + Vector2(22, -39), pr2, h1 - 3, 12, 32, 33, true)
		_uchwyt(pr, pr + Vector2(129, 31), kolano + Vector2(-116, -41), kolano, h1, 18, 19, 34, true)
		_uchwyt(kolano, kolano + Vector2(139, -9), dlon_w + Vector2(118, -77), k, h1 + 7, 12, 23, 35, true)
		return
	blask(nad, 114, 75, ton("e9b23a", 0.55 * rzucenie))
	var chwytanie: float = e(chwyt - 5, wyrzut - 5)
	var supel: PackedVector2Array = _luk(biodro + Vector2(0, -24), biodro + Vector2(93, 88 - 119 * chwytanie), nad + Vector2(37, 91 - 48 * chwytanie), nad, e(g1 - 18, g2))
	_ped(supel, 11, rzucenie, 913)
	var wyp: float = u(wyrzut - 5, wyrzut + 11)
	var zarodek: Vector2 = tor(2, wyp, nad, start)
	var wiel: float = 74 + 18 * puls(chwyt, 9)
	olej(5, zarodek, Vector2(wiel, wiel * 1.12), -0.56 + 0.18 * sin(f * 0.17) + 6.43 * wyp, w(g1, g2, wyrzut + 10, wyrzut + 17))
	_bruzda(start, T + Vector2(213, 7), wyrzut + 8, h2 - 3)
	# Pędy wyrastają z bruzdy. Pierwsze oczko skręca się w lewo i schodzi
	# pod piętę, drugie nakłada się na nie z przeciwległej strony.
	_uchwyt(T + Vector2(-339, 8), l + Vector2(-149, -74), l + Vector2(13, 95), l, h1 - 18, 18, 26, 13)
	_uchwyt(l, l + Vector2(-5, 67 + 13 * luz), pr + Vector2(19, 36 + 45 * luz), pr, h1 - 5, 11, 24, 17)
	_uchwyt(T + Vector2(243, 14), pr2 + Vector2(65, 50), pr2 + Vector2(1, -69), pr2, h1, 11, 24, 18)
	_uchwyt(pr2, pr2 + Vector2(42, 123), l2 + Vector2(-8, 32), l2, h1 + 6, 12, 29, 21)
	_uchwyt(l2, l2 + Vector2(-61, -69), pr + Vector2(21, 33), kolano, h1 + 8, 18, 22, 24)
	_uchwyt(k, k - Vector2(57 * (1 - sciagniecie), 181 - 89 * sciagniecie), dlon_w + Vector2(107, 11), dlon_w + Vector2(26, 9), h2 - 6, 12, 21, 25)
	_uchwyt(dlon_w, dlon_w + Vector2(-145 + 122 * sciagniecie, 53), kolano + Vector2(-123 + 88 * sciagniecie, 73), kolano, h2 + 3, 14, 28, 26)
	# Przy próbie kroku dwa pędy wyginają się jak obciążone gałęzie. Poprzeczka
	# odcina ucieczkę, a wolne końce najpierw łapią kostkę, potem nadgarstek.
	if not lewa.is_empty() and not prawa.is_empty():
		var s1: Vector2 = lewa[13]
		var s2: Vector2 = prawa[22]
		var luzy: float = 1.0 - sciagniecie
		_uchwyt(s1, s1 + Vector2(56, 114 + 75 * luz), l + Vector2(-98, -65 * luz), l + Vector2(9, 17), h1 - 3, 18, 19, 51)
		_uchwyt(lewa[11], lewa[11] + Vector2(68, -87 * luz), noga + Vector2(-112, 82), noga + Vector2(2, 39), h1, 19, 14, 58, true)
		_uchwyt(s2, s2 + Vector2(-69, 87 + 109 * luzy), dlon_w + Vector2(91, -47 + 158 * luzy), dlon_w, h2 - 6, 19, 21, 64)
		_uchwyt(prawa[20], s2 + Vector2(-112, -21 + 72 * luzy), dlon_w + Vector2(134, -20 + 98 * luzy), dlon_w + Vector2(9, -11), h2 - 3, 19, 13, 61, true)
		for j in range(13):
			var q: float = u(h2 + j * 2.0, 242 + r(j + 47) * 31)
			var od: Vector2 = s2 if j % 3 == 0 else lewa[15 + (j % 9)]
			var p: Vector2 = _rzut(od, Vector2(258 * (r(77 + j) - 0.41), 311 + 252 * r(38 + j)), q, T.y + 19 * r(j + 2))
			p.x += 63 * sin(7.7 * q + j) * sin(PI * q)
			_lisc(p, 26 + 32 * r(j + 94), 2.77 * j + 7 * q, sin(PI * q), 112 + j, 0.42 + 0.47 * cos(q * 17 + j), ton("d1b476"))
	var nacisk: float = w(h2 - 4, h3, 247, 284)
	olej(5, kolano.lerp(dlon_w, 0.64), Vector2(-94, 126) * e(h2 - 4, h3), -0.58 + 0.24 * impuls, nacisk)
	blask(noga, 91, 56, ton("e9aa4e", 0.75 * puls(h1, 6)))
	blask(tyl, 105, 61, ton("ffae64", 0.74 * puls(h2, 6)))
	blask(dlon_w, 124, 112, ton("f6c361", (0.31 * nacisk + 0.52 * puls(h3, 6)) * moc))
	_odprysk(noga, h1, 176, 138, 19, "746c26", "ffc974")
	_odprysk(tyl, h2, 161, 122, 34, "575525", "bfa659")
	_odprysk(dlon_w, h3, 227, 234, 93, "b0752c", "ffde91")


# 05. Odwrócona rosa. Krople płyną wzdłuż zgiętych źdźbeł, łączą się
# przy końcówkach i zostają w powietrzu po cofnięciu roślin.
func _struga(od: Vector2, cel: Vector2, at: float, idx: int) -> void:
	var a: float = at - 29 + idx * 2
	var wz: float = w(a - 19, a + 1, at, at + 7)
	if wz < 0.01:
		return
	var q: float = u(a, at)
	var tor_nr: int = 2 if idx == 0 else (0 if idx == 1 else 1)
	var cz: Vector2 = tor(tor_nr, q, od, cel)
	var wiel: float = 86 + 42 * e(a - 12, at)
	var poch: float = 0.28 * sin(q * 7.8 + idx) + (0.36 if idx == 2 else -0.21)
	var strumien: PackedVector2Array = PackedVector2Array()
	for j in range(18):
		var g: float = float(j) / 17
		var t: float = q - g * minf(q, 0.78)
		var sr: Vector2 = tor(tor_nr, t, od, cel)
		sr.y += sin(PI * g) * sin(7 * t + idx + f * 0.16) * 25 * q
		strumien.append(sr)
	blask(od, 111, 101, ton("7aa6a4", 0.47 * wz))
	if q > 0.04:
		impasto(strumien, 51 + 14 * idx, ton("13243b", wz), ton("32716e", 0.94 * wz), ton("cbe4bd", wz), 742 + idx, 2.46)
		olej_po_linii(2, strumien, (91 + 57 * q) * wz, 0.97 * wz, true, ton("aacad4"), 6)
	var wym: Vector2 = Vector2(wiel + 22 * idx, wiel - 9 * q)
	olej(1, cz, wym, poch * 0.65, wz, Vector2(0.46, 0.49), ton("b8d6d5"), 6)
	blask(cz, 109, 87, ton("77ccc7", 0.63 * wz))


func _rosa() -> void:
	var fio: Vector2 = A("brzuch") + Vector2(48, 63)
	var reka: Vector2 = A("dlon")
	var mur: Vector2 = S + Vector2(246, 3)
	var atak: Vector2 = B("dlon") + Vector2(-7, 2)
	var oko: Vector2 = B("oko")
	var wilgoc: float = w(g1 - 20, chwyt, 249, 285)
	var cof: float = u(h3 + 2, h3 + 22)
	var buch: float = puls(h3 + 22, 6)
	var nacisk: float = puls(h1, 5) + 0.75 * puls(h2, 6) + 1.15 * puls(h3, 5)
	var blizej: float = w(g1 - 18, g2 - 9, chwyt, wyrzut + 7)
	if not przod:
		_runo(mur.x + 61, 336, "347673", "abdecb", wilgoc + 0.42 * nacisk)
		_runo(T.x - 139, 251, "316968", "e0c58f", 0.67 * w(chwyt, wyrzut, 253, 284))
		blask(mur + Vector2(17, -218), 315, 345, ton("448886", 0.43 * wilgoc + 0.38 * nacisk))
		blask(oko, 251, 192, ton("79d9cc", 0.72 * buch))
		olej(9, mur + Vector2(-93, 3), Vector2(226, 141) * wilgoc, -0.066, wilgoc, Vector2(0.46, 0.85), ton("aeb8bf"), 6)
		var brzeg: Vector2 = T + Vector2(-104, 0)
		olej(2, brzeg, Vector2(-336, 184), -0.06, 0.89 * w(chwyt, wyrzut, h3 + 2, 275), Vector2(0.51, 0.67), ton("8ea7b8"), 6)
		_opar(brzeg + Vector2(0, -43), 326, 0.14, 0.64 * wilgoc, "4c7e77", "d5dfbc", 27)
	else:
		blask(fio, 51, 66, ton("6cbfba", 0.67 * blizej))
		blask(reka, 91, 73, ton("aace9f", 0.44 * wilgoc + 0.29 * nacisk))
		for j in range(17):
			var q: float = u(g1 - 6 + r(318 + j) * 34, g2 + 19 * r(j + 971))
			var v: Vector2 = fio.bezier_interpolate(fio + Vector2(92, -182), mur + Vector2(-8, -122), mur + Vector2(-89 + 231 * r(j + 144), 0), q)
			olej(8, v, Vector2(11 + 12 * r(180 + j), 22) * sin(PI * q), 2.52 - q * 1.76, 0.94)
	# Po ciosie szczyt trawy odskakuje dopiero, gdy ciężar wody znika.
	for j in range(8):
		var blisko: bool = j in [0, 3, 5]
		if przod != blisko:
			continue
		var z: float = r(j * 13 + 184)
		var a: float = g2 - 13 + 24 * z
		var wz: float = e(a, a + 41)
		if wz < 0.01:
			continue
		var pocz: Vector2 = mur + Vector2((j - 3.9) * 38 + 22 * z, 17 if blisko else -5)
		var wys: float = (84 + 136 * z) * (0.75 if blisko else 1.23)
		var zwrot: float = -1.0 if j > 4 else 1.0
		var od: float = 0.15 * sin(f * 0.082 + j) - 0.37 * nacisk + 0.17 * puls(h3 + 11, 6)
		var chwila: float = e(h3 + 6 + j * 2, 279)
		var roz: float = wys * wz * (1.0 - 0.46 * chwila)
		olej(7, pocz, Vector2(zwrot * roz * (0.69 + 0.33 * z), roz), od * 0.68, wilgoc, Vector2(0.08, 0.94), ton("d5eee4" if blisko else "81a995"))
		for i in range(5):
			var ucieczka: float = fposmod((f - chwyt) / (48 + 14 * z) + r(90 + j * 5 + i), 1.0)
			var q: float = minf(1, ucieczka * 2.51)
			var szczyt: Vector2 = pocz + Vector2(zwrot * 0.53 + 0.3 * od, -0.77) * roz
			var p: Vector2 = pocz.bezier_interpolate(pocz + Vector2(0, -0.66 * roz), szczyt + Vector2(-zwrot * roz * 0.29, -27), szczyt, q)
			var lot: float = maxf(0, ucieczka - 0.4) * 1.667
			p += Vector2(31 * sin(f * 0.097 + i) - 63 * nacisk, -185 - z * 116) * lot
			var dl: float = 8.3 + 14 * r(j + i * 6 + 34)
			olej(8, p, Vector2(dl * (1 - 0.27 * lot), dl * (1 + 0.49 * lot)), od + 3.14 * lot, sin(PI * ucieczka) * wilgoc)
	if not przod:
		return
	for i in range(3):
		var at: float = h1 + 18 * i
		var a: float = g2 - 4 + 19 * i
		var wz: float = e(a, at - 29)
		var prost: float = puls(at + 1, 5)
		var al: float = w(a, a + 22, at + 3, at + 17) if i < 2 else w(a, a + 22, h3 + 22, h3 + 29)
		var polozenie: Vector2 = mur + Vector2(119 - 69 * i, -146 - 128 * i)
		var p: Vector2 = mur.lerp(polozenie, wz)
		p += Vector2(17 * sin(i * 5 + f * 0.057) - 31 * prost, 9 * sin(i + f * 0.148)) * wz
		_struga(atak, p, at, i)
		var naciag: float = 1 - 0.46 * prost
		var dl: float = (73 + 21 * i) * wz
		var kat: float = -0.19 + 0.27 * sin(f * 0.1 + i) - 0.41 * prost
		if i == 2 and cof > 0:
			var torp: Vector2 = tor(0, cof, p, oko)
			var k: Vector2 = tor(0, maxf(0, cof - 0.58), p, oko)
			var obrot: float = (torp - k).angle()
			var woda: PackedVector2Array = _luk(k, k.lerp(torp, 0.54) - Vector2(0, 70), torp + Vector2(-39, 38), torp)
			olej_po_linii(2, woda, -178, sin(PI * cof), true, ton("c9e4ed"), 6)
			p = torp
			kat = obrot - PI * 0.5
			naciag -= 0.31 * sin(PI * cof)
		blask(p, 161, 133, ton("94d1c5", al * (0.33 + 0.48 * prost)))
		olej(8, p, Vector2(dl * naciag, dl * (2.12 - naciag)), kat, al)
		_odprysk(polozenie, at, 199 + 38 * i, 137 + 41 * i, 81 + i, "27747a", "bfede2")
		var kaluza: Vector2 = Vector2(polozenie.x + i * 71, S.y + 13 * i)
		olej(2, kaluza, Vector2(163 + 133 * e(at + 9, at + 26), 68 + 115 * puls(at + 19, 7)), -0.1, w(at + 6, at + 22, 255, 282), Vector2(0.62, 0.71), ton("96bcae"), 6)
	var oslep: float = w(h3 + 18, h3 + 24, 253, 283)
	blask(oko, 86, 93, ton("cfe9cf", 0.71 * oslep * moc))
	olej(8, oko, Vector2(-131 - 65 * buch, 135 + 51 * buch), 1.64 + 0.69 * e(h3 + 21, 256), oslep, Vector2(0.46, 0.73), ton("afcfca"), 6)
	_odprysk(oko, h3 + 21, 217, 267, 121, "206267", "efebc6")
	for i in range(11):
		var t: float = u(h3 + 24 + 13 * r(46 + i), 264 + 19 * r(279 + i))
		var p: Vector2 = oko + Vector2(53 * r(41 + i) - 26 + 26 * t, 14 + (83 + 146 * r(i + 97)) * t * t)
		olej(8, p, Vector2(7 + 7 * r(960 + i), 14 + 19 * t), 0.16, sin(PI * t))

