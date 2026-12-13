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
	var szer: float = 0.24 + 0.34 * absf(cos(kat * 1.36))
	var wierzch: Vector2 = Vector2.from_angle(kat) * dl
	if dl > 3.7:
		plama(p + Vector2(0, dl * 0.16), dl * 1.06, dl * szer * 1.11, ton("241816", al * 0.48), kat - 0.09)
	plama(p, dl, dl * szer, ton(barwa, al), kat)
	plama(p + Vector2(-0.15, -0.13) * dl, dl * 0.56, dl * szer * 0.68, ton(blik, al), kat - 0.09)
	if dl > 3.7:
		plama(p - wierzch * 0.42 - Vector2(0, dl * 0.19), dl * 0.34, dl * 0.12, ton(blik, al * 0.93), kat - 0.22)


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
	# Po jasnej stronie łodygi pędzel podnosi się kilkakrotnie. Każde
	# przetarcie idzie ze styczną materiału i wygasa pod zginającym się liściem.
	if szer < 6.1 or pts.size() < 5:
		return
	var dlugosc: float = 0
	for j in range(1, pts.size()):
		dlugosc += pts[j - 1].distance_to(pts[j])
	var odleglosc: float = smoothstep(16, 75, dlugosc)
	if odleglosc < 0.01:
		return
	for j in range(3 if szer > 14 else 2):
		var g: int = idx * 23 + 43 * j
		var odwrot: float = -1.0 if j == 1 else 1.0
		var pocz: float = 0.055 + 0.253 * j + 0.18 * r(41 + g)
		var zasieg: float = 0.14 + 0.25 * r(21 + g)
		var lin: PackedVector2Array = PackedVector2Array()
		for k in range(9):
			var t: float = minf(0.978, pocz + zasieg * k / 8.0)
			var q: float = t * (pts.size() - 1)
			var i: int = mini(int(q), pts.size() - 2)
			var v: Vector2 = (pts[mini(i + 2, pts.size() - 1)] - pts[maxi(0, i - 1)]).normalized()
			var normal: Vector2 = v.orthogonal()
			var uklad: float = odwrot * (0.27 + 0.075 * sin(t * 11.6 + idx + f * 0.046))
			lin.append(pts[i].lerp(pts[i + 1], q - i) + normal * (uklad * szer * sqrt(maxf(0, sin(PI * t)))))
		var odcien: Color = cien if j == 1 else miod
		var sila: float = al * odleglosc * (0.56 if j == 1 else 0.47)
		impasto(lin, maxf(2.61, szer * 0.22), Color(zielen, 0.19 * sila), Color(odcien, 0.72 * sila), Color(odcien, sila), 443 + g, 0.8)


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
	var n: int = 24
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
			var zalom: float = 0.12 * sin(11 * q - 2.1 * fa + f * 0.043)
			var reflek: float = 0.29 * fa * fa + zalom * fa
			var oswietlenie: float = exp(-pow((q - blysk + reflek) * 6.56, 2.0))
			var przebarwienie: Color = tint * (0.78 + 0.2 * rozw - lewy * 0.5 + fala)
			przebarwienie += Color(0.58, 0.39, 0.09) * oswietlenie
			var zyla: float = exp(-pow(15 * (fa + 0.087 * sin(3.63 * q)), 2))
			przebarwienie += Color(0.19, 0.142, 0.051) * zyla * (0.31 + oswietlenie)
			przebarwienie *= 1.0 + zalom * smoothstep(0.04, 0.31, absf(fa)) - 0.21 * (1 - smoothstep(0.01, 0.18, q))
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
	var od: Vector2 = baza - d1 * (0.018 if idx == 0 else 0.104)
	var ped: PackedVector2Array = _luk(od, baza + d1, baza + d2 + ruch * 0.34, baza + kon * 1.09 + ruch * roz, wz, 25)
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


