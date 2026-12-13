extends "res://teatr/efekty/pedzel.gd"
## F01-002 • Guślarz. Światło ze szkła, zimny spód skrzydeł i ciężar tkanin.
## Wszystkie opóźnienia liczone od gestów dłoni i trafień z partytury.


func maluj() -> void:
	if f <= g1 - 20 or f >= 287:
		return
	match nr:
		1: _dzwiek()
		2: _kondukt()
		3: _dziesiecina()
		4: _zastaw()
		5: _gosc()


func _wygiecie(a: Vector2, c: Vector2, b: Vector2, kon: Vector2, q: float = 1.0, n: int = 25) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i in range(n + 1):
		pts.append(a.bezier_interpolate(c, b, kon, q * i / n))
	return pts


func _wilgoc(x: float, szer: float, cien: String, blik: String, al: float) -> void:
	if al < 0.006:
		return
	blask(Vector2(x, S.y - 7), szer * 1.32, 99, ton(cien, 0.79 * al))
	for j in range(52):
		var g: float = r(j * 17 + 921)
		var xx: float = 177 + r(j + 728) * 1234
		var b: float = al * maxf(0, 1 - absf((xx - x) / szer))
		if b < 0.012:
			continue
		var p: Vector2 = Vector2(xx, S.y + 98 * g - 55)
		var kat: float = 0.09 * cos(j * 7.24) + 0.00029 * (803 - xx)
		var dl: float = (29 + 79 * r(j + 730)) * (0.89 + 0.48 * g)
		var wys: float = 7 + r(j + 86) * 14
		plama(p + Vector2(0, 4), dl, wys, ton("0b0910", b * 0.64), kat)
		plama(p, dl, wys * 0.86, ton(cien, b * 0.56), kat)
		plama(p - Vector2(dl * 0.26, 3), dl * (0.24 + 0.48 * g), wys * 0.51, ton(blik, b * 0.36), kat - 0.067)


# Sam płomień z obrazu świecy. Nasada osadzona w knotku, szkło pozostaje
# fragmentem oryginalnego kostiumu. Grzbiet i czubek płomienia mają osobny ruch.
func _latarnia(zar: float, wiatr: Vector2, odcien: String = "eb9b49") -> void:
	if zar < 0.01:
		return
	var z: float = sin(f * 0.29) + 0.37 * cos(f * 0.57)
	var p: Vector2 = A("rekwizyt") + Vector2(0, 9)
	if not przod:
		blask(p, 193 + 8 * z, 172, ton(odcien, 0.52 * zar))
		_wilgoc(p.x, 183, "9e562b", "febc79", zar * 0.67)
		return
	blask(p, 87 + 4 * z, 99, ton(odcien, 0.64 * zar))
	blask(A("dlon") + Vector2(0, 11), 44, 37, ton(odcien, 0.43 * zar))
	blask(A("oko") + Vector2(0, 26), 66, 39, ton(odcien, 0.34 * zar), 0.33)
	var kartka: Texture2D = _paleta[2]
	var motyw: Rect2 = _wycinki[29]
	var gesto: int = 15
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	for j in range(gesto + 1):
		var t: float = j / float(gesto)
		var v: float = 0.468 * (1 - t)
		var zmarszczka: float = sin(t * 11.6 - 0.29 * f)
		var skret: float = t * t * zmarszczka
		for i in range(gesto + 1):
			var s: float = i / float(gesto)
			var g: float = 0.23 + 0.753 * s
			var os: float = g - 0.36 - 0.48 * t
			var wierzch: Vector2 = p + Vector2(os * 49 + 3 * z * t, -t * (26 + z * 3.2))
			wierzch += wiatr * (t * 0.38 + t * t * 0.62)
			wierzch.x += t * 4.7 * sin(7 * t - f * 0.23) + os * (2.9 * skret + 3.2 * zmarszczka)
			wierzch.y += t * 1.81 * sin(f * 0.22 - 4.8 * s)
			xy.append(wierzch)
			uv.append((motyw.position + motyw.size * Vector2(g, v)) / kartka.get_size())
			var plomien: float = exp(-pow((os + 0.12 * skret) * 6.7, 2)) * (0.34 + 0.66 * sin(PI * t))
			kol.append(Color(1.0 + 0.19 * plomien, 0.91 + 0.14 * plomien, 0.77 + 0.24 * plomien, minf(1, zar * 1.25) * smoothstep(0.0, 0.19, t + 0.06)))
	_trasa(xy, uv, kol, gesto + 1, gesto + 1, kartka)
	# Dwa różne odbicia na szybkach. Płomień widać w szkle również
	# w chwili, gdy zasłania go rękaw.
	var kier_lampy: Vector2 = p - A("dlon")
	var dol: Vector2 = kier_lampy.normalized()
	var bok: Vector2 = dol.orthogonal()
	var polysk: float = clampf(0.32 + wiatr.x * 0.007 + 0.11 * z, 0.15, 0.68)
	var stopka: Vector2 = p + dol * 5
	var lin: PackedVector2Array = _wygiecie(stopka - bok * 18, stopka - bok * 4 + dol, stopka + bok * 11 - dol, stopka + bok * 19, 1, 8)
	impasto(lin, 3.1, ton("693119", 0.36 * zar), ton("d57837", 0.67 * zar), ton("ffdf88", 0.81 * zar), 14, 0.78)
	plama(p + bok * (11.4 + z) - dol * 9, 6.3, 1.47, ton("ffdb88", zar * polysk), dol.angle())
	plama(p - bok * 14 - dol * (12 + z * 2), 4.4, 1.6, ton("d18346", zar * (0.68 - polysk)), dol.angle())


func _popiol(p: Vector2, roz: float, kat: float, al: float, s: String = "c4784a", b: String = "ffdda4") -> void:
	if al < 0.008 or roz < 0.13:
		return
	var obrot: float = 0.73 + 0.24 * cos(kat * 1.63)
	var brzeg: Vector2 = Vector2.from_angle(kat) * roz
	plama(p, roz, 0.46 * roz * obrot, ton(s, al), kat)
	plama(p + Vector2(-0.15, -0.07) * roz, 0.61 * roz, 0.27 * roz * obrot, ton(b, al), kat - 0.09)
	if roz > 5.3:
		plama(p - brzeg * 0.56 + brzeg.orthogonal() * 0.12, 0.32 * roz, 0.13 * roz, ton(b, 0.81 * al), kat + 0.31)


# Dym zgina się zgodnie z osią podmuchu. Brzeg jest rzadszy w miejscu
# skrętu. Refleks od spodu prześwituje przez grzbiet kolejnej fałdy.
func _dym_w_ruchu(pts: PackedVector2Array, szer: float, al: float, tint: Color, faza: float, swiatlo: float = 0.0) -> void:
	if al < 0.006 or absf(szer) < 0.7 or pts.size() < 3:
		return
	var dlugosc: float = 0
	for k in range(1, pts.size()):
		dlugosc += pts[k].distance_to(pts[k - 1])
	if dlugosc < 1:
		return
	var zacisk: float = smoothstep(1.0, 0.71 * absf(szer) + 1.0, dlugosc)
	var n: int = pts.size()
	var osie: PackedVector2Array = _kierunki(pts, szer)
	var prost: Rect2 = _wycinki[22]
	var tekst: Texture2D = _paleta[2]
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var sz: int = 7
	for i in range(n):
		var q: float = float(i) / (n - 1)
		var nrm: Vector2 = osie[i]
		var grzbiet: float = sin(6.6 * q + faza - 0.067 * f)
		var wygasanie: float = 0.81 + 0.19 * sin(PI * q)
		var szerokosc: float = szer * (0.63 + 0.37 * zacisk) * (0.93 + 0.09 * grzbiet)
		for j in range(sz + 1):
			var t: float = float(j) / sz
			var ruch: float = sin(q * 7.73 + t * 3.97 + faza - 0.052 * f)
			var odch: float = (0.5 - t) * (0.93 + 0.11 * ruch)
			var uklad: float = sin(t * PI) * sin(q * PI)
			var przeswit: float = 0.89 + 0.12 * ruch * (0.78 + 0.22 * grzbiet)
			var kant: float = exp(-pow((t - 0.43 - 0.14 * ruch) * 7.3, 2))
			var odcien: Color = tint * (0.88 + 0.15 * ruch + 0.16 * kant)
			odcien += Color(0.33, 0.18, 0.08) * (kant * swiatlo)
			xy.append(pts[i] + nrm * szerokosc * (odch + 0.026 * ruch * uklad))
			uv.append((prost.position + Vector2(q, t) * prost.size) / tekst.get_size())
			kol.append(Color(odcien, clampf(al * zacisk * przeswit * wygasanie, 0, 1)))
	_trasa(xy, uv, kol, n, sz + 1, tekst)


# Spodnia warstwa mgły ma stały kierunek ruchu. Powietrze nad nią rozdziela
# się na cienkie fałdy, których prędkość zależy od wysokości.
func _opona(p: Vector2, dl: float, wys: float, kat: float, al: float, barwa: Color, idx: int) -> void:
	if al < 0.01:
		return
	var os: Vector2 = Vector2.from_angle(kat) * dl
	var n: Vector2 = Vector2.UP.rotated(kat) * wys
	var ruch: float = 0.31 * sin(f * 0.053 + idx)
	var sr: Vector2 = p + Vector2(0, 8 * ruch)
	var lin: PackedVector2Array = _wygiecie(sr - os * 0.55, sr + n * (ruch + 0.36) - os * 0.2, sr + os * 0.32 - n * 0.47, sr + os * 0.61)
	_dym_w_ruchu(lin, wys, al * 0.91, barwa, idx * 2.74)
	blask(p, absf(dl) * 0.69, absf(wys) * 0.63, Color(barwa, al * 0.26), kat)
	for j in range(3):
		var sk: float = sin(f * 0.029 + idx * 7 + j * 2.77)
		var s: Vector2 = sr + n * (0.46 * sk)
		var zg: PackedVector2Array = _wygiecie(s - os * 0.43, s - os * 0.26 - n * sk * 0.63, s + n * 0.56 * sk, s + os * 0.5, 1.0, 12)
		impasto(zg, absf(wys) * (0.26 + 0.18 * r(idx + j)), ton("181625", al * 0.21), Color(barwa, al * 0.24), ton("fddcaa", al * 0.15), j + idx, 1.6)


# Plama światła pozostaje od strony latarni, gdy odlew się obraca.
# Na stemplu wydobywa rant.
func _odlew(id: int, p: Vector2, wym: Vector2, kat: float, al: float, pivot: Vector2, barwa: Color, uderzenie: float) -> void:
	if al < 0.006:
		return
	var motyw: Rect2 = _wycinki[20 + id]
	var tekst: Texture2D = _paleta[2]
	var roz: Vector2 = tekst.get_size()
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var n: int = 21
	var lat: Vector2 = (A("rekwizyt") - p).normalized().rotated(-kat)
	var blysk: float = 0.36 + 0.64 * uderzenie
	var ambra: Color = Color(0.51, 0.34, 0.15)
	var stal: Color = Color(0.21, 0.27, 0.39)
	for j in range(n + 1):
		var y: float = float(j) / n
		for i in range(n + 1):
			var x: float = float(i) / n
			var org: Vector2 = Vector2(x, y)
			var delta: Vector2 = org - pivot
			var zloto: float
			var zimny: float
			var polton: float
			var odleglosc: float = delta.length()
			var kier: float = delta.dot(lat)
			var rant: float = exp(-pow((odleglosc - 0.376) * 21, 2))
			var przejscie: float = exp(-pow((kier - 0.115 - 0.097 * sin(kat * 1.26)) * 8.5, 2))
			zloto = (0.61 + kier) * rant + 0.73 * przejscie
			zimny = (0.53 - kier) * rant
			polton = 0.83 + 0.15 * rant + 0.35 * kier
			var tonacja: Color = barwa * polton + ambra * (zloto * blysk) + stal * zimny
			xy.append(p + (delta * wym).rotated(kat))
			uv.append((motyw.position + motyw.size * org) / roz)
			kol.append(Color(tonacja, al))
	_trasa(xy, uv, kol, n + 1, n + 1, tekst)

func _inkantacja() -> void:
	var reka: Vector2 = B("dlon")
	var oddech: Vector2 = B("oko") + Vector2(-14, 28)
	var sila: float = w(g1 - 17, chwyt, h1, h3 + 6)
	var mrowienie: float = puls(h1, 5) + 0.79 * puls(h2 + 1, 4) + 1.24 * puls(h3, 5)
	var p: Vector2 = reka + Vector2(-76 * sila + 43 * mrowienie, -13 - 38 * sila - 23 * mrowienie)
	var grad: float = e(h2 - 3, h2 + 26)
	if not przod:
		blask(p, 256, 169, ton("773260", 0.69 * sila))
		blask(oddech, 192, 154, ton("bd9697", 0.58 * mrowienie))
		_wilgoc(reka.x, 211, "74324c", "be7d8c", sila * 0.66)
		return
	var z: float = e(g2, wyrzut)
	var nitka: PackedVector2Array = _wygiecie(reka + Vector2(32, 0), reka + Vector2(-12, -62 * z), p + Vector2(16, 29 * sin(f * 0.129)), p + Vector2(-78 * z, 178 * grad))
	olej_po_linii(9, nitka, 64 + 106 * z, sila, true, ton("e9b9be"), 8)
	var owad: Vector2 = p + Vector2(49 * grad, 263 * grad * grad - 21 * sin(f * 0.22))
	var roz: float = 106 * z
	var wachlarz: float = 0.68 + 0.29 * sin(f * 0.37) - 0.24 * puls(h1 + 4, 5)
	var lot: float = w(chwyt - 21, wyrzut, h2 + 14, h3 + 10)
	olej(4, owad, Vector2(roz * wachlarz, roz * 0.84), -0.36 + grad * 5 + 0.23 * mrowienie, lot, Vector2(0.52, 0.54), ton("eabba7"), 8)
	blask(owad, 74, 73, ton("ab415f", lot * 0.43))
	# Podmuch cofa się pod dolną wargę. Złamane kłęby odrywają się od palców.
	var wiatr: float = w(chwyt, wyrzut, h2 + 14, h3 + 17)
	var tlumienie: float = e(h2, h3)
	var dym: Vector2 = p.lerp(oddech, tlumienie)
	var nic: PackedVector2Array = _wygiecie(dym - Vector2(48, 0), dym + Vector2(0, -76 * z * sin(f * 0.09)), oddech + Vector2(-34, 51), oddech + Vector2(17, 7))
	olej_po_linii(1, nic, 104 - 64 * tlumienie, 0.89 * wiatr, true, ton("b493ba"), 8)
	blask(oddech, 68, 51, ton("ffc699", 0.73 * puls(h3 + 1, 5)))
	for j in range(32):
		var g: float = r(j * 7 + 19)
		var a: float = h1 + 12 * g + (j % 3) * 13
		var q: float = u(a, a + 37 + 32 * r(j + 96))
		if q <= 0 or q >= 1:
			continue
		var odl: Vector2 = Vector2(219 * r(j + 21) - 43, 466 * q - 189 * g)
		var sr: Vector2 = reka - Vector2(94, 37) + odl * q
		var al: float = sin(q * PI) * smoothstep(0.0, 29.0, S.y - sr.y)
		if j % 4 == 2:
			olej(9, sr, Vector2(43 + 34 * g, 36 + 15 * cos(13 * q + j)), 6.37 * q + j * 2.43, al * 0.91, Vector2(0.5, 0.5), ton("b8a5ae"), 8)
		else:
			_popiol(sr, 4 + 8.6 * g, j + 7 * q, al, "813645", "eeab8a")


