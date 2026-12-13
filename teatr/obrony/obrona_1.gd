extends "res://teatr/efekty/pedzel.gd"
## Liść babki • pojedyncza blaszka otwiera się w dłoni. Rysa, kropla
## i nerw liścia korzystają z tych samych współrzędnych na jego powierzchni.

var _srodek: Vector2
var _przeswit: float
var _dlugosc: float
var _otwarcie: float
var _sklon: float
var _uderzenie: float
var _powrot: float
var _slabosc: float
var _sok: float


func _punkt(q: float, b: float) -> Vector2:
	# Szczyt rozwija się później od ogonka. Pod naciskiem środek się
	# zapada, oba brzegi zachodzą do przodu, a koniec sprężynuje.
	var narastanie: float = smoothstep(0, 0.81, _otwarcie * 1.09 - 0.25 * q - 0.11 * b)
	var fala: float = sin(q * 7.61 - f * 0.114 + 2.83 * b)
	var bok: float = b * (0.17 + 0.83 * narastanie)
	var odleglosc: float = q - 0.534
	var miska: float = exp(-24 * odleglosc * odleglosc - 18 * b * b)
	var opor: float = 0.69 - 0.081 * _uderzenie + 0.05 * fala + 0.07 * _powrot
	var x: float = bok * opor + 0.13 * odleglosc + 0.045 * sin(q * 6.32 - 0.46)
	x += _uderzenie * (0.13 * absf(b) - 0.067 * miska) + 0.031 * _powrot * miska
	x += (0.038 * fala + 0.077 * _powrot - 0.16 * _slabosc) * q * q
	var y: float = -odleglosc + 0.105 * bok * fala + 0.053 * _uderzenie * miska
	y += (1 - narastanie) * (0.26 * q * q + 0.16 * absf(b))
	var p: Vector2 = Vector2(x, y).rotated(_sklon) * _dlugosc
	# Kiedy dłoń zbliża się do twarzy, wewnętrzny brzeg liścia
	# odgina się ku ramieniu. Czubek nie zasłania spojrzenia.
	if p.x < 0:
		p.x = lerpf(p.x, _przeswit * tanh(p.x / _przeswit), smoothstep(0.13, 0.48, q))
	p.x *= d
	return _srodek + p


func _powierzchnia(al: float) -> void:
	var obraz: Texture2D = _paleta[1]
	var wycinek: Rect2 = _wycinki[16]
	var roz: Vector2 = obraz.get_size()
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var kol := PackedColorArray()
	var n: int = 31
	var sok: Color = Color(0.52, 0.74, 0.19)
	var zlam: Color = Color(0.42, 0.14, 0.09)
	var zimno: Color = Color(0.61, 0.82, 0.83)
	for j in range(n + 1):
		for i in range(n + 1):
			var s: Vector2 = Vector2(i, j) / n
			var od: Vector2 = s - Vector2(0.049, 0.95)
			var q: float = od.dot(Vector2(1.032, -0.267))
			var b: float = od.dot(Vector2(0.252, 0.968)) + 0.361 * sin(PI * q)
			var grzbiet: float = exp(-pow((b + 0.02 * sin(5.1 * q)) * 11.6, 2))
			var brzeg: float = smoothstep(0.04, 0.37, absf(b))
			var styk: float = exp(-pow((q - 0.53) * 5, 2) - pow(b * 4.55, 2))
			var odbicie: float = exp(-pow((b - 0.19 * sin(7 * q + f * 0.102)) * 8.9, 2))
			var powodz: float = exp(-pow((q - 0.04 - 0.92 * _otwarcie) * 5.7, 2))
			var barwa: Color = zimno.lerp(Color(1.15, 1.06, 0.79), clampf(0.53 + 1.08 * b + 0.39 * grzbiet, 0, 1))
			barwa *= 0.75 + 0.21 * _otwarcie + 0.27 * odbicie - 0.23 * brzeg
			barwa = barwa.lerp(zlam, _slabosc * (0.35 + 0.67 * styk))
			barwa += Color(0.7, 0.44, 0.21) * (0.64 * powodz + _uderzenie * (0.22 * brzeg + 0.94 * styk))
			barwa += sok * _sok * (0.45 * odbicie + 0.31 * powodz + 0.82 * grzbiet)
			xy.append(_punkt(q, b))
			uv.append((wycinek.position + s * wycinek.size) / roz)
			kol.append(Color(barwa, al * (1 - 0.21 * _slabosc * styk)))
	_trasa(xy, uv, kol, n + 1, n + 1, obraz)