# Nasada leja jest niemal pozioma. Przekroje przy ziemi układamy
# równolegle do tafli, inaczej zakręt odwracał spód fali pod ścieżkę.
func _lej_wody(pts: PackedVector2Array, al: float) -> void:
	var prost: Rect2 = _wycinki[68]
	var kartka: Texture2D = _paleta[6]
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var sz: int = 8
	for j in range(pts.size()):
		var t: float = float(j) / (pts.size() - 1)
		var od: Vector2 = pts[j]
		var odejscie: float = smoothstep(0.0, 0.21, t)
		var odleglosc: float = smoothstep(0.0, 124.0, S.y - od.y)
		var nachyl: float = (0.36 * sin(t * 7.3 - 1.8) + 0.086 * sin(0.076 * f + 11 * t)) * odleglosc
		var os: Vector2 = Vector2.RIGHT.rotated(nachyl)
		for i in range(sz + 1):
			var x: float = float(i) / sz
			var wir: float = sin(t * 9.1 + 4.3 * x - f * 0.094)
			var szer: float = 228 * (0.69 + 0.26 * odejscie + 0.059 * wir)
			var v: Vector2 = od + os * ((0.5 - x) * szer)
			v.y = minf(S.y + 14 + 2.8 * wir, v.y + (4 * wir - 13 * absf(x - 0.5)) * odleglosc)
			xy.append(v)
			uv.append((prost.position + Vector2(x, 1 - t) * prost.size) / kartka.get_size())
			var refleks: float = exp(-pow((x - 0.41 - 0.14 * wir) * 4.5, 2))
			var c: Color = ton("90bcbc") * (0.88 + 0.19 * wir + 0.29 * refleks)
			kol.append(Color(c, al * odejscie * (0.42 + 0.58 * odleglosc)))
	_trasa(xy, uv, kol, pts.size(), sz + 1, kartka)
	var slady: Vector2 = pts[mini(6, pts.size() - 1)]
	slady.y = S.y - 7
	olej(2, slady, Vector2(192, 47 + 6 * sin(0.084 * f)), -0.07, 0.68 * al, Vector2(0.47, 0.59), ton("8cabb1"), 6)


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
			var lej: PackedVector2Array = _luk(az + Vector2(160, 21), az + Vector2(-187, 29), dlon + Vector2(156, 98), dlon + Vector2(0, -104), e(g1 - 16, chwyt), 30)
			_lej_wody(lej, cisnienie * 0.81)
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
	var cisza: float = w(h1 - 1, h1 + 6, h3 + 14, 273)
	plama(usta + Vector2(-1, 5), 18, 8, ton("381d17", 0.61 * cisza), -0.26)
	_wachlarz(usta, Vector2(-89, 49), Vector2(-96, -81), Vector2(-239, -109), h1 - 1, w(h1 - 1, h1 + 6, h3 + 18, 277), 0)
	if cisza > 0.01:
		var podparcie: PackedVector2Array = _luk(usta + Vector2(-18, 8), usta + Vector2(-9, 6), usta + Vector2(-8, -3), usta + Vector2(9, -1), 1.0, 8)
		impasto(podparcie, 5.2, ton("36291a", cisza), ton("976136", cisza), ton("f7c169", cisza), 772, 1.28)
		blask(usta + Vector2(-1, 12), 21, 14, ton("d5923d", 0.52 * cisza * gardlo))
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
# Na płatkach ślad pędzla zostaje w układzie tkaniny płatka.
# Cień sąsiedniego płatka przesuwa się zgodnie z jej nachyleniem.
func _platki(sr: Vector2, wymiar: Vector2, kat: float, idx: int, al: float, tint: Color, roz: float, oddech: float) -> void:
	if al < 0.008 or absf(wymiar.x) < 1:
		return
	var drugi: bool = idx % 4 == 1
	var atlas: Texture2D = _paleta[7 if drugi else 1]
	var prost: Rect2 = _wycinki[76 if drugi else 13]
	var pivot: Vector2 = Vector2(0.29, 0.95) if drugi else Vector2(0.24, 0.94)
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var n: int = 12 if wymiar.y > 71 else 8
	var skos: float = sin(kat) * signf(wymiar.x)
	for j in range(n + 1):
		var y: float = float(j) / n
		var miekki: float = 1 - smoothstep(0.09, 0.75, y)
		for i in range(n + 1):
			var x: float = float(i) / n
			var q: Vector2 = Vector2(x, y)
			var kier: Vector2 = q - Vector2(0.51, 0.48)
			var skraj: float = smoothstep(0.11, 0.48, kier.length()) * (1 - smoothstep(0.65, 0.9, y))
			var ruch: float = sin(6.7 * x - f * 0.12 + 3.35 * idx + y * 1.94)
			var pasmo: float = cos(10.3 * x + 5.7 * y + 0.83 * skos)
			var nacisk: float = (0.047 * ruch + 0.087 * oddech) * skraj
			var p: Vector2 = q - pivot
			p.x += nacisk * (0.46 + miekki) + kier.x * skraj * (0.072 * pasmo - 0.143 * (1 - roz))
			p.y += 0.021 * miekki * ruch + kier.y * nacisk + 0.041 * skraj * skos
			xy.append(sr + (wymiar * p).rotated(kat))
			uv.append((prost.position + q * prost.size) / atlas.get_size())
			var ogrzanie: float = 0.23 * miekki + 0.17 * skraj * (1 + pasmo) - 0.14 * skos * (x - 0.48)
			var c: Color = tint * (0.91 + 0.11 * ruch * skraj + 0.086 * oddech)
			c += Color(0.74, 0.53, 0.37) * ogrzanie
			kol.append(Color(c, al))
	_trasa(xy, uv, kol, n + 1, n + 1, atlas)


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
	plama(p + Vector2(7, 0), 0.32 * gl * wz, 0.067 * gl * wz, ton("120d15", 0.69 * al), -0.07)
	_ped(lancuch, minf(13, 5 + wys * 0.026) * wz, al, idx + 126, true)
	_lisc(lancuch[4], minf(108, wys * 0.49) * wz, -bok * (1.26 + 0.31 * opad) + 0.14 * zgiecie, al, idx, 0.44, tint)
	if wys > 184:
		_lisc(lancuch[9], 71 * wz, bok * (0.92 + 0.29 * zgiecie), al, idx + 1, 0.33, ton("c49f89"))
	var sr: Vector2 = lancuch[-1].lerp(lancuch[-2], 0.29)
	var kat: float = 0.41 * zgiecie + 0.6 * odbicie + (opad * 0.84 + 0.67 * (1 - roz)) * bok
	# Pęd wchodzi pod kielich. Przy skrajnym pochyleniu sam zwężony
	# koniec łodygi mógłby znikać pod ażurowym brzegiem malatury.
	var wychyl: float = kat - 0.46 * bok
	var nasada: Vector2 = sr + Vector2(gl * bok * 0.074, -gl * 0.143).rotated(wychyl) * wz
	if idx % 6 == 2:
		nasada = sr + Vector2(0.012 * gl * bok, -gl * 0.18).rotated(kat * 0.44) * wz
	var szypulka: PackedVector2Array = _luk(lancuch[-3], lancuch[-2], sr, nasada, 1, 9)
	impasto(szypulka, minf(10.5, 4.4 + gl * 0.042) * wz, ton("24231c", al), ton("5b6842", al), ton("b5ae6c", al), idx + 88, 1.32)
	if idx % 6 == 2:
		olej(4, sr, Vector2(gl * bok, gl * 1.18) * wz, kat * 0.44, al, Vector2(0.06, 0.94), tint)
		return
	blask(sr - Vector2(0, 0.23 * gl), 1.3 * gl, 0.93 * gl, ton("aa3621", al * roz * (0.29 + wdech * 0.41)))
	var sz: float = gl * wz * (0.19 + 0.81 * roz) * (1.0 - 0.19 * absf(zgiecie))
	_platki(sr, Vector2(bok * sz, gl * wz * zakres), wychyl, idx, al, tint, roz, wdech)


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
			olej(7, p, Vector2(24 + 24 * r(17 + j), 14 + 11 * cos(j + 14 * q)), j + 4.37 * q, sin(PI * q), Vector2(0.5, 0.5), ton("dda398"), 7)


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
		for j in range(37):
			glowna.append(_naczynie(zasieg * j / 36, nasada, punkt, napor))
		var szer: float = 256 * pow(zasieg, 0.72) * (1.0 - 0.44 * wstecz)
		var barwa: Color = Color.WHITE.lerp(ton("e5c193"), przejecie)
		_blaszka(6, glowna, szer, mocno, e(wyrzut - 5, h1 + 3) * (1 - 0.85 * wstecz), barwa, 1.26 - 1.74 * wstecz)
		_ped(glowna, 18 * zasieg, 0.76 * mocno, 716)
		# Krótkie, rozchodzące się od nerwu przetarcia. Nie wychodzą
		# poza zwinięty liść, gdy cofa się do dłoni.
		for k in range(5):
			var h: int = 7 + k * 4
			var a: Vector2 = glowna[h]
			var v: Vector2 = (glowna[h + 5] - glowna[h]).normalized()
			var bokiem: Vector2 = v.orthogonal() * (1 if k % 2 == 1 else -1)
			var dl: float = szer * (0.084 + 0.054 * r(41 + k)) * napor
			var swiatlo: float = mocno * napor * smoothstep(16, 33, dl) * (0.21 + 0.57 * puls(h1 + 16 - 2 * k, 5))
			var nerw: PackedVector2Array = _luk(a, a + v * (dl * 0.49), a + (v + bokiem * 0.59) * dl, a + (v * 1.74 + bokiem) * dl, 1, 9)
			impasto(nerw, 5.1, ton("522d19", swiatlo), ton("be8031", swiatlo), ton("ffe8a6", swiatlo), 99 + k, 1.47)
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
			var dociag: float = e(h1 - 2 + j, h2 - 2)
			var poluzowanie: float = sin(0.24 * f - 2.8 * j) * puls(h2 + 3, 7)
			var nacisk: float = 0.38 + 0.53 * r(61 + j) + 0.14 * poluzowanie
			var lin: PackedVector2Array = _luk(od, od + kier * 0.29 + bok1 * nacisk, cel - kier * 0.41 - bok1 * 0.41 + Vector2(0, poluzowanie * 6), cel, dociag)
			plama(lin[-1], 6 * dociag, 3 * dociag, ton("381615", pustka * 0.51), kier.angle())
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
		plama(a, 4.6 * q, 2.4 * q, ton("622d15", 0.79 * al), 0.38)
		_ziarno(nic[8], 4.5 * q, 0.33 * strona, al, "98642c", "ffda80")
		blask(sr, 42, 27, ton("fad561", 0.83 * al * puls(chwila + 8, 4)))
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
		plama(sr + Vector2(17, 7), dl * 0.63, dl * 0.104, ton("210e0b", al * (0.53 - 0.24 * wyrwane)), 0.082 * sin(7 * j))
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
		var nr_wezla: int = 1 + j * 2
		var sr: Vector2 = petla[nr_wezla]
		var wym: float = (0.36 + r(88 + idx + j) * 0.38) * szer
		var kier: Vector2 = (petla[nr_wezla + 1] - petla[nr_wezla - 1]).normalized()
		var zewnetrzny: Vector2 = kier.orthogonal() * (1 if (idx + j) % 2 == 0 else -1)
		var kant: Vector2 = sr + zewnetrzny * (0.18 * szer + 0.071 * wym)
		_ziarno(kant, wym * (0.31 + 0.18 * r(317 + idx * 5 + j)), kier.angle() + 0.16, 0.74 * al * t, "635325", "f9cc69")
		if r(309 + 7 * idx + j) > 0.54:
			var ostrze: Vector2 = kant - kier * wym * 0.49 + zewnetrzny * wym * 0.76
			var wlos: PackedVector2Array = _luk(sr, kant + kier * 2, kant + zewnetrzny * 3, ostrze, t, 6)
			impasto(wlos, 3.9, ton("3b301a", al * t), ton("8c783b", al * t), ton("e9c576", 0.83 * al * t), 110 + j, 1.65)