func _dzwiek() -> void:
	var lampa: Vector2 = A("rekwizyt")
	var gest: Vector2 = A("druga") + Vector2(2, 28)
	var palce: Vector2 = B("dlon")
	var tonacja: float = puls(wyrzut, 6) + 0.89 * puls(wyrzut + 18, 5) + 0.68 * puls(wyrzut + 36, 5)
	var ciezar: float = w(g1 - 20, chwyt, h2 + 2, h3 + 23)
	var wydech: float = w(g2 - 9, wyrzut - 6, h2, h3 + 39)
	_latarnia(0.89 * ciezar, Vector2(38 * wydech, 19 * wydech - 7 * tonacja))
	_inkantacja()
	var od: Vector2 = gest.lerp(lampa + Vector2(135, -38), e(g2 - 3, wyrzut + 7))
	_podmuch(lampa,od,wydech,tonacja,ciezar)
	# Drganie krawędzi widać przede wszystkim w porwanym przez dźwięk dymie.
	# Trzy różne fronty mają wspólny punkt przyłożenia siły.
	for j in range(3):
		var at: float = h1 + 18 * j
		var a: float = wyrzut - 3 + 18 * j
		var zycie: float = w(a, a + 8, at - 1, at + 18)
		if zycie < 0.01:
			continue
		var q: float = u(a, at)
		var po: float = u(at, at + 18)
		var p: Vector2 = tor(j, q, od + Vector2(61, 9), palce + Vector2(-79 + 37 * j, -31))
		p += Vector2(po * 183, -37 * po)
		var wys: float = 52 + 143 * q + 34 * po - 24 * j
		var wachlarz: float = (0.32 + r(j + 811) * 0.62) * wys
		var odbicie: float = puls(at + 3, 6)
		var nachyl: float = 0.18 * cos(3 * j) - 0.08 * q
		if not przod:
			_wilgoc(p.x, 224, "7a6355", "f9cc86", zycie * 0.78)
			_opona(Vector2(p.x - 119, T.y - 46), 286, -94, -0.1, zycie * 0.81, ton("a99989"), j)
			blask(p, 258, 284, ton("918a8c", zycie * 0.46))
			continue
		var gorny: Vector2 = p + Vector2(-wachlarz - 66, -wys).rotated(nachyl)
		var dolny: Vector2 = p + Vector2(-wachlarz, wys * 0.83).rotated(nachyl)
		var c: Vector2 = p + Vector2(32, -0.49 * wys)
		var b: Vector2 = p + Vector2(47, 0.31 * wys)
		var smuga: PackedVector2Array = _wygiecie(gorny, c, b, dolny)
		_dym_w_ruchu(smuga, (137 + 71 * q) * (1 if j == 1 else -1), 0.89 * zycie, ton("d8c5ac"), 2.39 * j, odbicie)
		var aa: Vector2 = gorny.lerp(p, 0.46)
		var bb: Vector2 = dolny.lerp(p, 0.29)
		var oddech: PackedVector2Array = _wygiecie(aa, c + Vector2(72 * odbicie, -22), b - Vector2(0, 12), bb)
		impasto(oddech, 23 + 26 * odbicie, ton("432533", 0.43 * zycie), ton("c3743f", 0.78 * zycie), ton("ffe5a0", 0.96 * zycie), 427 + 3 * j, 1.83)
		blask(p, 113, 126, ton("efbc67", zycie * (0.41 + 0.33 * odbicie) * moc))
		for k in range(29):
			var t: float = r(163 * j + k * 7)
			var m: Vector2 = gorny.bezier_interpolate(c, b, dolny, t)
			var s: float = r(619 + k)
			m += Vector2(-143 * s + 36 * sin(f * 0.11 + 7.3 * k), 63 * (s - 0.47))
			_popiol(m, (2.1 + 6.1 * s) * q, 2.97 * t - 0.1 * j, zycie)
	# Po wybrzmieniu nie utrzymujemy jasnego źródła, zostaje osypujący się popiół.
	if przod:
		for i in range(39):
			var t: float = u(h2 - 3 + r(413 + i) * 29, 237 + r(i + 72) * 48)
			var p: Vector2 = palce + Vector2(-61 - 351 * r(91 + i) + 38 * sin(i + t * 9.2), -91 + 147 * r(71 + i) + 351 * t * t)
			_popiol(p, 2.4 + 3.1 * r(75 + i), i + t * 4.12, sin(PI * t) * 0.77)


# 02. Pusty kondukt. Czoło pochodu osłania następnego żałobnika.
# Po trafieniu najpierw ustępuje bark, potem całun opada na kostki.
func _zalobnik(idx: int, baza: Vector2, wys: float, al: float, powstanie: float, cios: float, upadek: float, pchniecie: float, liliowy: bool = false) -> void:
	if wys < 2 or al < 0.008:
		return
	var tekst: Texture2D = _paleta[2]
	var motyw: Rect2 = _wycinki[23 if idx == 0 else 24]
	var krok: float = sin(f * 0.128 + 1.73 * idx)
	var zakos: float = sin(f * 0.071 + 2.71 * idx)
	var n: int = 24
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var barwa: Color = ton("acbfc8" if idx == 0 else ("78869e" if idx == 1 else "93adca"))
	var szer: float = wys * (0.78 if idx == 0 else (0.83 if idx == 1 else 0.96))
	var wygiecie: float = 1 - powstanie
	var ku_ziemi: float = 0.63 + 0.37 * powstanie
	var swiatlo_tkaniny: Color = ton("ffbf84")
	var szarosc: Color = ton("677897")
	for j in range(n + 1):
		var y: float = j / float(n)
		var dy: float = (1 - y)
		for i in range(n + 1):
			var x: float = i / float(n)
			var bark: float = exp(-pow((y - 0.32 - 0.08 * x) * 4.12, 2))
			var nadgarstek: float = smoothstep(0.52, 0.78, x) * smoothstep(0.29, 0.54, y)
			var fala: float = sin(6.11 * y + x * 2.28 - 0.121 * f + idx)
			var krok2: float = krok * 0.042 * (1 - x) * y
			# Uderzenie zasysa głębszą fałdę przy barku. Dół całunu
			# przez chwilę zostaje w tyle i gubi ciepłe odbicie.
			var luz: float = sin(9.8 * x + 5.3 * y - 0.105 * f + idx) * fala
			var zgiecie: float = x - 0.55 + 0.31 * (y - 0.43) - 0.046 * luz
			var grzbiet: float = exp(-pow(zgiecie * 12.9, 2)) * (0.41 + 0.59 * dy)
			var zagleb: float = exp(-pow((zgiecie - 0.128) * 13.2, 2))
			var brzeg: float = exp(-pow((y - 0.22 + 0.63 * (x - 0.55)) * 17, 2))
			var jasnosc: float = grzbiet + 0.73 * brzeg + 0.68 * nadgarstek * pchniecie
			var kat: float = (0.12 * zakos + 0.073 * krok - 0.09 * idx) * dy
			var p: Vector2 = Vector2((x - 0.5 + kat) * szer, -dy * wys)
			p.x += wys * (0.061 * y * fala - 0.31 * y * y * powstanie + 0.3 * wygiecie * dy)
			p.x -= (34 * dy + 36 * bark) * cios + 73 * upadek * y
			p.x += pchniecie * (56 * dy + 28 * bark + 64 * nadgarstek)
			p.y += wys * (0.025 * fala + krok2 + 0.56 * wygiecie * dy)
			p.y += (y - 0.27) * 17 * zakos + cios * 23 * bark
			p.y += (0.61 * wys * dy + (1 - x) * 37) * upadek
			p.y -= nadgarstek * pchniecie * (87 + 48 * x)
			p += Vector2(6.7 * luz, 3.2 * (fala + luz)) * y * ku_ziemi
			p.x -= bark * grzbiet * cios * 7.8
			xy.append(baza + p)
			uv.append((motyw.position + motyw.size * Vector2(x, y)) / tekst.get_size())
			var cieplo: float = 0.24 * (1 - x) + 0.93 * bark * cios * x
			var tonacja: Color = barwa.lerp(szarosc, zagleb * 0.47).lerp(swiatlo_tkaniny, cieplo)
			tonacja *= 0.71 + 0.29 * dy + 0.13 * fala + 0.48 * cios * x * bark
			tonacja *= 1 + jasnosc * (0.25 + 0.21 * cios) - 0.19 * zagleb - 0.11 * upadek
			if liliowy:
				var srebro: float = exp(-pow((x-.27-.14*fala)*6.7,2.0))*(.21+.23*cios)
				tonacja = Color(.62+srebro,.71+srebro,1.52+srebro)*(.91+.14*dy+.22*bark*cios)
			var zanik: float = clampf(1.0 - 0.51 * y * y - 0.38 * upadek, 0, 1)
			kol.append(Color(tonacja, al * zanik))
	_trasa(xy, uv, kol, n + 1, n + 1, tekst)


func _kondukt() -> void:
	var pol: Vector2 = A("brzuch").lerp(A("tyl"), 0.59)
	var reka: Vector2 = B("dlon")
	var zew: float = w(g1 - 20, g2 - 9, h3, 277)
	var pochod: float = w(g1 + 6, chwyt, h3 + 2, 282)
	var unos: float = e(g1 + 2, wyrzut)
	_latarnia(zew, Vector2(-14 * zew, -14 * zew))
	if not przod:
		blask(pol, 172, 221, ton("7e7684", zew * 0.64))
		blask(Vector2(801, T.y - 213), 471, 289, ton("58657c", pochod * 0.78))
		_wilgoc(777, 417, "545065", "e1aa7d", 0.88 * pochod)
		_opona(pol.lerp(S + Vector2(291, -67), unos), 541, 177, 0.13, zew * 0.61, ton("837684"), 1)
		_opona(S + Vector2(444, -54), -581, 144, -0.07, pochod * 0.69, ton("837b8a"), 4)
	else:
		var pocz: Vector2 = pol + Vector2(-3, 4)
		var kon: Vector2 = S + Vector2(275 * unos, -53)
		var marsz: PackedVector2Array = _wygiecie(pocz, pocz + Vector2(148 * unos, -49), kon - Vector2(97 * unos, 42), kon)
		_dym_w_ruchu(marsz, 177, 0.79 * w(g1 - 3, g2, wyrzut, h1 + 21), ton("aca4a5"), 0.72)
	# Najdalsza postać idzie pierwsza, trzecia wychyla się dopiero po jej upadku.
	for idx in range(3):
		var dotyk: float = h1 + 18 * idx
		var wezwanie: float = g1 + 5 + idx * 28
		var q: float = e(wezwanie, wyrzut + idx * 16)
		var cios: float = puls(dotyk + 3, 5)
		var opad: float = e(dotyk + 4, dotyk + 31)
		var skok: float = e(h3 - 15, h3 + 7) if idx == 2 else 0.0
		var wyjscie: float = e(wezwanie, wezwanie + 51)
		var wys: float = (373 if idx == 0 else (309 if idx == 1 else 417)) * (0.63 + 0.37 * wyjscie)
		var al: float = w(wezwanie, wezwanie + 28, dotyk + 4, dotyk + 37)
		var cel: Vector2 = Vector2(921 - 137 * idx + (92 * e(h1 + 2, dotyk) if idx > 0 else 0), T.y - 3 + idx * 4)
		var p: Vector2 = pol.lerp(cel, q)
		p += Vector2(-21 * cios + 13 * sin(f * 0.108 + idx) + 181 * skok, 8 * sin(f * 0.093 + idx * 1.24))
		var bark: Vector2 = p + Vector2(58 - 33 * cios + 59 * skok, -0.68 * wys + 26 * cios)
		var od: Vector2 = p - Vector2(122 + 23 * idx, 26)
		if not przod:
			blask(p, 157, 36, ton("0c0c18", 0.91 * al))
			blask(bark, 178, 147, ton("a79f99", 0.29 * al + 0.37 * cios))
			_zalobnik(idx, p, wys, al, wyjscie, cios, opad, skok)
			_opona(od, 206 + 98 * opad, 71 + 83 * opad, 0.11, 0.63 * al * wyjscie, ton("958c95"), 5 + idx)
			continue
		var atak: float = u(dotyk - 29, dotyk)
		var z: float = w(dotyk - 34, dotyk - 21, dotyk - 1, dotyk + 6)
		blask(reka, 117, 84, ton("dea340", 0.64 * z))
		var loc: Vector2 = tor(idx, atak, reka, bark)
		if z > 0.01:
			var sl: PackedVector2Array = PackedVector2Array()
			for k in range(15):
				var t: float = atak * (1 - 0.92 * k / 14.0)
				sl.append(tor(idx, t, reka, bark))
			olej_po_linii(8, sl, 129 + 36 * atak, z * 0.93 * smoothstep(0, 0.29, atak), true, ton("e9be8c"), 7)
			olej(3, loc, Vector2(-171, 126), 0.52 * sin(atak * 7.3 + idx), z, Vector2(0.46, 0.48), ton("fbd693"), 7)
			blask(loc, 128, 77, ton("eea53d", z * 0.44))
		blask(bark, 156, 142, ton("fcc36a", 0.97 * cios * moc))
		# Część plew osiada na ciele widma i opada wraz z nim.
		for j in range(35):
			var g: float = r(j * 7 + 37 * idx)
			var t: float = u(dotyk - 1 + 5 * g, dotyk + 31 + 32 * g)
			if t <= 0 or t >= 1:
				continue
			var ciecz: Vector2 = Vector2(cel.x + 54 + 171 * skok, T.y - 0.66 * wys)
			ciecz += Vector2(271 * (r(j + 54) - 0.71) * t, 491 * t * t - 241 * t * g)
			ciecz.y = minf(ciecz.y, T.y + 21 * r(72 + j))
			if j in [3, 10, 28]:
				olej(3, ciecz, Vector2(62 + 33 * g, 52), j + t * 7, sin(PI * t) * 0.78, Vector2(0.5, 0.5), ton("eec894"), 7)
			else:
				_popiol(ciecz, 3.9 + g * 8.2, 8.61 * t + j * 2.42, sin(PI * t))
		if idx == 2:
			var palce: Vector2 = bark.lerp(B("piers") + Vector2(-6, 8), e(h3 - 12, h3 + 2))
			var uderz: float = w(h3 - 15, h3, h3 + 6, h3 + 23)
			var przegub: Vector2 = bark + Vector2(-44, 24)
			var lokiec: Vector2 = przegub.lerp(palce, 0.49) + Vector2(0, 81 - 52 * skok)
			var styk: float = puls(h3 + 1, 4.7)
			var kosc: Vector2 = palce + Vector2(-29, 22)
			var rozsun: float = smoothstep(0.04, 0.73, skok)
			var lin: PackedVector2Array = _wygiecie(przegub, lokiec + Vector2(-37, 21), lokiec, kosc)
			_dym_w_ruchu(lin, 101, 0.94 * uderz, ton("ceb48c"), 2.51, uderz)
			# Łokieć łamie szatę. Rozświetlona krawędź rękawa biegnie
			# do nadgarstka, a pod dłonią na chwilę wgniata się tkanina.
			var skraj: PackedVector2Array = _wygiecie(przegub + Vector2(-9, 13), lokiec + Vector2(-59, 56), lokiec + Vector2(12, 14), kosc + Vector2(23, -14))
			impasto(skraj, 25 + styk * 6, ton("392836", uderz * rozsun), ton("a98370", 0.88 * uderz * rozsun), ton("eabf86", 0.76 * uderz * rozsun), 81, 1.74)
			var bruzda: Vector2 = palce + Vector2(7, 9)
			plama(bruzda, 49, 24, ton("371f29", 0.72 * styk), 1.29)
			blask(bruzda + Vector2(8, -23), 79, 58, ton("ffe3a2", 0.75 * styk))
			olej(6, palce, Vector2(-113, 99), 0.72 - 0.28 * skok, 0.92 * uderz, Vector2(0.32, 0.41), ton("cfb893"), 8)
			blask(palce, 112, 93, ton("dbc6aa", 0.71 * uderz))