func _unerwienie(al: float) -> void:
	# Jasna strona włókna łamie się na fałdzie, znika pod kolejnym
	# płatem i rozgrzewa się, kiedy sok odpływa w stronę palców.
	# Punkty wybrane w farbie na oryginalnym liściu, w przestrzeni UV.
	var naczynia: Array = [
		[Vector2(0.244, 0.545), Vector2(0.361, 0.417), Vector2(0.22, 0.279), Vector2(0.391, 0.138)],
		[Vector2(0.317, 0.481), Vector2(0.393, 0.318), Vector2(0.54, 0.273), Vector2(0.687, 0.167)],
		[Vector2(0.062, 0.814), Vector2(0.147, 0.589), Vector2(0.337, 0.393), Vector2(0.711, 0.389)],
		[Vector2(0.321, 0.484), Vector2(0.49, 0.441), Vector2(0.599, 0.552), Vector2(0.738, 0.602)],
		[Vector2(0.155, 0.633), Vector2(0.264, 0.542), Vector2(0.381, 0.557), Vector2(0.428, 0.589)]
	]
	for j in range(5):
		var punkty: Array = naczynia[j]
		var start: Vector2 = punkty[0]
		var waga: float = al * (0.59 if j == 2 else 0.37) * _otwarcie
		var wezbrane: float = _sok + 0.44 * _uderzenie
		var nerw := PackedVector2Array()
		for i in range(15):
			var t: float = i / 14.0
			var od: Vector2 = start.bezier_interpolate(punkty[1], punkty[2], punkty[3], t) - Vector2(0.049, 0.95)
			var q: float = od.dot(Vector2(1.032, -0.267))
			var brzeg: float = od.dot(Vector2(0.252, 0.968)) + 0.361 * sin(PI * q)
			nerw.append(_punkt(q, brzeg))
		var szer: float = 4.3 + 2.1 * r(682 + j) + 2.3 * wezbrane
		impasto(nerw, szer, ton("30291c", waga), ton("a49642", waga), ton("ffdf80", waga + 0.29 * wezbrane * al), j + 492, 1.63)
		if wezbrane > 0.1:
			var p: Vector2 = nerw[6 + j]
			plama(p, 8 + 6 * r(j + 22), 2.1, ton("edf19d", 0.64 * wezbrane * al), (nerw[7 + j] - p).angle())