# Zgrubienie w miejscu, w którym łodyga wychodzi zza kostki.
# Na styku pędów w cieniu zostaje skrawek skórki oświetlony od boku.
func _kolanko(p: Vector2, kat: float, al: float, roz: float, ruch: float) -> void:
	if al < 0.01:
		return
	var styczna: Vector2 = Vector2.from_angle(kat) * roz
	var n: Vector2 = styczna.orthogonal()
	plama(p + Vector2(3, 5), roz * 0.95, 0.58 * roz, ton("1d130d", al * 0.61), kat)
	var zakret: PackedVector2Array = _luk(p - n * 1.1 + styczna * 0.24, p - styczna * 0.5 - n * 0.65, p - styczna * 0.49 + n * 0.76, p + styczna * 0.19 + n, 1, 10)
	impasto(zakret, roz * 0.89, ton("2c2d16", al), ton("6c7136", al), ton("d5ac55", al), 158, 1.74)
	var ogonek: Vector2 = p + n * 0.27 - styczna * 0.21
	_lisc(ogonek, roz * 1.82, kat + 0.26 * ruch, al, 183, 0.55, ton("c0b27a"))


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
	var docisk: float = w(h1 - 4, h1 + 6, 248, 282)
	var docisk2: float = w(h1 + 9, h2 + 5, 253, 284)
	_kolanko(l, -0.58, docisk, 15, impuls)
	_kolanko(pr, 1.03, docisk, 14, -impuls)
	_kolanko(l2, -2.91, docisk2, 17, impuls)
	_kolanko(pr2, 0.45, docisk2, 18, -impuls)
	var nacisk: float = w(h2 - 4, h3, 247, 284)
	plama(kolano.lerp(dlon_w, 0.64) + Vector2(7, 5), 43, 58, ton("1a150d", 0.52 * nacisk), -0.52)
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
	if q > 0.02:
		var odl: float = smoothstep(0.02, 0.36, q)
		impasto(strumien, (51 + 14 * idx) * odl, ton("13243b", wz), ton("32716e", 0.94 * wz), ton("cbe4bd", wz), 742 + idx, 2.46)
		olej_po_linii(2, strumien, (91 + 57 * q) * wz * odl, 0.97 * wz * odl, true, ton("aacad4"), 6)
	var wym: Vector2 = Vector2(wiel + 22 * idx, wiel - 9 * q)
	olej(1, cz, wym, poch * 0.65, wz, Vector2(0.46, 0.49), ton("b8d6d5"), 6)
	blask(cz, 109, 87, ton("77ccc7", 0.63 * wz))


# Zwierciadło zewnętrzne i środek kropli pracują w przeciwfazie.
# Załamanie ciepłej plamy biegnie pod powierzchnią aż po zimny odblask traw.
func _soczewka(p: Vector2, wymiar: Vector2, kat: float, al: float, at: float, idx: int) -> void:
	if al < 0.01 or wymiar.x < 1:
		return
	var atlas: Texture2D = _paleta[1]
	var prost: Rect2 = _wycinki[18]
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var n: int = 17
	var nacisk: float = puls(at + 1, 4)
	var odbicie: float = puls(at + 6, 4)
	var sila: float = nacisk - 0.62 * odbicie
	for j in range(n + 1):
		var y: float = float(j) / n
		var wierzch: float = 1 - smoothstep(0.08, 0.47, y)
		for i in range(n + 1):
			var x: float = float(i) / n
			var q: Vector2 = Vector2(x, y)
			var bok: float = 2 * x - 1
			var ruch: float = sin(f * 0.142 + 4.9 * y + 3.8 * x + 2.71 * idx)
			var os: Vector2 = q - Vector2(0.5, 0.5)
			os.x += 0.017 * ruch - 0.13 * sila * exp(-pow((y - 0.53) * 5.2, 2)) + wierzch * 0.079 * ruch
			os.y -= bok * (0.054 * sila - 0.012 * ruch)
			var promien: float = sin(PI * x) * sin(PI * y)
			var plusk: float = 0.038 * promien * (ruch + 1.41 * sila)
			var odblask: float = exp(-pow((x - 0.35 - 0.079 * ruch + 0.06 * sila) * 9.2, 2) - pow((y - 0.44) * 6.7, 2))
			var glebszy: float = exp(-pow((x - 0.64 + 0.08 * ruch) * 8.4, 2) - pow((y - 0.73) * 7.3, 2))
			var odcien: Color = Color.WHITE * (0.94 + 0.061 * ruch)
			odcien += Color(0.46, 0.36, 0.17) * odblask + Color(0.13, 0.42, 0.51) * glebszy
			xy.append(p + (wymiar * os).rotated(kat))
			uv.append((prost.position + (q + Vector2(plusk, plusk * -0.72)) * prost.size) / atlas.get_size())
			kol.append(Color(odcien, al))
	_trasa(xy, uv, kol, n + 1, n + 1, atlas)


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
			var zwin: float = smoothstep(0, 0.36, cof)
			var woda: PackedVector2Array = _luk(k, k.lerp(torp, 0.54) - Vector2(0, 70) * zwin, torp + Vector2(-39, 38) * zwin, torp, 1, 28)
			olej_po_linii(2, woda, -178 * (0.39 + 0.61 * zwin), sin(PI * cof), true, ton("c9e4ed"), 6)
			p = torp
			kat = lerp_angle(kat, obrot - PI * 0.5, smoothstep(0, 0.23, cof))
			naciag -= 0.31 * sin(PI * cof)
		blask(p, 161, 133, ton("94d1c5", al * (0.33 + 0.48 * prost)))
		_soczewka(p, Vector2(dl * naciag, dl * (2.12 - naciag)), kat, al, at, i)
		var refleks: Vector2 = Vector2(p.x, T.y + 3)
		plama(refleks, 0.75 * dl, 0.111 * dl, ton("add1b8", 0.24 * al * (0.36 + prost)), 0.065)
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

func domaluj() -> void:
	if f <= g1 - 20 or f >= 287:
		return
	if ma_augment("zielnik_pelni"):
		_zielnik_pelni()
	match nr:
		1:
			if ma_augment("rozsiew_paproci"):
				_rozsiew_paproci()
		2:
			if ma_augment("makowe_pole") and wariant.get("sen", true):
				_makowe_pole()
		3:
			if ma_augment("szew_dla_sasiada"):
				_szew_dla_sasiada()
		4:
			if ma_augment("parzaca_pokrzywa") and int(wariant.get("trafienia",1))>0:
				_parzaca_pokrzywa()
		5:
			if ma_augment("rosa_dla_wszystkich"):
				_rosa_dla_wszystkich()