# 03. Krucza dziesięcina. Głowa i tors ptaka idą za dziobem. Skrzydło
# ugina się najpierw pod barkiem, później w nadgarstku i na końcach lotek.
func _kruk(dziob: Vector2, wys: float, kat: float, faza: float, zryw: float, al: float, drugi: bool = false) -> void:
	if wys < 1 or al < 0.01:
		return
	var tekst: Texture2D = _paleta[2]
	var motyw: Rect2 = _wycinki[25]
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var wym: Vector2 = tekst.get_size()
	var n: int = 28
	var napor: float = sin(faza)
	var szybowanie: float = 1 - 0.79 * zryw
	var os: Vector2 = Vector2(0.99, 0.51)
	var bark: Vector2 = Vector2(0.61, 0.54)
	for j in range(n + 1):
		var y: float = j / float(n)
		for i in range(n + 1):
			var x: float = i / float(n)
			var p: Vector2 = Vector2(x, y)
			var delta: Vector2 = p - bark
			var lotka: float = 1 - smoothstep(0.32, 0.63, x)
			var czubek: float = 1 - smoothstep(0.07, 0.54, y)
			var nasada: float = (1 - smoothstep(0.47, 0.68, y)) * (1 - smoothstep(0.58, 0.79, x))
			var glebia: float = smoothstep(0.33, 0.47, x) * czubek
			var nadgarstek: float = 0.5 + 0.5 * sin(faza - 0.68 * lotka + 0.37 * glebia)
			var zakres: float = (0.32 + 0.68 * lotka) * (0.26 + 0.74 * czubek)
			var ruch: float = -0.91 * nadgarstek * nasada * zakres * szybowanie
			var ramie: Vector2 = delta.rotated(ruch)
			ramie.x += nasada * (0.09 * cos(faza - 0.33) + 0.08 * zryw) * czubek
			ramie.y += nasada * (0.21 * nadgarstek - 0.13 * zryw) * czubek
			# Przy dolnej zmianie kierunku lotki nakrywają grzbiet.
			# W rzutowaniu piór zachowujemy odstęp, żeby ich jasna oś
			# nie została dwukrotnie zagięta pod ciemniejszy spód skrzydła.
			var docisk: float = smoothstep(0.35, 0.99, nadgarstek) * nasada * lotka * szybowanie
			var wachlarz: float = 1 - smoothstep(0.0, 0.67, y)
			var ugiecie: Vector2 = delta + Vector2(-0.31 * wachlarz + 0.09 * cos(faza - 0.33) * czubek, 0.76 * (0.62 - y))
			ramie = ramie.lerp(ugiecie, 0.81 * docisk)
			ramie += Vector2(-0.012, 0.009) * nasada * lotka * sin(faza - 0.76 - y * 5.37)
			ramie.y += 0.034 * sin(faza - 1.06) * smoothstep(0.68, 0.89, y)
			var pazury: float = smoothstep(0.67, 0.79, y) * smoothstep(0.29, 0.41, x)
			ramie += Vector2(0.16, -0.07) * pazury * zryw
			var punkt: Vector2 = dziob + ((ramie + bark - os) * wys).rotated(kat)
			var refleks: float = (0.19 + 0.24 * cos(faza - 2 * x) + 0.23 * zryw) * nasada
			var barwa: Color = Color(0.84 + refleks, 0.89 + 0.75 * refleks, 0.94 + 0.41 * refleks)
			barwa *= 0.95 - 0.18 * napor * czubek
			var grzbiet: float = y - 0.261 - 0.44 * (x - 0.48) - 0.05 * cos(5.2 * x + faza)
			var lotki: float = exp(-pow(grzbiet * 14, 2)) * nasada
			var kark: float = exp(-pow((x - 0.72) * 9.2, 2) - pow((y - 0.48) * 14, 2))
			barwa *= 1.0 - 0.26 * nasada * docisk - 0.09 * sin(faza - 1.34) * lotka
			barwa += Color(0.19, 0.21, 0.32) * lotki * (1.0 - napor * 0.77)
			barwa += Color(0.43, 0.24, 0.14) * kark * (0.53 + 0.87 * zryw)
			if drugi:
				var zimno: float = exp(-pow((y-.31+.18*x-.09*sin(faza-x))*9.1,2.0))
				var brzeg: float = zimno*(.33+.21*zryw)
				barwa *= Color(.46+brzeg,.56+brzeg,1.04+brzeg*1.41)
			xy.append(punkt)
			uv.append((motyw.position + motyw.size * p) / wym)
			kol.append(Color(barwa, al))
	_trasa(xy, uv, kol, n + 1, n + 1, tekst)
	var oko: Vector2 = dziob + Vector2(-0.154, -0.044).rotated(kat) * wys
	var grzebien: Vector2 = dziob + Vector2(-0.069, -0.06).rotated(kat) * wys
	blask(oko, 12, 9, ton("becbff" if drugi else "ffad54", al * (0.44 + 0.42 * zryw)))
	plama(oko, wys * 0.01, wys * 0.0058, ton("ffe8a6", al * (0.71 + 0.27 * zryw)), kat - 0.34)
	plama(grzebien, 0.032 * wys, 0.0062 * wys, ton("ffdd91", al * (0.23 + 0.73 * zryw)), kat + 0.06)


func _oderwanie(p: Vector2, sr: Vector2, at: float, idx: int) -> void:
	var rana: float = w(at + 7, at + 19, 243 + idx * 5, 277 + idx * 3)
	var piecze: float = puls(at + 19, 5)
	var wyrwanie: float = e(at, at + 11)
	var dreszcz: float = puls(at + 2, 4)
	var plastry: float = w(g1 - 17 + idx * 12, g2 + 11 * idx, at + 1, at + 14)
	var os: Vector2 = Vector2(13 - 9 * idx, -11 + 12 * idx)
	# Mokra strona kory jest ciemniejsza. Po odejściu płata odsłania się rana.
	var krawedz: float = -0.56 + 0.47 * idx
	var pod: Vector2 = sr + os + Vector2(6, 8)
	plama(pod, 24 + 6 * piecze, 47, ton("200e16", rana * 0.84), krawedz)
	olej(6, sr + os, Vector2(42 + 16 * piecze, 67 + 13 * idx), -0.56 + 0.47 * idx, rana, Vector2(0.51, 0.5), ton("e8774b"), 5)
	blask(sr + os, 117, 89, ton("e45527", 0.67 * piecze * moc))
	blask(p, 127, 99, ton("dd9c47", 0.59 * dreszcz))
	if plastry > 0.01:
		var zer: Vector2 = p + Vector2(-91, -58) * wyrwanie
		var dl: float = 98 + 24 * r(412 + idx)
		var wiel: float = e(g1 - 16 + idx * 12, g2 + 13 * idx)
		var skos: float = -0.47 - 0.56 * idx - 0.91 * wyrwanie
		olej(3, p.lerp(sr, 0.33) + Vector2(-46, 26) * wyrwanie, Vector2(136, 176 - 23 * idx) * wiel, 0.89 - 0.42 * idx, plastry * 0.88, Vector2(0.5, 0.5), ton("847956"), 5)
		var roz: Vector2 = Vector2(dl, 1.24 * dl) * wiel
		var osad: Vector2 = zer + Vector2(5 + 6 * wyrwanie, 12)
		olej(6, osad, roz, skos, 0.72 * plastry * (1 - wyrwanie), Vector2(0.56, 0.47), ton("200f14"), 5)
		for j in range(3):
			var s: float = r(j * 9 + 173 * idx)
			var kon: Vector2 = sr + Vector2(21 - 29 * s, 28 * (j - 1) - 9 * s)
			var przyczep: Vector2 = zer + Vector2(12, 18 * (j - 1)).rotated(skos)
			var zg: Vector2 = kon + Vector2(-41, 38 + 34 * s) * (1 - wyrwanie)
			var kolec: Vector2 = przyczep + Vector2(15, 23 * sin(f * 0.18 + j))
			var fib: PackedVector2Array = _wygiecie(kon, zg, kolec, przyczep, 1 - e(at + 3 + s * 4, at + 8 + s * 6))
			var doba: float = puls(at + 1 + 3 * s, 4.2) * plastry
			impasto(fib, 5.1 + 6.7 * s, ton("462718", doba), ton("c47534", doba), ton("ffd278", doba), j + 56, 2.24)
		olej(6, zer, roz, skos, plastry, Vector2(0.56, 0.47), ton("c4b585").lerp(ton("ffde98"), 0.71 * dreszcz), 5)
		var kant: Vector2 = zer + Vector2(-0.11, -0.23).rotated(skos) * dl
		plama(kant, 18, 4, ton("ffdf8a", 0.73 * dreszcz), skos + 1.19)
	for j in range(26):
		var z: float = r(j * 7 + 83 * idx)
		var q: float = u(at + z * 5, at + 22 + 13 * r(j + 92))
		if q <= 0 or q >= 1:
			continue
		var dl: float = 11 + 32 * z
		var a: Vector2 = p + Vector2(-25, 0)
		var cel: Vector2 = sr + Vector2(33 * sin(1.71 * j + idx), -23 + 43 * z)
		var s: Vector2 = a.bezier_interpolate(a + Vector2(-94 * z - 38, -57 - 163 * r(82 + j)), cel + Vector2(-66 * z, -213 * z), cel, q)
		if j % 3 == 1:
			olej(6, s, Vector2(dl, 0.47 * dl), j + q * 9.79, sin(q * PI), Vector2(0.5, 0.5), ton("d9b688"), 5)
		else:
			_popiol(s, dl * 0.21, 2.21 * j + q * 9, sin(q * PI), "875c42", "ffd380")