func _lek(at: float, idx: int) -> void:
	var t: float = u(at + 1, at + 17)
	var cisnienie: float = sin(PI * t)
	var przyjecie: float = w(at + 10, at + 17, at + 22, at + 36)
	var opuszki: Vector2 = A("dlon")
	var serce: Vector2 = A("piers") + Vector2(19 * d, 21 - 13 * idx)
	if not przod:
		blask(serce, 218, 198, ton("a5c961", 0.73 * przyjecie))
		blask(S + Vector2(13, -2), 232, 46, ton("89a34c", 0.54 * przyjecie))
		return
	if cisnienie > 0.005:
		var pocz: Vector2 = _punkt(0.54, 0.03)
		var staw: Vector2 = opuszki + Vector2(-36 * d, 55 + 21 * sin(idx + 2.1))
		var pierz: Vector2 = serce + Vector2(54 * d, 49 - 37 * idx)
		var potok := PackedVector2Array()
		var os: float = t * t * (3 - 2 * t)
		for j in range(14):
			var q: float = lerpf(maxf(0, os - 0.57), os, j / 13.0)
			potok.append(pocz.bezier_interpolate(staw, pierz, serce, q))
		impasto(potok, 17.2 * cisnienie, ton("1e382b", cisnienie), ton("91ac44", cisnienie), ton("ffef92", cisnienie), 10 + idx, 2.6)
		var p: Vector2 = potok[-1]
		var kat: float = (p - potok[9]).angle()
		blask(p, 83, 54, ton("b5db67", 0.82 * cisnienie), kat)
		olej(8, p, Vector2(26, 38) * cisnienie, kat - 1.57, cisnienie, Vector2(0.49, 0.63), ton("b5e177"), 1)
	if przyjecie > 0.006:
		var wdech: float = e(at + 11, at + 24)
		blask(serce, 87, 94, ton("b9df72", 0.59 * przyjecie))
		blask(A("oko") + Vector2(0, 16), 91, 61, ton("efc675", 0.43 * przyjecie))
		for j in range(3):
			var roz: float = (29 + 24 * r(450 + 3 * idx + j)) * wdech
			var strona: float = -1 if j == 0 else 1
			var kat: float = -0.23 + j * 0.61 + 0.25 * idx - wdech * 0.49
			var sr: Vector2 = serce + Vector2(j * 7 - 11, 12 - j * 11)
			olej(6, sr, Vector2(roz * strona, roz), kat, przyjecie * 0.86, Vector2(0.04, 0.94), ton("ceee99"), 1)
		for j in range(11):
			var z: float = r(j + 57 * idx)
			var q: float = u(at + 10 + z * 9, at + 24 + 14 * z)
			var sr: Vector2 = serce + Vector2((z - 0.51) * 137 + 14 * sin(j + q * 5.2), -91 * q + 17 * sin(j)) * q
			plama(sr, 2 + z * 4, 1.93, ton("f7df76", sin(q * PI)), -0.49 + j * 2.18 - q * 2.79)


func _slad_ciosu(at: float, idx: int, al: float) -> void:
	var ocena: String = wynik(idx)
	if f < at or ocena.is_empty():
		return
	if ocena == "perfect":
		_lek(at, idx)
	var stracone: float = 0.0
	match ocena:
		"good": stracone = 0.32
		"bad": stracone = 0.6
		"miss": stracone = 0.91
	var nacisk: float = puls(at + 2, 4)
	var rozprysk: float = e(at, at + 5)
	var styk: Vector2 = _punkt(0.53 + 0.023 * (idx - 1), 0.042)
	if not przod:
		blask(styk, 211, 199, ton("e4b244", nacisk * (0.87 - 0.61 * stracone)))
		return
	blask(styk, 132, 108, ton("f4d276", nacisk * (0.86 - 0.51 * stracone)))
	if stracone > 0.0:
		# Ślad zostaje w tkance po słabszym chwycie. Szczelina rozchodzi
		# się po włóknach osobno na każdym z trzech kontaktów.
		var rysa := PackedVector2Array()
		var znak: float = 1.0 if idx == 0 else -1.0
		for j in range(13):
			var q: float = rozprysk * j / 12
			var b: float = (0.04 + (0.079 + stracone * 0.18) * q * znak)
			var h: float = 0.51 + (idx - 1.0) * (0.03 + q * 0.22) + 0.067 * sin(q * 2.84 + idx)
			rysa.append(_punkt(h + 0.021 * r(9 * idx + j), b))
		var sz: float = (5 + 13 * stracone) * _otwarcie
		impasto(rysa, sz, ton("281415", al), ton("551b16", al * stracone), ton("de8436", al * 0.84), 71 + idx, 1.51)
		var uraz: float = puls(at + 7, 5) * stracone
		blask(A("piers"), 97, 103, ton("c95833", uraz * 0.67))
	# Sok najpierw osiada na brzegu, potem spada zgodnie z kierunkiem
	# przyłożenia siły. Przy przepuszczeniu ciosu z liścia odpadają strzępy.
	if f > at + 48:
		return
	for j in range(21):
		var k: int = 369 + idx * 67 + j
		var z: float = r(k)
		var q: float = u(at + 4.2 * z, at + 21 + 24 * r(k * 3))
		if q <= 0 or q >= 1:
			continue
		var dy: float = (91 + 208 * z) * q * q - (41 + 172 * r(k * 7)) * q
		var dx: float = d * (88 + 162 * r(k + 154)) * (1.07 - stracone - 0.65 * z) * q
		var pos: Vector2 = styk + Vector2(dx, dy)
		var sila: float = sin(PI * pow(q, 0.73))
		var kat: float = 0.47 * cos(k * 2.7) + q * (2.79 + 4.36 * z)
		var dl: float = (6 + 17 * r(3 + k)) * sila
		if stracone >= 0.6 and j % 3 == 2:
			olej(6, pos, Vector2(dl * 1.56, dl * 1.91), kat, sila, Vector2(0.55, 0.5), ton("ba8454"), 1)
		elif j % 4 == 1:
			olej(8, pos, Vector2(dl * 0.82, dl), kat, sila, Vector2(0.5, 0.58), ton("def18b"), 1)
		else:
			plama(pos, dl * 0.43, dl * 0.18, ton("975725", sila), kat)
			plama(pos - Vector2(1, 1), dl * 0.24, dl * 0.107, ton("fbe186", sila), kat + 0.28)