# Zielnik otwiera się od ogonka. Osiem kropli spoczywa w zagłębieniach
# piórek, potem każda w innym momencie wtacza się do kielicha.
func _zielnik_pelni() -> void:
	var reka: Vector2 = A("dlon")
	var nasada: Vector2 = A("druga").lerp(reka, 0.79)
	var bud: float = w(g1 - 20, g2 - 2, wyrzut - 6, wyrzut + 14)
	var przegub: float = sin(0.082 * f + 0.36)
	var wz: float = e(g1 - 20, g2 - 4)
	var zar: float = w(g1 - 13, chwyt, h3 + 6, 259)
	var zbior: float = e(chwyt - 21, wyrzut + 3)
	var ciezar: float = puls(wyrzut - 3, 7)
	var kontakt: float = puls(h1 + 1, 5) + 0.79 * puls(h2 + 1, 6) + 1.14 * puls(h3 + 1, 6)
	var kon: Vector2 = nasada + Vector2(109 + 19 * przegub + 51 * zbior, -143 - 51 * wz + 83 * zbior) * wz
	var ped: PackedVector2Array = _luk(nasada, nasada + Vector2(-41, -48) * wz, kon + Vector2(-31, -42 * przegub), kon, wz, 26)
	if bud > 0.006:
		if not przod:
			blask(nasada, 153, 151, ton("c69736", bud * (0.34 + 0.17 * ciezar)))
			blask(ped[18], 119, 133, ton("ecb33d", 0.39 * bud))
		else:
			_blaszka(1, ped, 152 * wz, bud * 0.96, wz, ton("fbca74"), 1.43 * wz - 0.26)
			impasto(ped, 9.5 * wz, ton("422416", bud), ton("ba7631", bud), ton("ffec8c", bud), 512, 1.47)
			for i in range(8):
				var uklad: int = [4, 6, 9, 11, 14, 17, 19, 22][i]
				var bok: float = [-18.0, 27.0, -31.0, 45.0, -38.0, 32.0, -24.0, 16.0][i]
				var start: float = g1 - 11 + i * 2.71
				var q: float = e(chwyt - 14 + i * 3, wyrzut - 10 + i * 1.56)
				var ros: float = w(start, start + 16, wyrzut - 9 + i * 1.51, wyrzut + 1 + i * 1.57)
				var k: float = lerpf(uklad, 25.99, q)
				var v: int = int(k)
				var s: Vector2 = ped[v].lerp(ped[v + 1], k - v)
				s += Vector2(bok, 0.38 * bok + 3 * sin(i + f * 0.141)) * wz * (1 - smoothstep(0, 0.61, q))
				var wym: float = (16 + r(96 + i) * 13 + 4 * sin(PI * q)) * wz
				blask(s, 29, 33, ton("ffc345", 0.39 * ros))
				olej(8, s, Vector2(0.94, 1.0 - 0.19 * cos(PI * q)) * wym, 0.25 * sin(i + f * 0.09), ros, Vector2(0.5, 0.58), ton("ffdc6b"))
				plama(s - Vector2(2, 1), 0.18 * wym, 0.09 * wym, ton("fff7a4", ros), -0.69)
			var wiel: float = (33 + 59 * zbior + 32 * ciezar) * wz
			olej(2, ped[-1], Vector2(1.13, 1) * wiel, 0.42 + 0.34 * ciezar, bud, Vector2(0.08, 0.95), ton("ffe8a6"))
			blask(ped[-1], 69, 72, ton("ffce56", 0.49 * bud * zbior))
			blask(reka, 67, 55, ton("ffc954", 0.34 * bud + 0.23 * ciezar))
	# Odbicie przechodzi po materiale konkretnego czaru. Przy mokrej
	# trawie zostaje przy kroplach, przy więzach biegnie pod ziemią.
	var lot: float = u(wyrzut - 5, h1)
	var cel: Vector2 = B("oko") + Vector2(-11, 23)
	var odblask: Vector2 = tor(1, lot, kon, cel)
	match nr:
		2:
			cel = T + Vector2(-37, -67 - e(h1, h3) * 203)
			odblask = kon.lerp(cel, lot) + Vector2(0, 101 * sin(PI * lot))
		3:
			cel = B("dlon").lerp(B("piers"), 0.49) + Vector2(-9, 15)
			var zrost: Vector2 = reka.lerp(A("brzuch") + Vector2(32, 7), e(h1 + 1, h2 + 5))
			var napor: float = w(wyrzut + 7, h1, h2 + 1, h3 + 6)
			odblask = _naczynie(lot * (1 - u(h1 + 4, h3 + 1)), zrost, cel, napor)
			cel = cel.lerp(zrost, e(h2, h3))
		4:
			cel = B("stopa").lerp(B("dlon"), e(h1, h3)) + Vector2(8, -24)
			odblask = kon.lerp(S + Vector2(145, -13), smoothstep(0, 0.42, lot)).lerp(cel, smoothstep(0.38, 1, lot))
		5:
			var poziom: float = 1.0 + e(h1, h2) + e(h2, h3)
			cel = S + Vector2(434 - 69 * poziom, -15 - 128 * poziom)
			cel = tor(0, u(h3 + 2, h3 + 22), cel, B("oko"))
			odblask = kon.lerp(cel, lot)
	var swiatlo: float = w(wyrzut - 7, wyrzut + 8, h3 + 14, 269)
	if not przod:
		blask(odblask, 167, 162, ton("d99832", 0.37 * swiatlo))
		blask(cel, 194, 169, ton("eebb49", (0.25 * swiatlo + 0.27 * kontakt) * moc))
		_runo(odblask.x, 294, "8c5e22", "f9cc69", 0.72 * swiatlo)
		_runo(S.x + 59, 329, "8e6825", "efd47c", 0.79 * zar)
	else:
		blask(A("oko") + Vector2(5, 27), 73, 62, ton("ffdd7a", 0.39 * zar))
		blask(odblask, 87, 67, ton("ffc855", swiatlo * (0.21 + 0.19 * kontakt)))
		for j in range(23):
			var z: float = r(j * 3 + 863)
			var q: float = u(wyrzut - 3 + 24 * z, h3 + 15 + 14 * z)
			if q <= 0 or q >= 1:
				continue
			var faza: float = j * 2.76 + f * (0.061 + z * 0.038)
			var p: Vector2 = odblask + Vector2((42 + 99 * z) * cos(faza), (28 + 73 * z) * sin(faza) - 48 * q)
			var al: float = sin(PI * q)
			if j % 6 == 1:
				_lisc(p, 26 + 23 * z, faza - 0.34, 0.72 * al, j, 0.44 + 0.34 * sin(faza), ton("ffc26a"))
			else:
				_ziarno(p, 3.2 + 5.1 * z, faza + 1.17, al, "ce872d", "ffef9a")
	if f < h3 - 6:
		return
	_deszcz_ziela(S, A("piers"), 0)
	var druzyna: PackedVector2Array = sasiedzi(true)
	if wariant.has("druzyna"):
		druzyna.clear()
		for xy in wariant["druzyna"]:
			var celownik: Vector2 = miejsce(xy, Vector2.INF)
			if celownik.is_finite() and not druzyna.has(celownik):
				druzyna.append(celownik)
	for i in range(druzyna.size()):
		var stopy: Vector2 = druzyna[i]
		if stopy.distance_to(S) > 24:
			_deszcz_ziela(stopy, stopy - Vector2(0, 227), i + 1)


func _deszcz_ziela(stopy: Vector2, piers: Vector2, idx: int) -> void:
	var start: float = h3 - 6 + 2.5 * idx
	var rosa: float = w(start, start + 17, 264, 287)
	if rosa < 0.006:
		return
	var z: float = u(start, 275)
	var os: Vector2 = piers.lerp(stopy, z * z) + Vector2(19 * sin(idx + 5.41 * z), -169 * (1 - z))
	if not przod:
		blask(os, 123, 153, ton("f7bd4c", 0.39 * rosa))
		blask(stopy, 127, 44, ton("c48c32", rosa * 0.49))
		for j in range(2):
			var bok: float = -1 if j == 0 else 1
			var los: float = r(933 + 48 * idx + j * 13)
			var roz: float = e(start + 9 + 3 * j, start + 24 + 6 * j + 13 * los)
			var p: Vector2 = stopy + Vector2((14 + 19 * los) * bok, -4 + 8 * sin(7 * idx + j))
			var kon: Vector2 = p + Vector2(bok * (53 + 68 * los + sin(f * 0.09 + idx) * 19), -73 - 93 * r(idx + j + 98))
			var kiel: PackedVector2Array = _luk(p, p + Vector2(bok * (11 + 42 * los), -18), kon + Vector2(-51 * bok, 13 + 36 * los), kon, roz)
			var motyw: int = 1 if (idx + j) % 2 == 0 else 6
			_blaszka(motyw, kiel, (54 + 43 * los) * bok * roz, 0.78 * rosa, roz, ton("e5c573"), roz * 1.37 - 0.22)
			blask(p, 71, 17, ton("8c5527", 0.47 * rosa))
		return
	var fala: float = puls(start + 24, 9)
	blask(piers, 76, 88, ton("fff096", 0.36 * fala))
	for j in range(39):
		var k: int = 1531 + 123 * idx + j * 5
		var los: float = r(k)
		var q: float = u(start + 14 * los, 268 + 17 * r(k + 3))
		if q <= 0 or q >= 1:
			continue
		var x: float = r(k + 1) - 0.5
		var wah: float = 6.42 * q + j * 2.74
		var od: Vector2 = piers + Vector2(212 * x, -137 - 102 * r(k + 2))
		var cel: Vector2 = stopy + Vector2(268 * x, 12 - 38 * r(k + 5))
		var p: Vector2 = od.bezier_interpolate(od + Vector2(87 * x, 106), piers + Vector2(123 * x, 24), cel, q)
		p.x += (11 + 22 * los) * sin(wah)
		var a: float = rosa * sin(PI * pow(q, 0.86))
		if j % 15 == 3:
			var wiel: float = 14 + 18 * los
			var kat: float = 0.53 * j + (7.12 + los * 4.93) * q + 0.31 * sin(wah)
			olej(6, p, Vector2(wiel * (0.41 + 0.54 * absf(cos(kat))), wiel), kat, a * 0.86, Vector2(0.52, 0.5), ton("ffdb79"))
		else:
			_ziarno(p, 2.7 + 7.6 * los, 1.51 + 0.81 * cos(wah), a, "c98629", "fff0ad")
			if j % 3 == 2:
				blask(p, 14, 21, ton("ffcf61", a * 0.37))