func _dziesiecina() -> void:
	var bark: Vector2 = A("piers") + Vector2(-63, -61)
	var piers: Vector2 = B("piers") + Vector2(-24, 16)
	var bitwa: float = w(g1 - 20, chwyt, h3 + 12, 279)
	var poryw: float = w(g1 - 13, g2 + 16, wyrzut, h1)
	var szpon: float = puls(h1, 5) + puls(h2, 5) + puls(h3, 5)
	_latarnia(0.76 * bitwa, Vector2(-17 * poryw, -21 * szpon))
	if not przod:
		blask(bark, 206, 186, ton("81819e", poryw * 0.67))
		blask(piers, 272, 217, ton("b2823c", 0.59 * bitwa + 0.32 * szpon))
		_wilgoc(T.x - 39, 279, "805330", "e19853", bitwa * 0.69 + 0.46 * szpon)
		_opona(bark + Vector2(64, -6), 293, 172, -0.59, 0.64 * poryw, ton("735e89"), 56)
	for i in range(3):
		var z: float = absf(i - 1.0)
		var at: float = h1 + 18 * i
		var p: Vector2 = piers + Vector2(-113 + 34 * z, -69 + 74 * i)
		if przod:
			_oderwanie(p, piers, at, i)
		var q: float = e(g1 - 7 + 13 * i, chwyt + 7 * i)
		var dalej: float = u(wyrzut - 6 + 13 * i, at)
		var po: float = u(at, at + 55)
		var zryw: float = puls(at + 3, 6)
		var wyjscie: float = sin(PI * minf(1, po * 4.12))
		var lot: float = w(g2 + i * 7, chwyt + 8 * i, at + 22, at + 52)
		var faza: float = f * (0.366 - 0.037 * i) + 2.97 * i - 0.61 * zryw
		var start: Vector2 = bark + Vector2(7 * i, -13 + i * 6)
		var punkt: Vector2 = S + Vector2(233 + 76 * i, -492 + 73 * i)
		if i == 2:
			punkt.y += 51
		var dziob: Vector2 = start.bezier_interpolate(start + Vector2(-131, -143), punkt + Vector2(-75, -97 + 83 * i), punkt, q)
		var miejsce: Vector2 = tor(i, dalej, dziob, p)
		miejsce.y += (26 * sin(PI * dalej) + 9 * sin(faza - 0.64)) * (1 - dalej)
		miejsce += Vector2(431 * po * po, (-384 + 117 * i) * po)
		miejsce += Vector2(-81, -51) * wyjscie
		var kier: float = -0.73 * sin(PI * q) + 0.67 * dalej - 1.64 * e(at, at + 13) + 0.68 * e(at + 8, at + 42)
		var wys: float = (173 + i * 29) * (0.47 + 0.53 * e(g2 + i * 6, chwyt + i * 8))
		var sr: Vector2 = miejsce - Vector2(0.46, 0.07).rotated(kier) * wys
		if not przod:
			var cien: Vector2 = Vector2(sr.x + 21, T.y + 7)
			olej(5, cien, Vector2(wys * 1.24, -wys * 0.22), 0.048, lot * 0.57, Vector2(0.5, 0.5), ton("0b0c12"))
			blask(sr, 199, 144, ton("8e8da5", 0.56 * lot), kier)
			continue
		var pioro: float = w(g1 - 6 + 13 * i, g1 + 8 + 14 * i, g2 + i * 7, chwyt + i * 9)
		olej(6, dziob, Vector2(53 + 41 * q, 87 + 45 * q), i * 0.43 + q * 6.15, pioro, Vector2(q * 0.29 + 0.1, 0.94 - 0.61 * q))
		if wyjscie > 0.01:
			olej(6, miejsce + Vector2(6, 14), Vector2(54, 72), kier + po * 9.4, wyjscie, Vector2(0.61, 0.37), ton("e6c181"), 5)
		_kruk(miejsce, wys, kier, faza, zryw, lot)
		for j in range(7):
			var roz: float = 29 + r(i * 11 + j * 7) * 44
			var t: float = u(at - 3 + j * 2, at + 38 + 32 * r(j + 47))
			if t <= 0 or t >= 1:
				continue
			var wiatr: float = sin(t * 9 + j * 2.38)
			var odlot: Vector2 = p + Vector2((-316 * r(j * 6 + i) + 41 * wiatr) * t, 372 * t * t - 116 * t)
			odlot.y = minf(odlot.y, T.y + 13 * r(730 + j))
			olej(6, odlot, Vector2(roz * (0.59 + 0.29 * wiatr), roz), 1.37 * i + 2.35 * j + 3.8 * t, sin(PI * t), Vector2(0.49, 0.51), ton("b3aea9"))


# 04. Zastaw cienia. Rzut sylwetki korzysta z dokładnie tej samej siatki co
# poruszający się Wodnik. Zastaw składa się przy dłoni, odcisk zostaje na ziemi.
func _rzut_cienia(pieczec: Vector2, wysuniecie: float, nacisk: float, al: float) -> void:
	if al < 0.008:
		return
	var plan:Node=get_parent()
	if plan is SubViewport:plan=plan.get_parent()
	if plan==null:return
	var aktor=plan.get("wrog")
	if aktor == null or aktor._siatka == null:
		return
	var glowa: Vector2 = B("glowa")
	var h: float = maxf(131, T.y - glowa.y)
	var x: float = lerpf(0.39, (glowa.x - pieczec.x) / h, wysuniecie)
	var skos: float = 0.203 * wysuniecie
	var y: float = lerpf(-0.204, (T.y - pieczec.y + skos * (glowa.x - T.x)) / h, wysuniecie)
	var m: Transform2D = Transform2D(Vector2(1, skos), Vector2(x, y), T)
	var s: float = aktor._skala
	var zero: Vector2 = aktor._zero
	var poz: Transform2D = Transform2D(0.0, Vector2.ONE * s, 0.0, -zero * s)
	var obiekt: Transform2D = m * poz
	var odbicie: Transform2D = Transform2D(0, Vector2(3, -5 - 8 * nacisk)) * obiekt
	draw_mesh(aktor._siatka, aktor._png, odbicie, ton("6a4732", 0.48 * al))
	draw_mesh(aktor._siatka, aktor._png, obiekt, ton("0c0a10", 0.98 * al))


func _lak(p: Vector2, al: float, uderzenie: float) -> void:
	if al < 0.01:
		return
	var skala: float = e(h1 - 4, h1 + 8)
	var roz: float = (0.74 + 0.26 * skala + 0.12 * uderzenie)
	blask(p, 219, 81, ton("e87733", 0.46 * al + 0.57 * uderzenie))
	# Pod pieczęcią wosk wycieka od strony naciśniętej dłoni. Zarys plamy
	# zostaje także po zaniknięciu brązu. Wilgotna glina przyjmuje ostatnie krople.
	for j in range(7):
		var z: float = r(j * 3 + 81)
		var lewo: float = -1.0 if j % 3 == 2 else 1.0
		var sr: Vector2 = p + Vector2(32 * (z - 0.56), 17 * sin(j * 5.13))
		var kon: Vector2 = p + Vector2(lewo * (85 + z * 86), 39 * sin(j * 7.18))
		var wylew: float = e(h1 + j, h1 + 10 + j * 2)
		if wylew < 0.035:
			continue
		var krzywa1: Vector2 = sr + Vector2(lewo * 55, -34 * z)
		var krzywa2: Vector2 = kon + Vector2(-32 * lewo, 29 * z)
		var struga: PackedVector2Array = _wygiecie(sr, krzywa1, krzywa2, kon, wylew)
		var korzen: Vector2 = sr.bezier_interpolate(krzywa1, krzywa2, kon, wylew * 0.72)
		var brzeg: Vector2 = struga[struga.size() - 1]
		var swiatlo: float = 0.36 + 0.52 * uderzenie + 0.25 * sin(wylew * PI)
		var pien: float = al * wylew
		var kat: float = (brzeg - korzen).angle()
		var dol: Vector2 = korzen + Vector2(3, 10 + 3 * z)
		plama(dol, 41 + z * 8, 11 + z * 8, ton("160c15", 0.74 * pien), 0.37 * sin(kat))
		impasto(struga, 27 + 22 * z, ton("41151b", al), ton("822021", al), ton("ff8753", al), 612 + j, 1.97)
		# Tuż pod wierzchnią błoną przesuwa się wąski odblask,
		# który urywa się przy zastygającej krawędzi wosku.
		var poziom: Vector2 = korzen.lerp(brzeg, 0.27 * z)
		var czubek: Vector2 = poziom - Vector2(1, 4.7 + 4.1 * z)
		var cienka: PackedVector2Array = _wygiecie(czubek - Vector2(lewo * 22, -4), czubek + Vector2(1, 1), czubek + Vector2(lewo * 11, -3), brzeg, 0.81 + 0.13 * z, 11)
		impasto(cienka, 4.1 + z * 3.8, ton("501725", pien * 0.67), ton("c45230", pien), ton("ffd47a", pien * swiatlo), 208 + j, 1.67)
		plama(czubek + Vector2(lewo * 7, 0), 6 + 4 * z, 1.6, ton("ffc37c", 0.81 * pien * swiatlo), kat)
	olej(7, p, Vector2(192, 87) * roz, -0.07, al, Vector2(0.49, 0.49), ton("683031"))
	_odlew(7, p - Vector2(0, 7), Vector2(175, 102) * roz, -0.08, al, Vector2(0.49, 0.49), ton("f7b984"), uderzenie)
	for j in range(57):
		var z: float = r(j * 5 + 6)
		var a: float = h1 + 18 * (j % 3) + z * 4
		var q: float = u(a, a + 19 + 26 * r(911 + j))
		if q <= 0 or q >= 1:
			continue
		var g: float = r(413 + j)
		var pos: Vector2 = p + Vector2((z - 0.5) * 437 * q, -4 * q * (1 - q) * (37 + 174 * g) + q * (g - 0.81) * 46)
		_popiol(pos, 3.2 + 11 * r(615 + j), j + q * 8.19, sin(q * PI), "882a21", "ffb259")


func _zastaw() -> void:
	var lampa: Vector2 = A("rekwizyt")
	var zacisk: Vector2 = A("druga")
	var miejsce: Vector2 = T + Vector2(-404, -21)
	var wydech: float = w(g1 - 20, chwyt, h3 + 22, 277)
	var wzrost: float = w(g2 - 13, wyrzut + 14, 258, 284)
	var wbicie: float = e(h1 - 4, h1 + 6)
	var pieczec: float = w(h1 - 3, h1 + 8, 261, 286)
	var ruch: float = u(wyrzut - 2, h1 + 1)
	var szarp: float = puls(h1, 4.7) + puls(h2, 4.7) + puls(h3, 5.4)
	var skurcz: float = puls(h1 + 4, 6) + puls(h2 + 4, 5) + puls(h3 + 4, 5)
	var stopa: Vector2 = B("stopa") + Vector2(0, -42)
	var brzuch: Vector2 = B("brzuch")
	var nadgarstek: Vector2 = B("dlon").lerp(B("piers"), 0.14)
	_latarnia(wydech, Vector2(21.0 * wydech, -19.0 * szarp))
	if not przod:
		_wilgoc(T.x - 249, 559, "b67033", "ffcf75", wydech)
		blask(miejsce + Vector2(123, -21), 382, 108, ton("e7a951", 0.89 * wydech))
		blask(stopa, 231, 154, ton("cc672d", 0.69 * skurcz))
		# Światło przenika pod przyziemny dym. Poniżej stóp biegnie drugi,
		# krótszy ślad od metalu odbijającego jasność latarni.
		var pasmo: PackedVector2Array = _wygiecie(lampa, lampa + Vector2(149, 53), miejsce + Vector2(36, -79), T + Vector2(137, -29))
		impasto(pasmo, 272, ton("542831", 0.06 * wydech), ton("996032", 0.21 * wydech), ton("f9a849", 0.31 * wydech), 7, 1.32)
		_opona(miejsce + Vector2(136, -82), 693, 192, 0.07, 0.48 * wydech, ton("955d4b"), 18)
		# Zatrzaśnięty zarys traci farbę na miejscu, bez obrotu z powrotem.
		if not wariant.is_empty() and ma_augment("cien_za_cien") and bool(wariant.get("wiezy",true)):
			_rzut_cienia(miejsce, e(g2-13,wyrzut+14), szarp*e(h3+2,h3-4), .99*wzrost)
		else:
			_rzut_cienia(miejsce, wzrost, szarp, 0.96 * wzrost)
		for j in range(18):
			var z: float = r(316 + j)
			var pos: Vector2 = T.lerp(miejsce, z * wzrost)
			pos.y += 53 * (r(j * 3 + 42) - 0.5)
			plama(pos, 71 * z + 31, 14 + r(16 + j) * 13, ton("1a1016", pieczec * 0.63), 0.079 + 0.29 * sin(j * 2.71))
		var od: Vector2 = B("tyl")
		var naciag: Vector2 = miejsce + Vector2(87, -13)
		var slad_cienia: PackedVector2Array = _wygiecie(od, od + Vector2(-69, 33), naciag + Vector2(106, -72 * szarp), naciag)
		olej_po_linii(7, slad_cienia, 104 + 86 * szarp, pieczec * 0.91, true, ton("36212a"), 8)
		return
	blask(zacisk, 73, 65, ton("f5a244", 0.58 * wydech))
	# Na czas lotu widoczna jest krawędź pieczęci, która opada przednią
	# stroną na ziemię. Odbite światło przesuwa się ku palcom postaci.
	var p: Vector2 = tor(1, ruch, zacisk + Vector2(-23, 16), miejsce)
	var ciel: float = w(g1 + 4, chwyt, h1 - 1, h1 + 7)
	var wiel: float = 43 + 133 * ruch
	var kat: float = 6.21 * ruch - 0.41 * (1 - ruch)
	var wym: Vector2 = Vector2(wiel, wiel * (1 - 0.42 * ruch - 0.32 * sin(PI * ruch)))
	_odlew(7, p, wym, kat, ciel, Vector2(0.51, 0.49), ton("e9ab89"), 0.41 + 0.47 * sin(PI * ruch))
	blask(p, 112, 78, ton("eb6e31", 0.71 * ciel))
	for i in range(24):
		var q: float = u(wyrzut + i * 0.47, h1 + i * 0.39)
		var os: Vector2 = tor(1, q, zacisk, miejsce) + Vector2(29 * cos(i), 53 * sin(i)) * sin(q * PI)
		_popiol(os, 3.7 + i % 9, 2.35 * i + q * 3.6, sin(q * PI), "922916", "ffa757")
	if pieczec > 0.005:
		var luz: float = 1 - 0.91 * szarp
		var zlap: float = e(h1 + 2, h2 - 1)
		var reka: Vector2 = miejsce.lerp(nadgarstek, zlap)
		var pocz: Vector2 = miejsce + Vector2(12, -9)
		var szata: PackedVector2Array = _wygiecie(pocz, pocz + Vector2(143, -111 + 123 * luz) * zlap, reka + Vector2(-104, 19 + 176 * luz) * zlap, reka)
		var polaczenie: float = pieczec * smoothstep(0.03, 0.43, zlap)
		impasto(szata, (79 + 33 * luz) * zlap, ton("0c0a12", polaczenie), ton("251524", polaczenie), ton("985345", 0.86 * polaczenie), 5, 2.56)
		olej_po_linii(7, szata, (144 + 46 * luz) * zlap, polaczenie, true, ton("75404a"), 8)
		var kleszcze: PackedVector2Array = _wygiecie(miejsce - Vector2(19, 2), miejsce + Vector2(51, -14 * szarp), stopa - Vector2(24, 136 * szarp), stopa, wbicie)
		impasto(kleszcze, 58, ton("171016", pieczec), ton("301521", pieczec), ton("eb783e", pieczec), 3, 2.19)
		var chwytaj: float = polaczenie * zlap
		var zar: float = 0.09 + 0.63 * szarp + 0.29 * skurcz
		var ucisk: Vector2 = reka + Vector2(7, 9)
		var kostka: Vector2 = stopa + Vector2(9, -3)
		plama(ucisk, 39, 19, ton("180f19", chwytaj * 0.81), -0.75)
		plama(kostka, 47, 21, ton("1e111a", pieczec * 0.73), -0.52)
		var odblask: PackedVector2Array = _wygiecie(ucisk - Vector2(7, 26), ucisk + Vector2(11, -22), ucisk + Vector2(21, -25), ucisk + Vector2(25, 4), 1.0, 9)
		impasto(odblask, 6.9, ton("441827", chwytaj), ton("954338", chwytaj * zar), ton("ef9a64", chwytaj * zar), 119, 1.34)
		olej(6, reka, Vector2(-148 * zlap, 133 * zlap), -1.06, pieczec, Vector2(0.34, 0.48), ton("77414a").lerp(ton("c36548"), 0.42 * szarp), 8)
		var kaptur: PackedVector2Array = _wygiecie(stopa - Vector2(15, -12), stopa + Vector2(145, -18), brzuch - Vector2(3, 17), brzuch, zlap)
		_dym_w_ruchu(kaptur, 149, pieczec * 0.91, ton("663240"), 4.92, szarp)
		_lak(miejsce, pieczec, szarp * moc)
		blask(reka, 84, 79, ton("e97a37", 0.57 * skurcz))
		blask(stopa, 113, 62, ton("c06a39", 0.65 * szarp))
		for j in range(29):
			var t: float = u(h1 + j % 3 * 18, h1 + j % 3 * 18 + 31 + 18 * r(57 + j))
			var sr: Vector2 = stopa + Vector2(-228 * r(312 + j) * t, 34 + 14 * sin(j * 4.31) - 328 * t * (1 - t))
			_popiol(sr, 4 + 8 * r(39 + j), j + 4 * t, sin(PI * t), "3a1916", "d2834a")