func maluj() -> void:
	if f <= h1 - 54 or f >= 287:
		return
	var dlon: Vector2 = A("dlon")
	var parada: Vector2 = _a.get("parada", dlon)
	var rozwin: float = e(h1 - 48, h1 - 5)
	var zwin: float = e(h3 + 14, minf(283, h3 + 57))
	var al: float = w(h1 - 54, h1 - 29, h3 + 34, 287)
	_otwarcie = e(h1 - 37, h1 - 3) * (1.0 - 0.91 * zwin)
	_uderzenie = 0.0
	_powrot = 0.0
	_slabosc = 0.0
	_sok = 0.0
	var skret: float = 0.0
	for i in range(3):
		var at: float = [h1, h2, h3][i]
		var rezultat: String = wynik(i)
		var slabo: float = 0.0
		if rezultat == "bad":
			slabo = 0.46
		elif rezultat == "miss":
			slabo = 0.91
		_uderzenie += puls(at + 2, 4.1)
		_powrot += puls(at + 9, 4.6) * (1 - slabo * 0.73)
		_slabosc += slabo * w(at, at + 5, at + 9, at + 18)
		if rezultat == "perfect":
			_sok += w(at, at + 4, at + 8, at + 16)
		skret += (i - 0.77) * puls(at + 5, 6)
	var drzacy: float = sin(f * 0.088)
	var ogonek: float = w(h1 - 17, h1 - 3, h3 + 2, h3 + 15)
	_srodek = dlon.lerp(parada, ogonek) + Vector2(d * (13 - 15 * ogonek + 33 * zwin), 7 + 61 * _slabosc + 59 * zwin)
	_przeswit = maxf(34, d * (_srodek.x - A("oko").x) - 25)
	_sklon = 0.09 * drzacy + 0.09 + 0.38 * (1 - rozwin) - 0.26 * _slabosc + 0.11 * skret - 0.58 * zwin
	_dlugosc = (37 + 314 * rozwin + 17 * _powrot) * (1 - 0.84 * zwin - 0.22 * _slabosc)
	var korzen: Vector2 = _punkt(0.026, 0)
	if not przod:
		var odbicie: Vector2 = Vector2(_srodek.x - d * 21, S.y - 7)
		var cien: float = al * (0.32 + 0.25 * _uderzenie + 0.32 * _sok)
		blask(_srodek, 227, 273, ton("88a147", cien))
		blask(odbicie, 208, 54, ton("889d42", cien))
		olej(6, odbicie, Vector2(189 * d, -46) * rozwin, 0.07, cien * 0.66, Vector2(0.46, 0.5), ton("858953"), 1)
	else:
		blask(dlon, 86, 83, ton("ecc161", al * (0.46 + 0.25 * _uderzenie)))
		var ped := PackedVector2Array()
		for j in range(16):
			var q: float = j / 15.0
			ped.append(dlon.bezier_interpolate(dlon + Vector2(-72 * d, 63) * rozwin, korzen + Vector2(-41 * d, 43) * rozwin, korzen, q))
		impasto(ped, 14 * al, ton("241b1e", al), ton("715e2f", al), ton("e8bd5d", al), 158, 1.32)
		_powierzchnia(al)
		_unerwienie(al)
	for i in range(3):
		_slad_ciosu([h1, h2, h3][i], i, al)