# Zarodnie pękają trzykrotnie. Każdy podmuch ma cięższe, niżej lecące
# łuski i jaśniejszy pył, który wraca pod brodę drugiego celu.
func _rozsiew_paproci() -> void:
	if f < h1 - 1:
		return
	var inni: PackedVector2Array = sasiedzi(false)
	var usta: Vector2 = B("oko") + Vector2(-11, 23)
	for i in range(inni.size()):
		var stopy: Vector2 = inni[i]
		var strona: float = -1 if stopy.x < T.x else 1
		var cel: Vector2 = stopy + Vector2(-16, -309 + 9 * sin(i * 5.2))
		var zamilk: float = w(h3 + 13, h3 + 27, 257, 283)
		var trwanie: float = w(h1 + 8, h2 + 9, h3 + 27, 281)
		var cien: Vector2 = cel + Vector2(9, 27)
		if not przod:
			blask(cien, 146, 115, ton("8abc63", 0.61 * trwanie))
			blask(stopy, 151, 59, ton("80a445", 0.43 * trwanie))
		for k in range(3):
			var at: float = [h1, h2, h3][k]
			var czas: float = 16 + 2.4 * k + 0.014 * absf(cel.x - usta.x)
			if f <= at or f > at + czas + 25:
				continue
			var od: Vector2 = usta + Vector2(-9, 6 + 13 * k)
			var g: float = 139 + 51 * cos(4.5 * k + i)
			var c: Vector2 = od + Vector2(39 * strona + 41 * cos(k * 2.74), -g - 41)
			var b: Vector2 = cel + Vector2(61 * strona, -g + 24 * k)
			var q: float = u(at, at + czas)
			var t: float = w(at, at + 5, at + czas - 3, at + czas + 12)
			var p: Vector2 = od.bezier_interpolate(c, b, cel, q)
			var szczyt: float = puls(at + czas + 1, 5)
			if not przod:
				_opar(p, 127 + 21 * k, 0.53 * strona * (2 * q - 1), 0.62 * t, "63803a", "deeb93", i * 7 + k)
				continue
			blask(p, 84, 79, ton("d6e987", 0.52 * t))
			blask(cel, 91, 56, ton("e9ed92", 0.68 * szczyt))
			for j in range(22):
				var z: int = 1873 + 211 * i + 37 * k + j
				var rozrzut: float = r(z)
				var lot: float = u(at + 6 * rozrzut, at + czas - 2 + 9 * r(z + 9))
				var po: float = u(at + czas + 7, at + czas + 24)
				if lot <= 0 or po >= 1:
					continue
				var kat: float = j * 2.78 + lot * 5.49
				var skos: Vector2 = Vector2(41 * cos(kat), 82 * (0.33 - rozrzut) + 32 * sin(kat))
				var przen: Vector2 = od.bezier_interpolate(c + skos * 1.13, b + skos, cel, lot)
				przen += Vector2((r(z + 1) - 0.5) * 51, 8 + 39 * rozrzut) * lot
				przen += Vector2(67 * strona * rozrzut, 139 * po - 52) * po
				var al: float = smoothstep(0, 0.19, lot) * (1 - smoothstep(0, 1, po))
				if j % 9 == 2:
					olej(6, przen, Vector2(12 + 11 * rozrzut, 21 + 10 * cos(kat)), kat, 0.79 * al, Vector2(0.52, 0.49), ton("b5db82"))
				else:
					_ziarno(przen, 2.3 + 5.9 * rozrzut, kat + 2.3 * po, al, "789b38", "e5f1a1")
		if przod and zamilk > 0.005 and wariant.get("cisza", true):
			var roz: float = e(h3 + 15, h3 + 38)
			var kon: Vector2 = cien + Vector2(67 * strona, 69 + 11 * sin(0.17 * f + i))
			var ped: PackedVector2Array = _luk(cien, cien + Vector2(5, 59), kon + Vector2(-49 * strona, 33), kon, roz)
			_blaszka(1, ped, -strona * 86 * roz, 0.83 * zamilk, roz, ton("94c565"), 1.51 * roz - 0.27)
			plama(cel + Vector2(3, 5), 18, 8, ton("37391e", 0.61 * zamilk), 0.11)
			_ziarno(cel + Vector2(1, 1), 9, 0.26, 0.92 * zamilk, "81ac4b", "e1f285")


# Po zaśnięciu głównego celu maki po bokach wschodzą falą. Wnętrze
# kielicha długo jest w cieniu i odsłania się dopiero po odwinięciu płatka.
func _kielich_maku(sr: Vector2, wys: float, kat: float, roz: float, al: float, idx: int) -> void:
	if wys < 2 or al < 0.01:
		return
	var atlas: Texture2D = _paleta[1]
	var prost: Rect2 = _wycinki[13]
	var wym: Vector2 = atlas.get_size()
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var kol := PackedColorArray()
	var n: int = 12
	var bok: float = -1.0 if idx % 3 == 0 else 1.0
	for j in range(n + 1):
		for i in range(n + 1):
			var s: Vector2 = Vector2(i, j) / n
			var x: float = s.x - 0.5
			var y: float = 1 - s.y
			var odchylenie: float = sin(f * 0.127 + 5.7 * x + 3.8 * y + 1.77 * idx)
			var plat: float = smoothstep(0.08, 0.87, roz + x * 0.25 + 0.07 * odchylenie)
			var rzesy: float = exp(-pow((y - 0.58) * 6.7, 2) - pow(5 * x, 2))
			var sz: float = 0.18 + 0.86 * plat - 0.15 * y * (1 - plat)
			var p: Vector2 = s - Vector2(0.181, 0.943)
			p.x = bok * (p.x * sz + 0.068 * odchylenie * y)
			p.y += y * (0.34 * (1 - plat) + 0.031 * odchylenie + 0.24 * x * x)
			xy.append(sr + (p * wys).rotated(kat))
			uv.append((prost.position + s * prost.size) / wym)
			var tint: Color = Color(1.28, 0.72, 0.76).lerp(Color(1.31, 1.01, 0.96), plat * (0.53 + 0.39 * y))
			tint *= 0.76 + 0.26 * plat + 0.12 * odchylenie * y + 0.28 * rzesy * roz
			kol.append(Color(tint, al))
	_trasa(xy, uv, kol, n + 1, n + 1, atlas)