# 05. Gość w latarni. Wciągnięta wdechem postać najpierw ukazuje twarz.
# Ostatnie fałdy mgły pozostają jeszcze przy mostku, kiedy głowa dotyka szkła.
func _oblicze(p: Vector2, wys: float, kat: float, al: float, skurcz: float, cieplo: float) -> void:
	if wys < 2 or al < 0.008:
		return
	var tekst: Texture2D = _paleta[2]
	var motyw: Rect2 = _wycinki[28]
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var n: int = 26
	var z: float = sin(0.191 * f)
	var iskra: float = 0.6 + 0.36 * sin(f * 0.156)
	var zimny: Color = Color(0.63, 0.92, 0.99).lerp(Color(1.0, 0.83, 0.66), cieplo)
	var kosci: Color = Color(0.23, 0.34, 0.34).lerp(Color(0.36, 0.23, 0.06), cieplo)
	var jama: Color = Color(0.39, 0.48, 0.57).lerp(Color(0.57, 0.29, 0.23), cieplo)
	for j in range(n + 1):
		var y: float = j / float(n)
		for i in range(n + 1):
			var x: float = i / float(n)
			var welon: float = 1 - smoothstep(0.12, 0.68, x)
			var szczeka: float = smoothstep(0.36, 0.82, y) * (1 - welon)
			var zew: float = 0.076 * sin(f * 0.16 + 6.93 * x + 3.74 * y)
			var dt: Vector2 = Vector2((0.71 - x) * (1.13 + 0.63 * skurcz), y - 0.39)
			dt.y *= 1.0 - 0.57 * skurcz
			var gardlo: float = (0.18 * z - 0.17 * skurcz) * (1 - 0.77 * skurcz)
			dt.y += szczeka * gardlo + welon * (zew + 0.26 * cos(f * 0.09 + 4.65 * x))
			dt.x += (0.08 + 0.14 * skurcz) * szczeka + welon * zew
			xy.append(p + (dt * wys).rotated(kat))
			uv.append((motyw.position + motyw.size * Vector2(x, y)) / tekst.get_size())
			# Cień pozostaje wewnątrz oczodołu. Po łuku jarzmowym wędruje
			# wąski odblask, który w pobliżu knotka zmienia barwę.
			var oko: float = exp(-pow((x - 0.696) * 9.8, 2) - pow((y - 0.299 + 0.48 * (x - 0.7)) * 27, 2))
			var usta: float = exp(-pow((x - 0.741 + 0.36 * (y - 0.61)) * 13.7, 2) - pow((y - 0.594) * 8.3, 2))
			var czolo: float = exp(-pow((x - 0.785 + 0.068 * z) * 7.6, 2) - pow((y - 0.14) * 10, 2))
			var brzeg: float = exp(-pow((x - 0.747) * 6.7, 2) - pow((y - 0.36 + 0.57 * (x - 0.73)) * 22, 2))
			var cien: float = minf(1, oko + 0.86 * usta)
			var swiatlo: Color = zimny.lerp(jama, cien)
			swiatlo *= 1.13 - welon * 0.23 + 0.08 * cos(4.8 * x + f * 0.089)
			swiatlo += kosci * (czolo * 0.73 + brzeg * (0.31 + iskra))
			kol.append(Color(swiatlo, al * (1 - 0.58 * welon)))
	_trasa(xy, uv, kol, n + 1, n + 1, tekst)


func _oddech(p: Vector2, al: float, ruch: float, zycie: bool) -> void:
	if al < 0.01:
		return
	var lewe: float = -1.0 if p.x < 800 else 1.0
	var wyp: float = sin(f * 0.123 + lewe)
	var zimny: Color = ton("623326" if zycie else "231a2d", al)
	var zolc: Color = ton("c36536" if zycie else "547181", al)
	var brzeg: Color = ton("ffdf86" if zycie else "a0ccc1", al)
	var piers: Vector2 = p + Vector2(6 * ruch, 13 - 9 * ruch)
	blask(p, 102, 113, ton("d47430" if zycie else "263345", 0.67 * al))
	# Podniesienie żeber postępuje od obojczyka. Materia w zagłębieniu
	# zapada się ku mostkowi. Krawędź przyjmuje światło z wnętrza płuc.
	var cien: Vector2 = piers + Vector2(13 * lewe, -17 * ruch)
	olej(7, cien, Vector2(lewe * (96 + 19 * ruch), 127), 0.27 * lewe + 0.14 * wyp, al * 0.77, Vector2(0.55, 0.5), ton("f7ad69" if zycie else "688994"), 8)
	var gora: Vector2 = piers + Vector2(29 * lewe, -64 - 17 * ruch)
	var dol: Vector2 = piers + Vector2(-14 * lewe, 53 + wyp * 12)
	var zgiecie: Vector2 = piers + Vector2(lewe * (41 + 24 * ruch), -13)
	var oddech: PackedVector2Array = _wygiecie(dol, dol + Vector2(-54 * lewe, -72), zgiecie, gora)
	_dym_w_ruchu(oddech, 99 + 45 * ruch, al * 0.72, ton("f8ac61" if zycie else "7ca0a6"), 0.72 + lewe, ruch if zycie else 0.0)
	for i in range(3):
		var g: float = i / 2.0
		var sr: Vector2 = piers + Vector2(lewe * (31 - 27 * g), -43 + 77 * g)
		var nacisk: float = clampf(1.47 * ruch - 0.34 * g, 0, 1)
		var szer: float = (41 + 38 * sin(0.28 + 2.89 * g)) * (0.71 + 0.43 * nacisk)
		var skos: float = sin(f * 0.12 + i * 0.8)
		var od: Vector2 = sr + Vector2(-0.64 * szer * lewe, -19 + 21 * sin(i * 3.86))
		var kon: Vector2 = sr + Vector2(0.74 * szer * lewe, 23 + 15 * g - 10 * nacisk)
		var ruch1: Vector2 = sr + Vector2(-0.42 * szer * lewe, -18 * nacisk + 9 * skos)
		var ruch2: Vector2 = sr + Vector2(0.86 * szer * lewe, -32 + skos * 11 - 14 * nacisk)
		var zebro: PackedVector2Array = _wygiecie(od, ruch1, ruch2, kon)
		var roz: float = 21 - g * 8 + 4 * skos
		var dolna: Vector2 = Vector2(4 * lewe, 8 + 4 * skos)
		var zagleb: PackedVector2Array = _wygiecie(od + dolna * 0.43, ruch1 + dolna, ruch2 + dolna, kon + dolna * 0.26)
		impasto(zagleb, roz * 1.34, ton("190f18", al * 0.59), Color(zimny, 0.81 * al), Color(zolc, 0.61 * al), 433 + i, 1.41)
		impasto(zebro, roz, zimny, zolc, brzeg, 38 + i * 17, 1.92)
		var odslon: float = 0.15 + 0.08 * sin(f * 0.094 + i) + 0.23 * nacisk
		var krawedz: Vector2 = od.bezier_interpolate(ruch1, ruch2, kon, odslon)
		var koniec: Vector2 = od.bezier_interpolate(ruch1, ruch2, kon, odslon + 0.41 - 0.09 * g)
		var garb: Vector2 = od.bezier_interpolate(ruch1, ruch2, kon, odslon + 0.15) - dolna * 0.73
		var miedza: PackedVector2Array = _wygiecie(krawedz - dolna * 0.23, garb - Vector2(3, 1), garb + Vector2(6, -2), koniec - dolna * 0.27, 1, 10)
		var jasnosc: float = (0.37 + 0.53 * nacisk) * al
		impasto(miedza, 4.8 - g * 1.36, Color(zimny, jasnosc * 0.61), Color(zolc, jasnosc), Color(brzeg, jasnosc), i + 37, 1.19)
		blask(sr + Vector2(-9, -17), 27, 21, Color(brzeg, 0.49 * al * nacisk))
	blask(zgiecie, 67, 54, ton("fbc263" if zycie else "779b9d", al * 0.61))