func _makowe_pole() -> void:
	if f <= h3:
		return
	var inni: PackedVector2Array = sasiedzi(false)
	for i in range(inni.size()):
		var grunt: Vector2 = inni[i]
		var strona: float = signf(grunt.x - T.x)
		var skron: Vector2 = grunt + Vector2(-13, -312)
		var pora: float = h3 + i * 1.43
		var sen: float = w(pora + 14, pora + 33, 261, 286)
		var pole: float = w(pora, pora + 12, 258, 286)
		var pocz: Vector2 = T + Vector2(36 * strona, -37)
		var deszcz: Vector2 = pocz.lerp(grunt - Vector2(0, 46), e(pora, pora + 18))
		if not przod:
			blask(grunt + Vector2(0, -89), 171, 152, ton("b6312a", 0.67 * pole))
			blask(skron, 129, 111, ton("994a63", 0.41 * sen))
			_opar(deszcz, 257, -0.07 * strona, 0.71 * pole, "902437", "f9a266", 41 + i)
		for j in range(6):
			if przod != (j in [0, 2, 5]):
				continue
			var k: int = 1106 + j * 13 + 154 * i
			var los: float = r(k)
			var at: float = pora + j * 1.35 + 5.4 * los
			var wz: float = e(at, at + 14 + 5 * los)
			if wz <= 0.007:
				continue
			var roz: float = e(at + 9, at + 19 + 4 * los)
			var upad: float = e(257 + j * 1.5, 286)
			var bok: float = strona * (-1 if j < 3 else 1)
			var wah: float = sin(f * 0.11 + 0.77 * j + i)
			var szarp: float = puls(at + 16, 5) - 0.48 * puls(at + 23, 6)
			var pod: Vector2 = grunt + Vector2(strona * (36 * (j - 2.4) + 21 * (los - 0.5)), (14 if przod else -17) + 8 * r(k + 4))
			var wys: float = 73 + 74 * r(k + 1) + (0 if przod else 89)
			var skos: float = bok * (26 + 23 * szarp + 34 * upad) + 9 * wah
			var gora: Vector2 = pod + Vector2(skos, -wys + 28 * upad - 12 * szarp)
			var lodyga: PackedVector2Array = _luk(pod, pod + Vector2(-skos * 0.39, -wys * 0.37), gora - Vector2(31 * wah, -45), gora, wz)
			_ped(lodyga, 7.3 * wz, pole, k, true)
			_lisc(lodyga[6], (37 + 31 * los) * wz, bok * 1.17 + wah * 0.42, pole, k, 0.42, ton("c6ac8b"))
			var kat: float = -0.48 * (-1 if k % 3 == 0 else 1) + bok * (0.44 * szarp + 0.49 * upad) + 0.24 * wah
			var kiel: Vector2 = lodyga[-1]
			var wym: float = (51 + 46 * r(k + 2)) * wz
			blask(kiel - Vector2(0, wym * 0.36), 78, 64, ton("d63a26", 0.56 * pole * roz))
			_kielich_maku(kiel, wym, kat, roz, pole, k)
		if not przod:
			continue
		var od: Vector2 = grunt + Vector2(-48 * strona, -128)
		var ros: float = e(pora + 12, pora + 34)
		_opar(od.lerp(skron, ros), 106, 0.18, 0.46 * sen, "aa4650", "ffd6a8", 43 + i)
		for j in range(34):
			var k: int = 731 + i * 57 + j
			var z: float = r(k)
			var q: float = u(pora + 9 + z * 14, 255 + 23 * r(k + 114))
			if q <= 0 or q >= 1:
				continue
			var v: Vector2 = od + Vector2(z * 154 * strona, 31 * sin(j * 3.2))
			var drganie: float = sin(6.7 * q + j * 1.32)
			var cel: Vector2 = skron + Vector2(-63 + 126 * r(k + 3), 34 * drganie - 17)
			var py: Vector2 = v.bezier_interpolate(v + Vector2(-31 * strona, -147), cel + Vector2(81 * strona, 56), cel, q)
			py.x += 31 * drganie * sin(PI * q)
			var a: float = sin(PI * q)
			if j % 13 == 0:
				olej(3, py, Vector2(11 + 15 * z, 16), 9 * q + j * 2.4, a * 0.79, Vector2(0.5, 0.5), ton("e76652"))
			else:
				_ziarno(py, 2.4 + z * 3.7, j * 2.94 + 8.67 * q, a, "b64731", "fcd293")
		blask(skron + Vector2(-6, 8), 72, 43, ton("d78979", sen * 0.44))


# Drugi szew wychodzi z naczynia oryginalnego liścia. Kiedy matczyna
# żyłka wróci pod dłoń, rozwidlenie schodzi z niej pod żebra sąsiada.
func _szew_dla_sasiada() -> void:
	if f <= h2 - 7:
		return
	var inni: PackedVector2Array = sasiedzi(true)
	var bok: Vector2 = A("brzuch") + Vector2(32, 7)
	var nasada: Vector2 = A("dlon").lerp(bok, e(h1 + 1, h2 + 5))
	var punkt: Vector2 = B("dlon").lerp(B("piers"), 0.49) + Vector2(-9, 15)
	var napor: float = w(wyrzut + 7, h1, h2 + 1, h3 + 6)
	var wez: Vector2 = _naczynie(1 - u(h1 + 4, h3 + 1), nasada, punkt, napor)
	for i in range(inni.size()):
		var pod: Vector2 = inni[i]
		var strona: float = 1 if pod.x < S.x else -1
		var sr: Vector2 = pod + Vector2(29 * strona, -179)
		var at: float = h2 - 7 + 4.1 * i
		var nitka: float = w(at, at + 7, at + 26, at + 49)
		var zszycie: float = w(at + 17, at + 28, 253, 283)
		var q: float = e(at, at + 23)
		var ruch: float = 25 * sin(0.113 * f + i) + 71 * puls(at + 11, 6)
		var c: Vector2 = wez + Vector2(-114 * strona, 168 + ruch - 121 * i)
		var b: Vector2 = sr + Vector2(strona * 73, 99 - ruch * 0.54)
		var szczyt: Vector2 = wez.bezier_interpolate(c, b, sr, q)
		if not przod:
			blask(szczyt, 91, 73, ton("428733", 0.33 * nitka))
			blask(sr, 99, 104, ton("589441", 0.34 * zszycie))
			blask(pod, 147, 56, ton("90a458", 0.53 * zszycie))
			continue
		if nitka > 0.009 and q > 0.005:
			var zbierz: float = e(at + 24, at + 45)
			var lin := PackedVector2Array()
			for j in range(24):
				var t: float = lerpf(zbierz, q, j / 23.0)
				var p: Vector2 = wez.bezier_interpolate(c, b, sr, t)
				p.y += 12 * sin(t * 11.32 - 0.111 * f) * sin(PI * t)
				lin.append(p)
			var szer: float = (8 + 5.3 * puls(at + 13, 6)) * (1 - 0.81 * zbierz)
			impasto(lin, szer, ton("0e3119", nitka), ton("24842b", nitka), ton("4fd453", nitka), 482 + i, 2.67)
			blask(szczyt, 53, 47, ton("60dc55", 0.38 * nitka))
			for j in range(6):
				var lot: float = u(at + j * 2.73, at + 22 + j * 2.31)
				var t: float = clampf(lot, zbierz, q)
				var p: Vector2 = wez.bezier_interpolate(c, b, sr, t)
				p.y += 12 * sin(t * 11.32 - 0.111 * f) * sin(PI * t)
				var kier: Vector2 = c.lerp(b, t).lerp(b.lerp(sr, t), t) - wez.lerp(c, t).lerp(c.lerp(b, t), t)
				var dl: float = 9 + 12 * r(179 + i * 19 + j)
				var kat: float = kier.angle()
				olej(8, p, Vector2(dl * 0.86, dl * 1.64), kat - 1.57, nitka * sin(PI * lot), Vector2(0.5, 0.59), ton("4bef55"))
				_ziarno(p, dl * 0.45, kat, nitka * sin(PI * lot), "339431", "6ce356")
		var laczenie: float = e(at + 22, at + 48)
		var szczelina: PackedVector2Array = _luk(sr + Vector2(-17 * strona, 44), sr + Vector2(9 * strona, 14), sr - Vector2(6 * strona, 22), sr + Vector2(19 * strona, -46))
		impasto(szczelina, 12 - 9 * laczenie, ton("30161c", zszycie), ton("732326", zszycie), ton("d99551", 0.76 * zszycie), 526 + i, 1.21)
		for j in range(5):
			var czas: float = at + 18 + j * 4.02
			var przelot: float = e(czas, czas + 6)
			var supel: float = e(czas + 3, czas + 11)
			var a: float = w(czas, czas + 5, 254 + j, 281 + j)
			if a < 0.01:
				continue
			var z: Vector2 = szczelina[2 + j * 3]
			var k: float = 1 if j % 2 == 0 else -1
			var czubek: Vector2 = Vector2(23 - 15 * supel, 6 * strona + 3 * sin(j)) * k
			var luz: Vector2 = Vector2(9 * k, -31 + 27 * supel)
			var splot: PackedVector2Array = _luk(z + czubek, z + czubek + luz, z - czubek + luz, z - czubek, przelot)
			impasto(splot, 7.1 - supel * 2.5, ton("122d18", a), ton("308c29", a), ton("6ada51", a), 185 + j, 2.16)
			_ziarno(splot[-1], 6 - 2 * supel, 1.16 * k, a, "2ca048", "d5f687")
			_lisc(z, (16 + 17 * r(75 + j)) * supel, k * (0.73 + 0.32 * sin(f * 0.09 + i)), a, 81 + j, 0.61, ton("bdde7e"))
			blask(z, 38, 29, ton("a9ee68", 0.47 * puls(czas + 7, 4)))
		blask(sr, 61, 63, ton("7bc856", zszycie * (0.13 + 0.28 * puls(at + 40, 9))))


# Białe włoski leżą płasko na pędzie, prostują się przy skurczu
# i odłamują przy skórze. Po poluzowaniu więzów zostaje pokrzywka.
func _parzaca_pokrzywa() -> void:
	if f <= h1 - 7:
		return
	var lewa: Vector2 = B("stopa") + Vector2(10, -63)
	var prawa: Vector2 = B("tyl") + Vector2(5, -81)
	var reka: Vector2 = B("dlon").lerp(B("piers"), 0.084)
	var impuls: float = puls(h1, 5) + 0.74 * puls(h2, 6) + puls(h3, 6)
	var luz: float = 1 - 0.76 * e(h1, h2 + 3) + 0.13 * sin(f * 0.14) - 0.23 * impuls
	var uchwyt: float = w(h2 - 6, h3 + 1, 251, 275)
	var palenie: float = w(h3 + 2, h3 + 24, 275, 287)
	if not przod:
		_runo(T.x, 244, "426224", "ace969", palenie * 0.96 + impuls * 0.41)
		blask(lewa, 121, 106, ton("ec7334", 0.58 * puls(h1 + 4, 9)))
		blask(prawa, 129, 112, ton("e95a2e", 0.57 * puls(h2 + 4, 9)))
		blask(reka, 148, 129, ton("d34029", 0.66 * puls(h3 + 4, 9)))
		return
	var l: Vector2 = lewa - Vector2(49 + 66 * luz, 5)
	var pr: Vector2 = lewa + Vector2(49 + 52 * luz, -18)
	var l2: Vector2 = prawa - Vector2(58 + 42 * luz, -7)
	var pr2: Vector2 = prawa + Vector2(55 + 54 * luz, -38)
	var k: Vector2 = reka + Vector2(-73 + 48 * uchwyt, 8)
	var sznur: PackedVector2Array = _luk(l, l + Vector2(-5, 67 + 13 * luz), pr + Vector2(19, 36 + 45 * luz), pr, e(h1 - 5, h1 + 6), 24)
	var lancuch: PackedVector2Array = _luk(pr2, pr2 + Vector2(42, 123), l2 + Vector2(-8, 32), l2, e(h1 + 6, h1 + 18), 24)
	var sznur_reki: PackedVector2Array = _luk(k, k - Vector2(57 * (1 - uchwyt), 181 - 89 * uchwyt), reka + Vector2(107, 11), reka + Vector2(26, 9), e(h2 - 6, h2 + 6), 24)
	_wloski(sznur, lewa, h1, 0)
	_wloski(lancuch, prawa, h2, 1)
	_wloski(sznur_reki, reka, h3, 2)
	if palenie < 0.006:
		return
	for i in range(2):
		var stopa: Vector2 = B("stopa") if i == 0 else B("tyl")
		var znak: float = -1 if i == 0 else 1
		var sr: Vector2 = stopa + Vector2(7, -13)
		var ruch: float = 0.49 + 0.43 * sin(0.13 * f + i * 2.86)
		var zielen: float = palenie * (0.63 + 0.37 * ruch)
		blask(sr, 118, 63, ton("8ac037", 0.77 * zielen))
		var poszycie: PackedVector2Array = _luk(sr - Vector2(86, 21), sr + Vector2(-43, 26), sr + Vector2(49, 18), sr + Vector2(78, -32), 1, 23)
		impasto(poszycie, 18 + 5.3 * ruch, ton("1e2111", palenie), ton("547621", zielen), ton("b5db4c", zielen), 471 + i, 1.71)
		for j in range(7):
			var t: float = r(j * 3 + i * 131)
			var p: Vector2 = poszycie[j * 3 + 2]
			var wiel: float = 22 + 39 * t
			var kat: float = 1.51 * znak * cos(2.74 * j) + 0.27 * sin(j + f * 0.14)
			_lisc(p, wiel, kat, palenie, i * 17 + j, 0.45 - 0.19 * ruch, ton("a7db54"))
			var q: float = u(h3 + 4 + 19 * t, 253 + j * 5)
			var podmuch: Vector2 = p + Vector2(14 * sin(j * 2.92 + 6.3 * q), -q * (51 + 46 * t))
			_ziarno(podmuch, 3.1 + 4.7 * t, kat + 2.34 * q, palenie * sin(PI * q), "7d9d22", "fcf299")


func _wloski(ped: PackedVector2Array, cel: Vector2, at: float, idx: int) -> void:
	var wz: float = w(at - 5, at + 3, at + 14, at + 39)
	if wz < 0.005 and f < at:
		return
	var rumien: float = w(at - 2, at + 7, 246 + 6 * idx, 284)
	var ukucie: float = puls(at + 3, 5.4)
	var roz: float = e(at + 2, at + 19)
	var zacisk: Vector2 = cel + Vector2(0, -2 if idx == 2 else 9)
	blask(zacisk, 71, 54, ton("be311b", 0.59 * rumien + 0.26 * ukucie))
	for j in range(11):
		var k: int = 2837 + j * 7 + idx * 109
		var z: float = r(k)
		var p: Vector2 = zacisk + Vector2((z - 0.57) * 84, (r(k + 3) - 0.51) * 46) * (0.53 + 0.51 * roz)
		var dyn: float = rumien * smoothstep(0, 0.6, roz - z * 0.36)
		var kat: float = 0.61 * sin(4.27 * j + idx)
		plama(p, 8 + 14 * z, 4 + 6 * r(k + 4), ton("a1281b", 0.71 * dyn), kat)
		plama(p - Vector2(3, 1), 4.2 + 6.3 * z, 2.4, ton("e15330", 0.61 * dyn), kat - 0.12)
	if wz < 0.007:
		return
	for j in range(21):
		var k: int = 2413 + idx * 173 + j * 9
		var g: float = r(k)
		var kat: float = -0.51 + 1.4 * r(k + 1)
		var p: Vector2 = ped[1 + j]
		var styczna: Vector2 = (ped[2 + j] - ped[j]).normalized()
		var os: Vector2 = (cel - p).normalized().rotated(kat)
		if j % 4 == 2:
			os *= -1
		var kol: float = puls(at + 2 + 6 * g, 4.3)
		var dir: Vector2 = styczna.lerp(os, 0.43 + 0.57 * kol).normalized()
		var szer: float = 3.4 + 3.1 * g
		var od: Vector2 = p + os * szer
		var kon: Vector2 = od + dir * (9 + 16 * g + 9 * kol)
		var pol: Vector2 = od.lerp(kon, 0.43) + styczna * (4 - 3 * kol)
		var strzala: PackedVector2Array = _luk(od, pol, pol + dir * 4, kon, 1, 6)
		impasto(strzala, 2.8 + 1.7 * g, ton("607346", wz), ton("e9edd4", wz), ton("fffffe", wz), k, 0.93)
		plama(kon, 3.3, 1.43, ton("fffff9", wz * (0.64 + 0.36 * kol)), dir.angle())
		if j % 3 == 2:
			var q: float = u(at + g * 5, at + 14 + 9 * g)
			var czubek: Vector2 = kon + os * (42 + 62 * g) * q + Vector2(0, 81 * q * q)
			_ziarno(czubek, 5.1 + g * 3.9, dir.angle() + 2.97 * q, wz * sin(PI * q), "9fa67f", "fffcd5")