func _gosc() -> void:
	var lampa: Vector2 = A("rekwizyt")
	var odbiorca: Vector2 = A("piers")
	var piers: Vector2 = B("piers") + Vector2(-26, -3)
	var pierwszy: float = w(g1 - 20, g1 + 6, g2 - 7, chwyt)
	var zimno: float = w(g2 - 12, wyrzut - 6, h1 + 9, h3 + 23)
	var wydech: float = w(chwyt - 5, h1, h2, h3 + 11)
	var latanie: float = u(h1 - 2, h3)
	var osabienie: float = w(g2, wyrzut, h3 + 6, 279)
	var leczenie: float = w(h3 - 3, h3 + 18, 250, 286)
	var ogien: float = w(h3 - 8, h3 + 3, 246, 281)
	var poryw: float = puls(h1 + 3, 6)
	var buch: float = puls(h3 + 3, 6)
	var oderwanie: float = e(wyrzut - 13, h1 + 5)
	var maska: float = w(wyrzut - 12, h1, h3 - 3, h3 + 7)
	var przyjecie: float = e(h2 - 2, h3)
	var duch: Vector2 = tor(1, latanie, piers + Vector2(-56, -29) * oderwanie, lampa)
	duch.y += sin(PI * latanie) * (37 + 51 * cos(5.43 * latanie + 0.54))
	duch += Vector2(-29 * poryw, -12 * sin(f * 0.17) * sin(PI * latanie))
	var swiatlo_szkla: float = .69 if ma_augment("latarnia_z_kosci") and bool(wariant.get("egzekucja",false)) else 1.
	_latarnia(0.83 * pierwszy + 1.16 * ogien*swiatlo_szkla, Vector2(17 * pierwszy - 23 * ogien, -13 * ogien - 53 * buch))
	if not przod:
		_wilgoc(T.x - 39, 246, "415564", "92b3aa", zimno)
		_wilgoc(duch.x, 216, "688285", "c0ccad", maska * 0.81)
		_wilgoc(S.x + 82, 317, "b56c32", "f9c362", ogien)
		blask(piers, 263, 232, ton("5e8093", 0.58 * osabienie + 0.24 * poryw))
		blask(duch, 289, 232, ton("78aca7", 0.76 * maska))
		blask(odbiorca, 263, 240, ton("df8f3f", 0.66 * leczenie))
		blask(lampa + Vector2(1, 21), 382, 367, ton("e8933c", (0.76 * ogien + 0.44 * buch)*swiatlo_szkla))
		_opona(piers + Vector2(103, -13), -353, 223, -0.63, 0.62 * zimno, ton("78929c"), 11)
		_opona(duch + Vector2(21, 33), 381, -238, -0.2, 0.7 * maska, ton("83b4b3"), 12)
		# Po nagłym wdechu cień ostatniej fałdy oświetla także niskie poszycie.
		_opona(S + Vector2(137, -74), 441, 137, 0.12, 0.55 * ogien, ton("d9854d"), 13)
		return
	blask(lampa, 57, 78, ton("150f1b", 0.91 * w(g2, chwyt, h2 + 11, h3 + 6)))
	var p: Vector2 = lampa + Vector2(0, -11)
	var szczyt: Vector2 = p + Vector2(38 + 37 * sin(f * 0.073), -93 - 43 * e(chwyt - 22, wyrzut))
	var zw: PackedVector2Array = _wygiecie(p, p + Vector2(-13, -71), szczyt + Vector2(47, 42), szczyt, e(g2 - 7, chwyt + 8))
	_dym_w_ruchu(zw, 83, 0.62 * zimno, ton("738594"), 2.31)
	_oddech(odbiorca, w(g1 - 11, g2 + 2, h2 + 6, h3 + 13) * 0.68, pierwszy, false)
	_oddech(piers, osabienie * 0.87, 1.0 - e(wyrzut, h2), false)
	blask(piers, 97, 63, ton("d7d0ac", 0.57 * poryw))
	# Naciągnięty welon rozrywa się najpierw u dołu. Ostatnie pasmo
	# ciągnie się od obojczyka Zmory aż do szyjki latarni.
	for j in range(4):
		var rozdarcie: float = e(h1 + 7 + 4 * j, h2 - 2 + 6 * j)
		var al: float = w(wyrzut - 7 + 2 * j, h1, h2 + 5 * j, h3 + 14)
		if al < 0.01:
			continue
		var dl: float = 1.0 - rozdarcie
		var od: Vector2 = piers + Vector2(-4, 57 - 29 * j) * dl
		var t: float = maxf(0, latanie - 0.65 + 0.07 * j)
		var ogon: Vector2 = od.lerp(tor(1, t, piers, lampa) + Vector2(0, 52 * sin(PI * t)), rozdarcie)
		var z: float = sin(f * 0.135 + j * 2.4)
		var cof: Vector2 = ogon - duch
		var a: Vector2 = duch + cof * 0.28 + Vector2(0, 79 * z)
		var b: Vector2 = ogon - cof * 0.26 + Vector2(0, -103 * z + 94 * dl)
		var welon: PackedVector2Array = _wygiecie(duch + Vector2(4, 7), a, b, ogon)
		var tint: Color = ton("7895a9").lerp(ton("d09865"), przyjecie * (0.49 + j * 0.14))
		var szer: float = (84 + 51 * r(41 + j)) * (1.0 - 0.34 * przyjecie)
		_dym_w_ruchu(welon, szer * (1 if j % 2 == 0 else -1), 0.78 * al, tint, j * 2.78, przyjecie)
		if j == 1:
			impasto(welon, 71, ton("391d33", 0.31 * al), ton("7b8d92", 0.41 * al), ton("b8d4c6", 0.68 * al), 17, 2.7)
	var wys: float = (37 + 114 * oderwanie + 97 * sin(PI * latanie)) * (1.0 - 0.81 * przyjecie)
	var kat: float = 0.22 * sin(f * 0.124) + 0.36 * cos(PI * latanie)
	_oblicze(duch, wys, kat, maska, e(h2 + 4, h3), przyjecie)
	blask(duch, 91, 73, ton("abdfd1", 0.45 * maska))
	for j in range(67):
		var q: float = u(h1 - 9 + 23 * r(j + 87), h3 - 5 + 21 * r(710 + j))
		if q <= 0 or q >= 1:
			continue
		var g: float = r(j * 7 + 43)
		var pos: Vector2 = tor(1, q, piers, lampa)
		pos += Vector2(59 * sin(2.31 * j + q * 9.2), 39 + (49 + g * 47) * cos(7 * q + j * 3.6)) * sin(q * PI)
		if j % 9 == 4:
			olej(2, pos, Vector2(63 + 38 * g, 34 + 31 * g), 0.16 + 0.68 * sin(q * 7.79 + j), sin(q * PI) * 0.69, Vector2(0.54, 0.5), ton("8097a0"))
		else:
			_popiol(pos, 2.6 + 8 * g, -0.14 + 0.68 * sin(8 * q + j), sin(q * PI), "73959a", "c6e7dc")
	var powrot: float = e(h3 - 2, h3 + 14)
	var zrodlo: Vector2 = lampa.lerp(odbiorca, powrot)
	var wir: PackedVector2Array = _wygiecie(lampa, lampa + Vector2(-28, 83), odbiorca + Vector2(21, 119), odbiorca, powrot)
	_dym_w_ruchu(wir, 151, w(h3, h3 + 8, 243, 264), ton("ffaa4f"), 5.37, ogien)
	# Przed zapłonem na szybie jest jeszcze widoczny chłodny ślad.
	# Powrót światła do ciała zaczyna się przy dolnym okuciu.
	var kres: float = w(h2 + 6, h3 - 1, h3 + 3, h3 + 17)
	var kropla: Vector2 = lampa + Vector2(13 - 21 * powrot, -6 + 19 * powrot)
	var barwa: Color = ton("acded2").lerp(ton("ffde8a"), powrot)
	blask(kropla, 21, 31, Color(barwa, kres * 0.82), -0.07)
	plama(kropla, 12, 3.2, Color(barwa, kres * 0.87), 1.43 - powrot)
	blask(lampa, 148, 143, ton("ffeab3", 0.79 * buch * moc*swiatlo_szkla))
	blask(zrodlo, 105, 121, ton("fdb84d", 0.68 * ogien*swiatlo_szkla))
	for j in range(32):
		var q: float = u(h3 - 3 + j * 0.27, h3 + 13 + 23 * r(j + 62))
		var os: Vector2 = Vector2.from_angle(2.39 * j + q * 0.92)
		var pos: Vector2 = lampa.lerp(odbiorca, q) + os * (43 + 94 * r(47 + j)) * sin(q * PI)
		_popiol(pos, 4 + 8 * r(91 + j), os.angle(), sin(PI * q))
	_oddech(odbiorca, 0.83 * leczenie, powrot, true)
	blask(odbiorca, 106, 123, ton("ffc774", 0.63 * leczenie))
	blask(A("oko"), 65, 53, ton("ffc668", 0.54 * puls(h3 + 21, 12)))

func _popielec(p: Vector2, c1: Vector2, c2: Vector2, kon: Vector2, szer: float, al: float, cien: Color, szczyt: Color, k: int, obraz: int = 22) -> void:
	var dl: float = kon.distance_to(p)
	if dl<2 or absf(szer)<1. or al<.005 or not _wycinki.has(obraz):
		return
	var papier: Texture2D = _paleta[floori(obraz/10.)]
	var motyw: Rect2 = _wycinki[obraz]
	var roz: Vector2 = papier.get_size()
	var bok: Vector2 = p.direction_to(kon).orthogonal()
	var powiew: float = minf(1.,dl/(.57*absf(szer)))
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var kol := PackedColorArray()
	var faza: float = k*.72-f*.084
	for i in range(25):
		var q: float = i/24.
		var pod: Vector2 = p.lerp(kon,q)
		var prog: float = sin(q*PI)
		var petla: float = (p.bezier_interpolate(c1,c2,kon,q)-pod).dot(bok)
		var wlos: float = sin(faza+7.13*q)*.073+.045*sin(faza*1.72+13.8*q)
		var os: Vector2 = pod+bok*(petla+szer*prog*wlos)*powiew
		var gr: float = szer*(.68+.32*prog)*(.54+.46*powiew)
		var odblysk: float = .46+.19*sin(4.26*q+faza*.77)
		for j in range(8):
			var t: float = j/7.
			var swit: float = exp(-pow((t-odblysk)*5.8,2.0))*(.63+.29*cos(faza*.54+q*7.9))
			var barwa: Color = cien.lerp(szczyt,swit)
			xy.append(os+bok*(.5-t)*gr)
			uv.append((motyw.position+Vector2(q,t)*motyw.size)/roz)
			kol.append(Color(barwa,al*powiew*(.72+.28*prog)))
	_trasa(xy,uv,kol,25,8,papier)


# Górna część obrazu świecy od knotka po wywinięty czubek. Cienkie końce
# farby dostają inne opóźnienie niż środek ognia tuż nad knotem.
func _plomyk(p: Vector2, kon: Vector2, gr: float, sila: float, k: int, pod: Color, brzeg: Color, iskra: Color) -> void:
	var dl: float = p.distance_to(kon)
	if sila<.004 or gr<.8 or dl<2.0 or not _wycinki.has(29):
		return
	var papier: Texture2D = _paleta[2]
	var motyw: Rect2 = _wycinki[29]
	var roz: Vector2 = papier.get_size()
	var bok: Vector2 = p.direction_to(kon).orthogonal()
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var kol := PackedColorArray()
	var linia := PackedVector2Array()
	var wicher: float = f*(.19+.051*r(302+k))+k
	for i in range(23):
		var t: float = i/22.
		var a: float = sin(t*PI)
		var fala: float = .19*sin(wicher-6.64*t)+.073*cos(.83*wicher-12.31*t)
		var z: Vector2 = p.lerp(kon,t)+bok*gr*minf(1.,dl/gr)*fala*a
		var swiatlo: float = .56+.24*sin(wicher-3*t)
		var rdzen: float = .335+.551*pow(t,1.31)
		var szer: float = gr*(1.67+.14*sin(7.*t-wicher))
		if i<17:
			linia.append(z+bok*gr*(.062*sin(t*7.81-wicher)-.06)*a)
		for j in range(13):
			var x: float = .225+.757*j/12.
			var glina: Color = pod.lerp(brzeg,clampf(.23+t*.49+.24*swiatlo,0.,1.))
			var odbicie: float = exp(-pow((x-rdzen+.023)*9.1,2.0))
			var barwa: Color = glina.lerp(iskra,odbicie*(.42+.41*(1.-t)))
			xy.append(z+bok*(rdzen-x)*szer)
			uv.append((motyw.position+Vector2(x,.463*(1.-t))*motyw.size)/roz)
			kol.append(Color(barwa,sila*smoothstep(0.,.11,t+.036)))
	_trasa(xy,uv,kol,23,13,papier)
	impasto(linia,minf(gr*.31,dl*.24),Color(pod,.33*sila),Color(brzeg,.58*sila),Color(iskra,.89*sila),k,2.1)
	blask(linia[5],gr*.83,gr*.57,Color(iskra,.51*sila),p.angle_to_point(kon))


# Przy każdym z trzech wydechów ogień wydostaje się spod szkła i chwyta
# od środka gruby kłąb dymu. Z jego końca wychodzą dawne trzy fronty.
func _podmuch(lampa: Vector2, od: Vector2, al: float, drga: float, ciezar: float) -> void:
	var knot: Vector2 = lampa + Vector2(1,8)
	var p: Vector2 = od + Vector2(61,9)
	var t: float = e(g2-8,wyrzut-4)
	var ruch: float = sin(.139*f)
	var czubek: Vector2 = knot.lerp(p,t)+Vector2(12.,-47.-11.*ruch)*(1.-t)
	if not przod:
		_wilgoc(lampa.x+41,226,"6a3741","fdba74",.49*ciezar+.46*drga)
		blask(czubek,222,193,ton("a47263",al*.49+drga*.21))
		_popielec(knot-Vector2(63,-18),knot-Vector2(0,142),czubek+Vector2(73,121),czubek+Vector2(94,-13),233,al*.76,ton("604b59"),ton("dbc4b4"),15)
		return
	var s: float = w(g1-16,g2,wyrzut+27,h3+25)
	if s<.008:
		return
	blask(A("dlon"),75,56,ton("ffbe6b",.45*drga+.28*ciezar))
	var cieplo: Color = ton("e57d47")
	var rdzen: Color = ton("ffefb0")
	for i in range(3):
		var dreszcz: float = puls(wyrzut+18*i,5.1)
		var faza: float = sin(.158*f+3.72*i)
		var kon: Vector2 = knot.lerp(czubek,.61+.15*i)+Vector2(11,(-41+33*i+17*faza)*t)
		var gr: float = 33+16*i+23*dreszcz
		var a: Vector2 = knot+Vector2(34,-71+47*i)
		var b: Vector2 = kon+Vector2(-39,-17+42*faza)
		_popielec(knot,a,b,kon,gr*1.9,s*t*.59,ton("7c423d"),ton("ffc984"),91+i)
		_plomyk(knot,kon,gr,s*(.32+.25*dreszcz),18+i,ton("813532"),cieplo,rdzen)
	_plomyk(knot,czubek+Vector2(42*drga,4*ruch),43+26*t+28*drga,s*.96,31,ton("9b443a"),cieplo,rdzen)
	for i in range(12):
		var z: float = fposmod(f*(.023+.015*r(83+i))+r(77+i),1.)
		var pos: Vector2 = knot.lerp(czubek,z)+Vector2(18*z,-31-87*r(34+i))*sin(PI*z)
		var dl: float = (6+16*r(234+i))*t*sin(z*PI)
		var at: Vector2 = pos+Vector2(dl,-dl*(.27+.54*r(101+i)))
		impasto(_wygiecie(pos,pos+Vector2(4,2),at-Vector2(5,-3),at,1.,6),dl*.29,ton("90422f",al),Color(cieplo,al),Color(rdzen,al),211+i,1.32)


func domaluj() -> void:
	if f<=g1-20. or f>=287.:
		return
	if nr==1 and ma_augment("ostatnie_slowo"):
		_ostatnie_slowo(clampi(int(wariant.get("stany",1)),0,4))
	if nr==2 and ma_augment("kondukt_widm"):
		_kondukt_widm()
	if nr==3 and ma_augment("kruki_do_pary"):
		_drugi_kruk()
	if nr==4 and ma_augment("cien_za_cien") and bool(wariant.get("wiezy",true)):
		_cien_za_cien()
	if nr==5 and ma_augment("latarnia_z_kosci"):
		_kosc(bool(wariant.get("egzekucja",false)))
	if ma_augment("zaduszny_ogien") and (int(wariant.get("trafienia",1))>0 or wariant.get("przeskok",false)):
		_zaduszny()


func _inna_stopa(klucz: String) -> Vector2:
	var cel: Vector2 = miejsce(wariant.get(klucz,null),Vector2.INF)
	if cel.is_finite():
		return cel
	var inni: PackedVector2Array = sasiedzi(false)
	for stopa in inni:
		if stopa.distance_to(T)>1.:
			return stopa
	return T


# Ostatnie słowo. W każdej ciemnej fałdzie osiada jeden stan.
# Węzeł zaciska się pod szczęką i gasnie w kierunku niedokończonego szeptu.
func _ostatnie_slowo(ile: int) -> void:
	if ile==0:
		return
	var usta: Vector2 = B("oko")+Vector2(-13,31)
	var szyja: Vector2 = B("glowa").lerp(B("piers"),.58)+Vector2(4,8)
	var przyrost: float = ile*.25
	var szarp: float = .57*puls(h1,4.7)+.77*puls(h2+1,4.1)+puls(h3,5.)
	var mrok: float = w(g2-14,wyrzut,h3+25,281)
	var urywa: float = e(h3-3,h3+13)
	var skurcz: float = e(h1-17,h3)
	var cien: Color = ton("130f20")
	if not przod:
		blask(szyja,133+149*przyrost,118+97*przyrost,Color(cien,mrok*(.41+.56*przyrost)))
		blask(usta,109+112*przyrost,97+95*przyrost,ton("b4a1ed",szarp*przyrost*.94))
		for j in range(ile):
			var t: float = e(g2-5+j*7.,wyrzut+4*j)
			var od: Vector2 = B("dlon").lerp(B("piers"),.31*j)
			var gardlo: Vector2 = szyja+Vector2(12*j,-17+9*j)
			var ogon: Vector2 = od.lerp(gardlo,.79*skurcz)
			var kon: Vector2 = ogon.lerp(gardlo,t)+Vector2(85+28*j,-126+46*j)*t
			var a: Vector2 = ogon+Vector2(-63+41*j,-94+19*j)
			var b: Vector2 = szyja+Vector2(12+72*j,112*sin(j+f*.092))
			_popielec(ogon,a,b,kon,136+25*j,mrok*t*.79,cien,ton("695676"),223+j,81)
		return
	var glod: float = mrok*(.29+.54*przyrost)
	blask(szyja,104+54*przyrost,65+32*przyrost,Color(cien,glod),-.38)
	for j in range(ile):
		var zaciska: float = e(wyrzut-18+5*j,h1+7*j)
		var luz: float = 1.-zaciska+.24*(1.-szarp)
		var kat: float = -.49+.27*j
		var bok: Vector2 = Vector2.RIGHT.rotated(kat)
		var pod: Vector2 = szyja + Vector2(6,-14+12*j)
		var od: Vector2 = pod-bok*(51+23*luz)+Vector2(-31,32)*urywa
		var kon: Vector2 = pod+bok*(63+18*luz)
		var a: Vector2 = od+Vector2(32,-51+11*j)*luz
		var b: Vector2 = kon-Vector2(41,-46+9*j)
		var al: float = zaciska*mrok*(.68-.31*urywa)
		_popielec(od,a,b,kon,66-6*j,al,cien,ton("54496c"),279+j,87)
		var ciecie: PackedVector2Array = _wygiecie(od,a,pod-Vector2(11,7),pod,1.,14)
		impasto(ciecie,7+2*j,ton("171328",al),ton("564c7a",al),ton("c1c2ef",al*(.37+.57*szarp)),371+j,.89)
	var ulga: float = szarp*(.14+.43*przyrost)*moc
	blask(szyja,71+89*przyrost,47+52*przyrost,ton("cbcbff",ulga))
	blask(usta,43+27*przyrost,33,ton("ffdeba",ulga*.61))
	for j in range(ile+1):
		var q: float = u(h3-3+j,h3+17+5*j)
		if q<=0. or q>=1.:
			continue
		var p: Vector2 = usta+Vector2(-q*(67+42*j),-39*q-45*sin(PI*q+j*.51)*q)
		var kon: Vector2 = p+Vector2(-66+7*j,-33*sin(8.6*q+j))
		_popielec(p,p+Vector2(-13,-37),kon+Vector2(23,23),kon,34+12*j,sin(PI*q)*.81,ton("252035"),ton("918eb9"),327+j)


# Zaduszny ogień. Wosk wyrasta z tkaniny tam, gdzie została ostatnia rana.
# Przy śmierci przenosi się płomień, na poprzednim ciele zostaje sam knot.
func _zaduszny() -> void:
	var start: float = h1-2
	var przechodzi: bool = bool(wariant.get("przeskok",false))
	var nowy: Vector2 = _inna_stopa("cel_przeskoku") if przechodzi else T
	var drugi: bool = przechodzi and nowy.distance_to(T)>1.
	var pierwszy: Vector2 = B("piers").lerp(B("brzuch"),.36)+Vector2(-25,7)
	var kon: Vector2 = nowy+Vector2(-11,-226)
	var t: float = e(h3+2,h3+32) if drugi else 0.
	var przybywa: float = e(start,h1+12)
	var zanik: float = e(287,274)
	var gasnie: float = e(h3+4,h3+19) if przechodzi and not drugi else 0.
	var sila: float = zanik*przybywa*(1.-gasnie)
	if sila<.004:
		return
	var glebokosc: float = absf(kon.x-pierwszy.x)
	var grzbiet: float = clampf(glebokosc*.37,83.,181.)
	var ramie: Vector2 = Vector2(0,-grzbiet)
	var a: Vector2 = pierwszy.lerp(kon,.31)+ramie
	var b: Vector2 = pierwszy.lerp(kon,.72)+ramie*1.35
	var p: Vector2 = pierwszy.bezier_interpolate(a,b,kon,t)
	var bije: float = .63*puls(h1+3,4.)+.85*puls(h2,5.)+puls(h3,6.)
	if drugi:
		bije += puls(h3+32,5.)
	var wyskok: float = sin(t*PI)
	var trzepot: float = sin(f*.258)+.39*sin(f*.419-1.)
	var gr: float = 29.+10.*bije+6.*wyskok
	var obr: Vector2 = Vector2(8*trzepot+(pierwszy.x-kon.x)*.23*wyskok,-74-52*bije-23*wyskok-9*trzepot)
	var blady: Color = Color(.39,.87,2.4)
	var biel: Color = Color(.95,1.43,2.7)
	var cien: Color = ton("19385a")
	if not przod:
		blask(p,221+35*bije,214+41*bije,ton("589cdc",sila*(.54+.33*bije)))
		_wilgoc(p.x,178+43*bije,"2c4363","b2eafa",sila*.78)
		return
	var osiada: float = e(h1+1,h2+2)
	var zrodlo: Vector2 = A("rekwizyt")+Vector2(0,6)
	var przenosi: float = w(h1-2,h1+6,h1+11,h2+6)
	if przenosi>.008:
		var pale: Vector2 = zrodlo.lerp(pierwszy,.39+.54*osiada)+Vector2(0,-153*sin(PI*osiada))
		_popielec(pierwszy,pierwszy-Vector2(77,81),pale+Vector2(73,76),pale,59,przenosi*.65,cien,ton("b2d8ec"),134)
	var zgasly: float = e(h3+18,h3+3) if drugi else 1.
	for j in range(2 if drugi else 1):
		var styk: Vector2 = pierwszy if j==0 else kon
		var wosk: float = sila*(zgasly if j==0 else e(h3+25,h3+32))
		if wosk<.01:
			continue
		blask(styk+Vector2(6,23),49,34,ton("151327",wosk*.93),.22)
		var podloze: Vector2 = styk+Vector2(0,36)
		var kapie: Vector2 = podloze+Vector2(8,21+26*osiada)
		impasto(_wygiecie(styk,styk+Vector2(26,27),podloze-Vector2(3,14),kapie),11,ton("252236",wosk),ton("3a6084",wosk),ton("99c8dd",wosk),889,1.31)
		# Dolna połowa kwatery to spływający wosk, bez źródła światła.
		var prost: Rect2 = _wycinki[29]
		var wycinek: Rect2 = Rect2(prost.position+prost.size*Vector2(.092,.455),prost.size*Vector2(.547,.54))
		draw_texture_rect_region(_paleta[2],Rect2(styk-Vector2(36,5),Vector2(74,54)),wycinek,Color(.33,.51,1.14,wosk))
	if wyskok>.005:
		for j in range(3):
			var od: float = maxf(0.,t-.37-.079*j)
			var wyjscie: Vector2 = pierwszy.bezier_interpolate(a,b,kon,od)
			var sr: Vector2 = pierwszy.bezier_interpolate(a,b,kon,lerpf(od,t,.44))
			_popielec(wyjscie,sr-Vector2(0,51-22*j),sr+Vector2(0,16*j),p,82-14*j,.71*wyskok,cien,ton("b2e0fa"),531+j)
	var czub: Vector2 = p+obr
	blask(p-Vector2(0,19),84+25*bije,101+23*bije,ton("4294d9",sila*.55))
	blask(p+Vector2(1,27),57,32,ton("759ccd",sila*.24))
	_plomyk(p+Vector2(2,1),czub,gr*1.38,sila*.86,392,cien,blady,biel)
	_plomyk(p,czub.lerp(p,.37)+Vector2(-13+4*trzepot,-7),gr*.89,sila,399,ton("536dab"),ton("8bcdfc"),biel)
	for j in range(4):
		var q: float = fposmod(f*(.023+.005*r(514+j))+r(171+j),1.)
		var pos: Vector2 = p.lerp(czub,q)+Vector2((17+8*j)*sin(2.4*j+q*7.9),-64*q*q)
		var zimny: Color = ton("afe6ff",sila*sin(q*PI)*.69)
		_plomyk(pos,pos+Vector2(7*trzepot,-15-9*r(87+j)),8.,zimny.a,714+j,cien,blady,zimny)


# Kondukt widm. Chodzą po stronie patrzącego. Gdy spływa kaptur,
# jego brzegi nie dochodzą do ziemi, zostają nad ramionami żywego.
func _kondukt_widm() -> void:
	var druzyna: PackedVector2Array = sasiedzi(true)
	if wariant.has("druzyna"):
		druzyna.clear()
		for xy in wariant.druzyna:
			var stopy: Vector2 = miejsce(xy,Vector2.INF)
			if stopy.is_finite() and stopy.distance_to(S)>24.:druzyna.append(stopy)
	var lampa: Vector2 = A("rekwizyt")
	var odejscie: float = e(h3+16,284)
	for i in range(druzyna.size()):
		var cel: Vector2 = druzyna[i]
		var strona: float = 1. if cel.x>S.x else -1.
		var at: float = h1 if i%3==0 else (h2 if i%3==1 else h3)
		var czas: float = g1+11+i*14
		var wezwanie: float = e(czas,chwyt+8*i)
		var marsz: float = e(czas+6,at-2)
		var tarcza: float = w(wyrzut-18+11*i,at+3,259+i*3,286)
		var glos: float = puls(h1,6.)+.73*puls(h2+1,6.)+.92*puls(h3+1,6.)
		var napor: float = puls(at+1,6.)
		var traci: float = e(at+1,at+31)
		var zanik: float = w(czas,czas+24,at+5,at+37)
		var skos: float = sin(f*.074+2.17*i)
		var krok: Vector2 = cel+Vector2(strona*(32+51*traci),-6+5*skos)
		var od: Vector2 = S+Vector2(-56+49*i,-3)
		var p: Vector2 = od.lerp(krok,marsz)
		p.y -= sin(marsz*PI)*(13+27*i)
		var czub: Vector2 = cel+Vector2(18*skos+17*strona,-379-12*strona+36*odejscie+21*napor)
		var zaslona: Color = ton("a9b5ff")
		var cien: Color = ton("33304c")
		if not przod:
			blask(czub+Vector2(0,84),204,259,Color(zaslona,tarcza*(.29+.17*glos)))
			blask(p,159,61,ton("191426",zanik*.84))
			_wilgoc(cel.x,151,"47496f","c5c6eb",tarcza*.64)
			var tkanina: Vector2 = lampa.lerp(czub,marsz)
			_popielec(lampa,lampa+Vector2(117*strona,71),tkanina+Vector2(61*strona,-111),tkanina,123,zanik*.7,cien,zaslona,i+55)
			continue
		var wys: float = (294+41*r(67+i))*(.58+.42*wezwanie)
		_zalobnik(i%3,p,wys,zanik*.88,wezwanie,napor,traci,.34*napor,true)
		if tarcza<.009:
			continue
		blask(czub,147,113,Color(zaslona,tarcza*.39))
		var nasada: Vector2 = p-Vector2(0,wys*.91)
		var bark: Vector2 = nasada.lerp(czub,e(wyrzut-9+5*i,at+11))
		var lewe: Vector2 = bark+Vector2(-117-17*glos-14*strona,89+19*skos-27*strona)
		var prawe: Vector2 = bark+Vector2(109+23*glos-18*strona,79-17*skos+21*strona)
		_popielec(lewe,bark+Vector2(-75+23*strona,-57),bark+Vector2(58,-51-11*strona),prawe,147,tarcza*.82,ton("676495"),Color(.94,1.05,1.59),183+i)
		for j in range(2):
			var bok: float = -1. if j==0 else 1.
			var fald: Vector2 = cel+Vector2((103-32*odejscie)*bok-22*strona*skos,-126+29*j+23*skos-22*strona*bok)
			var kaptur: Vector2 = bark+Vector2(29*bok,1)
			var a: Vector2 = kaptur+Vector2(bok*(71+23*glos),9)
			var b: Vector2 = fald+Vector2(bok*(89+19*skos),-94-17*j)
			_popielec(kaptur,a,b,fald,bok*(122+31*j),.65*tarcza,cien,Color(.96,.91,1.58),220+3*i+j,81)
			var spod: PackedVector2Array = _wygiecie(kaptur,a,b,fald,.71+.12*skos,23)
			impasto(spod,13+17*glos,Color(cien,.35*tarcza),Color(zaslona,.49*tarcza),ton("f0defd",tarcza*.78),174+7*i+j,1.77)
			blask(fald,87,71,Color(zaslona,tarcza*.37))