# Krople na skrajach szyku mają wspólne źródło ze środkową zasłoną.
# Zebrana na źdźble rosa staje nad barkami, ugina się i po puszczeniu
# ciśnienia oddaje drobiny w kierunku, z którego nadchodzi kolejny cios.
func _rosa_dla_wszystkich() -> void:
	if f <= g2 - 13:
		return
	var inni: PackedVector2Array = sasiedzi(true)
	var zrodlo: Vector2 = S + Vector2(193, -37)
	for i in range(inni.size()):
		var pod: Vector2 = inni[i]
		var strona: float = -1 if pod.x < S.x else 1
		var schron: Vector2 = pod + Vector2(12, -381)
		var fala: float = w(g2 - 12, chwyt + 19, h3 + 14, 277)
		var impuls: float = puls(h1 + 2, 5) + 0.83 * puls(h2 + 3, 5) + 1.16 * puls(h3 + 1, 5)
		if not przod:
			blask(schron, 139, 102, ton("4d9cc0", fala * 0.28 + 0.18 * impuls))
			blask(pod, 158, 53, ton("427b83", fala * 0.57))
			olej(2, pod, Vector2(231, 59), -0.07, 0.64 * fala, Vector2(0.52, 0.55), ton("79adc7"), 6)
			for j in range(12):
				var z: float = r(j * 7 + 177 * i)
				var q: float = u(g2 - 11 + z * 13, chwyt + 14 + 14 * z)
				if q <= 0 or q >= 1:
					continue
				var od: Vector2 = zrodlo + Vector2(32 * sin(j * 7.31), -31 * z)
				var kon: Vector2 = pod + Vector2(157 * (z - 0.47), -26)
				var p: Vector2 = od.bezier_interpolate(od + Vector2(89 * strona, -129 * z), kon + Vector2(-72 * strona, -101), kon, q)
				var dl: float = 13 + 19 * z
				olej(8, p, Vector2(dl * 0.61, dl), strona * (0.32 - 3.17 * q), sin(q * PI), Vector2(0.5, 0.5), ton("8ac4fa"))
		for j in range(3):
			var k: int = 616 + 117 * i + j * 7
			var z: float = r(k)
			var at: float = [h1, h2, h3][j]
			var start: float = g2 + 5 + 13.41 * j + 4 * z
			var podnies: float = e(start + 14, at - 9)
			var wz: float = e(start - 4, start + 24)
			var scisk: float = puls(at + 2, 5.3)
			var os: float = 0.16 * sin(0.102 * f + i + j * 1.9) - 0.23 * scisk
			var bok: float = [-1.0, 1.0, -0.42][j]
			var trawa: Vector2 = pod + Vector2(-68 * bok, -4 + 11 * j)
			var wys: float = 117 + 31 * z
			var kropelka: Vector2 = trawa + Vector2(0.59 * bok, -0.78).rotated(os) * wys * wz
			var brzeg: Vector2 = schron + Vector2([101, -73, 7][j], [-8, -39, -91][j])
			if strona > 0:
				brzeg += Vector2([31, -15, 23][j], [3, -18, 8][j])
			brzeg += Vector2(11 * sin(0.097 * f + j), 9 * cos(0.12 * f + j) + 19 * scisk)
			var sr: Vector2 = kropelka.bezier_interpolate(kropelka + Vector2(96 * bok, -64), brzeg + Vector2(94 * bok, 119), brzeg, podnies)
			var ciezar: float = 1 - e(at + 6, at + 32)
			var zanik: float = w(start + 4, start + 24, at + 14, at + 38)
			if not przod:
				olej(7, trawa, Vector2(bok, 1) * wys * wz, os, fala, Vector2(0.078, 0.96), ton("80a9ac"))
				blask(sr, 69, 61, ton("6fbddc", zanik * 0.29 + 0.21 * scisk))
				continue
			if zanik < 0.008:
				continue
			var wiel: float = (63 + 24 * z) * wz * (0.39 + 0.61 * podnies) * (0.39 + 0.61 * ciezar)
			var po: float = e(at + 8, at + 29)
			sr += Vector2(22 * bok, 71 * po) * po
			_kropla_szyku(sr, wiel, os, zanik, scisk, k)
			if j == 2:
				blask(schron - Vector2(16, 0), 54, 38, ton("b8e3f9", zanik * 0.19))
			for n in range(10):
				var g: float = r(k * 13 + n)
				var q: float = u(at + g * 5, at + 13 + g * 17)
				if q <= 0 or q >= 1:
					continue
				var wiatr: Vector2 = Vector2((66 + 139 * g) * d, 171 * q - (77 + 147 * r(n + 51 + i)))
				var p: Vector2 = sr + wiatr * q
				var dl: float = (8 + 14 * r(183 + 7 * n)) * sin(PI * pow(q, 0.71))
				olej(8, p, Vector2(dl * 0.74, dl), wiatr.angle() - 1.57, zanik, Vector2(0.5, 0.5), ton("90cdf7"))


func _kropla_szyku(p: Vector2, wys: float, kat: float, al: float, skurcz: float, idx: int) -> void:
	if wys < 2:
		return
	var atlas: Texture2D = _paleta[1]
	var prost: Rect2 = _wycinki[18]
	var roz: Vector2 = atlas.get_size()
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var kol := PackedColorArray()
	var n: int = 12
	var falowanie: float = sin(f * 0.12 + idx)
	var zimna: Color = Color(0.43, 0.74, 1.34)
	var jasna: Color = Color(0.93, 1.21, 1.39)
	var wym: Vector2 = Vector2(1 + 0.39 * skurcz, 1 - 0.35 * skurcz) * wys
	for j in range(n + 1):
		for i in range(n + 1):
			var s: Vector2 = Vector2(i, j) / n
			var dt: Vector2 = s - Vector2(0.5, 0.61)
			var drganie: float = sin(6.14 * s.y + 0.17 * f + idx + s.x)
			var odbicie: float = exp(-pow((dt.y + 0.087 * drganie - 0.13) * 9.11, 2))
			var refleks: float = exp(-pow((dt.x + 0.16 - 0.097 * falowanie) * 9.14, 2) - pow((dt.y + 0.09) * 5.36, 2))
			dt.x += (1 - s.y) * (0.1 * drganie + 0.19 * skurcz)
			dt.y += 0.043 * drganie - 0.12 * skurcz * dt.x
			xy.append(p + (dt * wym).rotated(kat))
			uv.append((prost.position + s * prost.size) / roz)
			var barwa: Color = zimna.lerp(jasna, clampf(0.11 + 0.79 * odbicie + 0.54 * refleks, 0, 1))
			barwa *= 0.88 + 0.29 * skurcz + 0.31 * refleks
			kol.append(Color(barwa, al * (0.87 + 0.12 * odbicie)))
	_trasa(xy, uv, kol, n + 1, n + 1, atlas)
	var blik: Vector2 = p + (Vector2(-0.15 + 0.04 * falowanie, -0.11) * wym).rotated(kat)
	plama(blik, 0.091 * wys, 0.039 * wys, ton("e9ffff", al * 0.91), kat - 0.77)
	blask(blik, 0.33 * wys, 0.41 * wys, ton("bcefff", al * (0.31 + 0.29 * skurcz)))