# Kruki do pary. Z ciemnej strony pierwszego skrzydła wychodzi jeden ptak.
# Trzykrotnie odskakuje od drugiego ciała. Zostawia za sobą wyrwane lotki.
func _drugi_kruk() -> void:
	var cel: Vector2 = _inna_stopa("najslabszy")
	if cel.distance_to(T)<1.:
		return
	var zew: float = w(wyrzut-12,wyrzut+8,h3+25,h3+52)
	if zew<.004:
		return
	var wierzcholek: Vector2 = S+Vector2(233,-492)
	var piers: Vector2 = B("piers")+Vector2(-103,-53)
	var strona: float = 1. if cel.x>T.x else -1.
	var pocz: Vector2 = tor(0,.12,wierzcholek,piers)+Vector2(-97,-18)
	var a: Vector2 = cel+Vector2(-51,-282)
	var b: Vector2 = cel+Vector2(16,-209)
	var c: Vector2 = cel+Vector2(-22,-169)
	var lot: float = u(wyrzut+4,h1+4)
	var mija: float = u(h1+4,h2+4)
	var wraca: float = u(h2+4,h3+4)
	var odchodzi: float = u(h3+4,h3+53)
	var miejsce: Vector2 = pocz.bezier_interpolate(pocz+Vector2(81,-139),a+Vector2(-119*strona,-114),a,lot)
	var kier: float = -.56+.97*lot
	if mija>0.:
		miejsce = a.bezier_interpolate(a+Vector2(-143,-156),b+Vector2(-117,61),b,mija)
		kier = .41-1.11*sin(PI*mija)+.21*mija
	if wraca>0.:
		miejsce = b.bezier_interpolate(b+Vector2(-73,-21),c+Vector2(-209,-119),c,wraca)
		kier = .62-.98*sin(PI*wraca)-.36*wraca
	if odchodzi>0.:
		miejsce += Vector2(-147*sin(odchodzi*PI)+386*odchodzi*odchodzi,-462*odchodzi)
		kier = .26-1.43*smoothstep(.0,.32,odchodzi)+.44*odchodzi
	var faza: float = .327*f+.82-.49*lot
	var zryw: float = puls(h1+5,4.)+puls(h2+5,4.)+puls(h3+5,4.)
	var wys: float = 164.*zew*(.64+.43*lot)
	var pol: Vector2 = miejsce-Vector2(.44,.07).rotated(kier)*wys
	if not przod:
		blask(pol,161,137,ton("42405f",zew*.72),kier)
		var cien: Vector2 = Vector2(pol.x+13,cel.y+4)
		olej(5,cien,Vector2(wys*1.41,-wys*.29),.058,zew*.64,Vector2(.47,.53),ton("151320"))
		_wilgoc(cel.x,162,"403d59","aaa0bf",zew*(.38+.33*zryw))
		return
	var poryw: float = w(wyrzut-14,wyrzut-3,wyrzut+8,h1+1)
	var wytraca: Vector2 = pocz+Vector2(-113,91)
	_popielec(wytraca,pocz+Vector2(-104,-71),pol+Vector2(-68,104),pol,149,poryw*.71,ton("222037"),ton("7275a1"),275)
	olej(6,pocz,Vector2(94,149),-.73+.82*lot,poryw,Vector2(.61,.39),ton("807694"))
	_kruk(miejsce,wys,kier,faza,zryw,zew,true)
	for j in range(3):
		var hit: Vector2 = a if j==0 else (b if j==1 else c)
		var at: float = 4+(h1 if j==0 else (h2 if j==1 else h3))
		var szczypie: float = puls(at+1,4.7)
		blask(hit,117,95,ton("9394c7",szczypie*.85))
		blask(hit-Vector2(21,3),53,41,ton("f6c58d",szczypie*.66))
		for i in range(5):
			var k: int = 117*j+i
			var q: float = u(at-2+2*r(31+k),at+43+14*r(86+k))
			if q<=0. or q>=1.:
				continue
			var wychyl: float = sin(PI*q)
			var wektor: Vector2 = Vector2((-147+291*r(k))*q+31*wychyl*sin(8*q+k),393*q*q-172*q*r(k+11))
			var s: Vector2 = hit+wektor
			s.y = minf(cel.y-7+14*r(k+18),s.y)
			var dl: float = 21+46*r(61+k)
			olej(6,s,Vector2(dl*(.52+.34*sin(7.*q+k)),dl),k+q*4.37,wychyl,Vector2(.39,.66),ton("9893c6"))


# Cień za cień. Cztery kostki i dwa dłuższe palce zamykają się kolejno.
# Ruch zamiera na trzecim kontakcie nawet wtedy, gdy ciało jeszcze się cofa.
func _imadlo(p: Vector2, wys: float, kat: float, sila: float, zacisk: float, bok: float, cios: float, chwila: float) -> void:
	if sila<.004 or not _wycinki.has(85):
		return
	var papier: Texture2D = _paleta[8]
	var motyw: Rect2 = _wycinki[85]
	var roz: Vector2 = papier.get_size()
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var kol := PackedColorArray()
	for i in range(23):
		var x: float = i/22.
		var dlugi: float = exp(-pow((x-.338)*9.1,2.0))
		var kostka: float = .49+.11*sin(7.*x+.48)
		for j in range(23):
			var y: float = j/22.
			var st: Vector2 = Vector2(x,y)
			var g: float = smoothstep(.34,.85,y)
			var palec: float = smoothstep(kostka,.94,y)
			var poslizg: float = sin(chwila*.121+4.3*x+6.*y)
			var kciuk: float = 1.-smoothstep(.18,.31,x)
			var z: Vector2 = st-Vector2(.37,.63)
			z.x += g*(.061+.11*kciuk)*zacisk+.024*poslizg*(1.-zacisk)
			z.y += dlugi*g*.039*zacisk-palec*(.144-.054*dlugi)*zacisk
			z.x *= bok
			var szczyt: float = exp(-pow((y-kostka-.07*poslizg)*7.41,2.))
			var cien: Color = Color(.27,.26,.49)
			var farba: Color = cien.lerp(Color(.88,.77,1.37),.19+.44*szczyt+.32*szczyt*cios+.15*dlugi)
			xy.append(p+(z*wys).rotated(kat))
			kol.append(Color(farba,sila))
			uv.append((motyw.position+st*motyw.size)/roz)
	_trasa(xy,uv,kol,23,23,papier)


func _cien_za_cien() -> void:
	var korzen: Vector2 = T+Vector2(-404,-21)
	var skurcz: float = e(h1-7,h2+4)
	var lapie: float = e(h2-5,h3)
	var sila: float = w(wyrzut-18,h1+7,263,286)
	var napor: float = puls(h1,5)+puls(h2+1,4.7)+puls(h3,4.)
	var obrys: Color = ton("a47ac5")
	var mrok: Color = ton("161224")
	var zegar: float = minf(f,h3)
	if not przod:
		blask(korzen+Vector2(79,-27),323,142,ton("251b36",sila*.89))
		blask(B("brzuch"),267,227,ton("3a2a57",skurcz*sila*.84))
		_wilgoc(korzen.x+126,334,"211528","966f9f",sila*.83)
		return
	var reka: Vector2 = A("druga")
	blask(reka,74,63,ton("715580",sila*(.54+.34*napor)))
	var od: Vector2 = korzen+Vector2(-27,4)
	var pasmo: Vector2 = korzen.lerp(T+Vector2(-15,-4),skurcz)
	var stopy: Vector2 = B("stopa").lerp(T,.46)
	var nadgarstek: Vector2 = B("dlon").lerp(B("piers"),.16)
	_popielec(od,korzen+Vector2(71,61),pasmo+Vector2(-53,-72),pasmo,116,sila*.81,mrok,ton("38223e"),56,87)
	for j in range(3):
		var at: float = h1 if j==0 else (h2 if j==1 else h3)
		var cel: Vector2 = korzen+Vector2(77,-5)
		if j==1:
			cel = stopy.lerp(T+Vector2(-58,-12),lapie)+Vector2(-32,-12)
		elif j==2:
			cel = nadgarstek.lerp(T+Vector2(-131,-219),.62*lapie)+Vector2(-60,8)
		var bok: float = -1. if j==0 else 1.
		var wyrasta: float = e(at-28,at+1)
		var zakleszcza: float = e(at-8,at+2)
		var wym: float = 164. if j==2 else 188+21*j
		var szarpie: float = puls(at+1,5.)
		var wysuwa: Vector2 = cel+Vector2(-121 if j==2 else bok*119,94 if j==2 else -41-76*j)*(1.-wyrasta)
		var wznos: Vector2 = wysuwa-Vector2(0,17 if j==2 else 83-54*zakleszcza)
		var kat: float = (-1.51+.45*zakleszcza) if j==2 else -bok*(.73-.51*zakleszcza)
		var widac: float = sila*smoothstep(.01,.53,wyrasta)
		if widac<.004:
			continue
		var nasada: Vector2 = wznos+Vector2(bok*.26,-.43).rotated(kat)*wym
		var podstawa: Vector2 = korzen+Vector2(112*j,5)
		var a: Vector2 = podstawa+Vector2(-61,-106-16*j)
		var b: Vector2 = nasada+Vector2(113*bok,-87+63*zakleszcza)
		_popielec(podstawa,a,b,nasada,-148*bok,widac*.91,mrok,ton("47335f"),73+j,87)
		blask(cel,99,44,Color(mrok,widac*.92),kat*.36)
		_imadlo(wznos,wym,kat,widac,zakleszcza,bok,szarpie,zegar)
		blask(cel,97,51,Color(obrys,.63*szarpie*moc))
		for i in range(4):
			var q: float = u(at-2+i*.64,at+11+i*2)
			if q<=0. or q>=1.:
				continue
			var kon: Vector2 = cel+Vector2((i-1.6)*73,-49-33*r(41+j*5+i))*q
			_popielec(cel,cel-Vector2(22,38),kon+Vector2(21,9),kon,34+9*i,sin(PI*q)*.69,mrok,obrys,128+j+i)
	blask(korzen,119,49,ton("36244c",lapie*sila*.78))


# Latarnia z kości. Ostatnie włókna są wyrywane z mostka dopiero po
# rozstrzygnięciu egzekucji. Wcześniej na szkle biegnie tylko chłodny blik.
func _kosc(egzekucja: bool) -> void:
	var p: Vector2 = A("rekwizyt")+Vector2(1,8)
	var piers: Vector2 = B("piers")+Vector2(-26,-3)
	var zew: float = w(g2-16,wyrzut,h3+1,h3+16)
	var szkl: float = .4*puls(g2,7)+.77*puls(chwyt,7)+puls(h2,7)
	var blady: Color = ton("adcafb")
	if przod and zew>.006:
		blask(p,79,98,Color(blady,zew*(.21+.34*szkl)))
		var odbicie: PackedVector2Array = _wygiecie(p+Vector2(17,17),p+Vector2(19,5),p+Vector2(14,-12),p+Vector2(17,-26))
		impasto(odbicie,5.1,ton("25334d",zew),Color(blady,.77*zew),ton("fff8e4",zew),458,2.7)
	if not egzekucja:
		return
	var ogien: float = w(h3-6,h3+6,h3+31,284)
	if ogien<.004:
		return
	var q: float = e(h3-1,h3+22)
	var plonie: float = puls(h3+2,7.)+puls(h3+21,5.)
	var wyrwa: float = w(h3-4,h3+2,h3+16,h3+32)
	var od: Vector2 = piers+Vector2(-13,-9)
	var a: Vector2 = od+Vector2(-154,-246)
	var b: Vector2 = p+Vector2(108,43)
	var dusza: Vector2 = od.bezier_interpolate(a,b,p,q)
	var wys: float = sin(q*PI)
	var czub: Vector2 = p+Vector2(29+11*sin(f*.22),-84-49*plonie)
	var zgaslo: float = e(h3+1,h3+18)*e(287,272)
	if not przod:
		blask(dusza,251,217,ton("c1d9ff",wyrwa*.44))
		blask(p,291,233,ton("b4caeb",ogien*(.34+.16*plonie)))
		blask(piers,279,292,ton("151422",zgaslo))
		_wilgoc(p.x,298,"686885","e4ebff",ogien*.81)
		return
	var cien: Color = ton("433e5b")
	var biel: Color = Color(1.37,1.54,2.31)
	blask(piers,158,231,ton("0f0d18",zgaslo*.91))
	blask(B("oko"),78,53,ton("0a0a13",zgaslo*.87))
	blask(B("dlon"),75,79,ton("18141d",zgaslo*.73))
	for j in range(3):
		var ogon: float = e(h3+5+j*3,h3+22+j*4)
		var pozostaje: Vector2 = od.bezier_interpolate(a,b,p,ogon)
		var skos: float = sin(f*.127+j*2.7)
		var unies: Vector2 = Vector2(17*skos,-73+55*j)*wys
		var s: Vector2 = pozostaje.lerp(dusza,.29)+unies
		var t: Vector2 = pozostaje.lerp(dusza,.76)+Vector2(7,-91*skos)*wys
		var ucieklo: float = w(h3-1,h3+9,h3+21,h3+32+j*2)
		_popielec(pozostaje,s,t,dusza,138-23*j,.84*ucieklo,ton("8794ac"),biel,91+j)
		if j==1 and pozostaje.distance_to(dusza)>4.:
			var nic: PackedVector2Array = _wygiecie(pozostaje,s,t,dusza,1.,27)
			impasto(nic,19+17*wys,Color(cien,.61*ucieklo),Color(blady,.85*ucieklo),Color(biel,.96*ucieklo),39,1.4)
	if wys>.01:
		_oblicze(dusza,169*sqrt(wys),.31*sin(6.76*q),wys*.91,q*.83,.0)
		blask(dusza,99,94,ton("e2f5ff",wys*.71))
	_plomyk(p,czub,68+21*plonie,ogien,513,cien,blady,biel)
	_plomyk(p,czub.lerp(p,.37)-Vector2(13,0),43,ogien,314,blady,ton("e1ecfd"),biel)
	blask(p,93,106,ton("d8dfe9",ogien*(.36+.19*plonie)))
	# Trzy odłamki zimnego światła oddane Guślarzowi wraz ze skupieniem.
	for j in range(3):
		var t: float = u(h3+17+3*j,h3+37+6*j)
		if t<=0. or t>=1.:
			continue
		var kon: Vector2 = A("piers")+Vector2(11,-19+21*j)
		var lot: Vector2 = p.bezier_interpolate(p+Vector2(39,-117+71*j),kon+Vector2(96,-68+31*j),kon,t)
		var sila: float = sin(PI*t)
		_plomyk(lot,lot+Vector2(41,-37+24*j),19.,sila,733+j,cien,blady,biel)
		blask(lot,54,39,Color(blady,sila*.71))
