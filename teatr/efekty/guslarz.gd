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


func _wygiecie(a: Vector2, c: Vector2, b: Vector2, kon: Vector2, q: float = 1.0, n: int = 17) -> PackedVector2Array:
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
	var gesto: int = 9
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	for j in range(gesto + 1):
		var t: float = j / float(gesto)
		var v: float = 0.468 * (1 - t)
		for i in range(gesto + 1):
			var s: float = i / float(gesto)
			var g: float = 0.23 + 0.753 * s
			var os: float = g - 0.36 - 0.48 * t
			var wierzch: Vector2 = p + Vector2(os * 49 + 3 * z * t, -t * (26 + z * 3.2))
			wierzch += wiatr * (t * 0.38 + t * t * 0.62)
			wierzch.x += t * 4.7 * sin(7 * t - f * 0.23)
			xy.append(wierzch)
			uv.append((motyw.position + motyw.size * Vector2(g, v)) / kartka.get_size())
			kol.append(Color(1.0, 0.96, 0.9, minf(1, zar * 1.25) * smoothstep(0.0, 0.19, t + 0.06)))
	_trasa(xy, uv, kol, gesto + 1, gesto + 1, kartka)


func _popiol(p: Vector2, roz: float, kat: float, al: float, s: String = "c4784a", b: String = "ffdda4") -> void:
	if al < 0.008 or roz < 0.13:
		return
	plama(p, roz, 0.39 * roz, ton(s, al), kat)
	plama(p + Vector2(-0.15, -0.07) * roz, 0.64 * roz, 0.23 * roz, ton(b, al), kat - 0.09)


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
	olej_po_linii(2, lin, wys, al * 0.84, true, barwa)
	blask(p, absf(dl) * 0.69, absf(wys) * 0.63, Color(barwa, al * 0.26), kat)
	for j in range(3):
		var sk: float = sin(f * 0.029 + idx * 7 + j * 2.77)
		var s: Vector2 = sr + n * (0.46 * sk)
		var zg: PackedVector2Array = _wygiecie(s - os * 0.43, s - os * 0.26 - n * sk * 0.63, s + n * 0.56 * sk, s + os * 0.5, 1.0, 12)
		impasto(zg, absf(wys) * (0.26 + 0.18 * r(idx + j)), ton("181625", al * 0.21), Color(barwa, al * 0.24), ton("fddcaa", al * 0.15), j + idx, 1.6)


# 01. Ostatni dźwięk. Na palcach Zmory zaczyna wić się ćma. Pierwszy ton
# spycha przędzę, drugi strąca owada, ostatni łamie resztkę oddechu.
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
	var dzwon: Vector2 = A("druga") + Vector2(2, 28)
	var palce: Vector2 = B("dlon")
	var tonacja: float = puls(wyrzut, 6) + 0.89 * puls(wyrzut + 18, 5) + 0.68 * puls(wyrzut + 36, 5)
	var ciezar: float = w(g1 - 20, chwyt, h2 + 2, h3 + 23)
	var wydech: float = w(g2 - 9, wyrzut - 6, h2, h3 + 39)
	_latarnia(0.89 * ciezar, Vector2(38 * wydech, 19 * wydech - 7 * tonacja))
	_inkantacja()
	var od: Vector2 = dzwon.lerp(lampa + Vector2(135, -38), e(g2 - 3, wyrzut + 7))
	var z: float = e(g2, wyrzut)
	var obrot: float = -0.44 + 0.36 * sin(0.097 * f) - 0.89 * z + 0.17 * tonacja
	if not przod:
		# Metal odbija się w zadymionym powietrzu z opóźnieniem wobec małego dzwonka przy pasie.
		_opona(od + Vector2(-76, -6), 371, 169, -0.24, wydech * 0.79, ton("a49692"), 6)
		olej(1, od, Vector2(85 + 107 * z, 94 + 112 * z), obrot, 0.81 * wydech, Vector2(0.44, 0.54), ton("dabfca"))
		blask(od + Vector2(31, 16), 198, 155, ton("d88744", wydech * 0.47 + 0.31 * tonacja))
	else:
		blask(dzwon, 101, 79, ton("eea759", 0.27 * ciezar + 0.61 * tonacja))
		blask(dzwon + Vector2(1, 8), 34, 17, ton("ffe8a6", 0.82 * tonacja))
		var pocz: float = e(g1 - 12, chwyt)
		var wir: PackedVector2Array = _wygiecie(dzwon, dzwon + Vector2(113, 48), lampa + Vector2(-54, 64), lampa + Vector2(31, 17), pocz)
		olej_po_linii(2, wir, 88, 0.54 * ciezar, true, ton("af9380"))
		var skra: Vector2 = od + Vector2(-89, -6).rotated(obrot + 1.28)
		var dym: PackedVector2Array = _wygiecie(lampa, lampa + Vector2(53, 12), skra + Vector2(-56, -63), skra + Vector2(27, 8))
		olej_po_linii(2, dym, 71, 0.81 * wydech, true, ton("dc997a"))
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
		olej_po_linii(2, smuga, (137 + 71 * q) * (1 if j == 1 else -1), 0.81 * zycie, true, ton("d8c5ac"))
		var aa: Vector2 = gorny.lerp(p, 0.46)
		var bb: Vector2 = dolny.lerp(p, 0.29)
		var blacha: PackedVector2Array = _wygiecie(aa, c + Vector2(72 * odbicie, -22), b - Vector2(0, 12), bb)
		impasto(blacha, 23 + 26 * odbicie, ton("432533", 0.43 * zycie), ton("c3743f", 0.78 * zycie), ton("ffe5a0", 0.96 * zycie), 427 + 3 * j, 1.83)
		blask(p, 113, 126, ton("efbc67", zycie * (0.41 + 0.33 * odbicie) * moc))
		for k in range(29):
			var t: float = r(163 * j + k * 7)
			var m: Vector2 = gorny.bezier_interpolate(c, b, dolny, t)
			var s: float = r(619 + k)
			m += Vector2(-143 * s + 36 * sin(f * 0.11 + 7.3 * k), 63 * (s - 0.47))
			_popiol(m, (2.1 + 6.1 * s) * q, 2.97 * t - 0.1 * j, zycie)
	# Po wybrzmieniu nie utrzymujemy jasnego źródła, zostaje pył metalu.
	if przod:
		for i in range(39):
			var t: float = u(h2 - 3 + r(413 + i) * 29, 237 + r(i + 72) * 48)
			var p: Vector2 = palce + Vector2(-61 - 351 * r(91 + i) + 38 * sin(i + t * 9.2), -91 + 147 * r(71 + i) + 351 * t * t)
			_popiol(p, 2.4 + 3.1 * r(75 + i), i + t * 4.12, sin(PI * t) * 0.77)


# 02. Pusty kondukt. Czoło pochodu osłania następnego żałobnika.
# Po trafieniu najpierw ustępuje bark, potem całun opada na kostki.
func _zalobnik(idx: int, baza: Vector2, wys: float, al: float, powstanie: float, cios: float, upadek: float, pchniecie: float) -> void:
	if wys < 2 or al < 0.008:
		return
	var tekst: Texture2D = _paleta[2]
	var motyw: Rect2 = _wycinki[23 if idx == 0 else 24]
	var krok: float = sin(f * 0.128 + 1.73 * idx)
	var zakos: float = sin(f * 0.071 + 2.71 * idx)
	var n: int = 15
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var barwa: Color = ton("acbfc8" if idx == 0 else ("78869e" if idx == 1 else "93adca"))
	var szer: float = wys * (0.78 if idx == 0 else (0.83 if idx == 1 else 0.96))
	var wygiecie: float = 1 - powstanie
	for j in range(n + 1):
		var y: float = j / float(n)
		var dy: float = (1 - y)
		for i in range(n + 1):
			var x: float = i / float(n)
			var bark: float = exp(-pow((y - 0.32 - 0.08 * x) * 4.12, 2))
			var nadgarstek: float = smoothstep(0.52, 0.78, x) * smoothstep(0.29, 0.54, y)
			var fala: float = sin(6.11 * y + x * 2.28 - 0.121 * f + idx)
			var krok2: float = krok * 0.042 * (1 - x) * y
			var kat: float = (0.12 * zakos + 0.073 * krok - 0.09 * idx) * dy
			var p: Vector2 = Vector2((x - 0.5 + kat) * szer, -dy * wys)
			p.x += wys * (0.061 * y * fala - 0.31 * y * y * powstanie + 0.3 * wygiecie * dy)
			p.x -= (34 * dy + 36 * bark) * cios + 73 * upadek * y
			p.x += pchniecie * (56 * dy + 28 * bark + 64 * nadgarstek)
			p.y += wys * (0.025 * fala + krok2 + 0.56 * wygiecie * dy)
			p.y += (y - 0.27) * 17 * zakos + cios * 23 * bark
			p.y += (0.61 * wys * dy + (1 - x) * 37) * upadek
			p.y -= nadgarstek * pchniecie * (87 + 48 * x)
			xy.append(baza + p)
			uv.append((motyw.position + motyw.size * Vector2(x, y)) / tekst.get_size())
			var cieplo: float = 0.24 * (1 - x) + 0.93 * bark * cios * x
			var tonacja: Color = barwa.lerp(ton("ffbf84"), cieplo)
			tonacja *= 0.69 + 0.29 * dy + 0.13 * fala + 0.48 * cios * x * bark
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
		olej_po_linii(2, marsz, 177, 0.72 * w(g1 - 3, g2, wyrzut, h1 + 21), true, ton("aca4a5"))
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
			olej_po_linii(8, sl, 129 + 36 * atak, z * 0.93, true, ton("e9be8c"), 7)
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
			var lin: PackedVector2Array = _wygiecie(przegub, lokiec + Vector2(-37, 21), lokiec, palce + Vector2(-27, 21))
			olej_po_linii(2, lin, 101, 0.91 * uderz, true, ton("ceb48c"))
			olej(6, palce, Vector2(-113, 99), 0.72 - 0.28 * skok, 0.92 * uderz, Vector2(0.32, 0.41), ton("cfb893"), 8)
			blask(palce, 112, 93, ton("dbc6aa", 0.71 * uderz))


# 03. Krucza dziesięcina. Głowa i tors ptaka idą za dziobem. Skrzydło
# ugina się najpierw pod barkiem, później w nadgarstku i na końcach lotek.
func _kruk(dziob: Vector2, wys: float, kat: float, faza: float, zryw: float, al: float) -> void:
	if wys < 1 or al < 0.01:
		return
	var tekst: Texture2D = _paleta[2]
	var motyw: Rect2 = _wycinki[25]
	var xy: PackedVector2Array = PackedVector2Array()
	var uv: PackedVector2Array = PackedVector2Array()
	var kol: PackedColorArray = PackedColorArray()
	var wym: Vector2 = tekst.get_size()
	var n: int = 18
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
			ramie.y += 0.034 * sin(faza - 1.06) * smoothstep(0.68, 0.89, y)
			var pazury: float = smoothstep(0.67, 0.79, y) * smoothstep(0.29, 0.41, x)
			ramie += Vector2(0.16, -0.07) * pazury * zryw
			var punkt: Vector2 = dziob + ((ramie + bark - os) * wys).rotated(kat)
			var refleks: float = (0.19 + 0.24 * cos(faza - 2 * x) + 0.23 * zryw) * nasada
			var barwa: Color = Color(0.84 + refleks, 0.89 + 0.75 * refleks, 0.94 + 0.41 * refleks)
			barwa *= 0.95 - 0.18 * napor * czubek
			xy.append(punkt)
			uv.append((motyw.position + motyw.size * p) / wym)
			kol.append(Color(barwa, al))
	_trasa(xy, uv, kol, n + 1, n + 1, tekst)
	var oko: Vector2 = dziob + Vector2(-0.141, -0.039).rotated(kat) * wys
	blask(oko, 12, 9, ton("ffad54", al * (0.44 + 0.42 * zryw)))


func _oderwanie(p: Vector2, sr: Vector2, at: float, idx: int) -> void:
	var rana: float = w(at + 7, at + 19, 243 + idx * 5, 277 + idx * 3)
	var piecze: float = puls(at + 19, 5)
	var wyrwanie: float = e(at, at + 11)
	var dreszcz: float = puls(at + 2, 4)
	var plastry: float = w(g1 - 17 + idx * 12, g2 + 11 * idx, at + 1, at + 14)
	var os: Vector2 = Vector2(13 - 9 * idx, -11 + 12 * idx)
	# Mokra strona kory jest ciemniejsza. Po odejściu płata odsłania się rana.
	olej(6, sr + os, Vector2(42 + 16 * piecze, 67 + 13 * idx), -0.56 + 0.47 * idx, rana, Vector2(0.51, 0.5), ton("e8774b"), 5)
	blask(sr + os, 117, 89, ton("e45527", 0.67 * piecze * moc))
	blask(p, 127, 99, ton("dd9c47", 0.59 * dreszcz))
	if plastry > 0.01:
		var zer: Vector2 = p + Vector2(-91, -58) * wyrwanie
		var dl: float = 98 + 24 * r(412 + idx)
		var wiel: float = e(g1 - 16 + idx * 12, g2 + 13 * idx)
		var skos: float = -0.47 - 0.56 * idx - 0.91 * wyrwanie
		olej(3, p.lerp(sr, 0.33) + Vector2(-46, 26) * wyrwanie, Vector2(136, 176 - 23 * idx) * wiel, 0.89 - 0.42 * idx, plastry * 0.88, Vector2(0.5, 0.5), ton("847956"), 5)
		olej(6, zer, Vector2(dl, 1.24 * dl) * wiel, skos, plastry, Vector2(0.56, 0.47), ton("c4b585"), 5)
		for j in range(3):
			var kon: Vector2 = sr + Vector2(21, 28 * (j - 1))
			var fib: PackedVector2Array = _wygiecie(kon, kon + Vector2(-41, 38 + 13 * j) * (1 - wyrwanie), zer + Vector2(15, 23 * sin(f * 0.18 + j)), zer)
			var doba: float = dreszcz * plastry
			impasto(fib, 7.3 + j, ton("462718", doba), ton("c47534", doba), ton("ffd278", doba), j + 56, 2.24)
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
		var struga: PackedVector2Array = _wygiecie(sr, sr + Vector2(lewo * 55, -34 * z), kon + Vector2(-32 * lewo, 29 * z), kon, e(h1 + j, h1 + 10 + j * 2))
		impasto(struga, 27 + 22 * z, ton("41151b", al), ton("822021", al), ton("ff8753", al), 612 + j, 1.97)
	olej(7, p, Vector2(192, 87) * roz, -0.07, al, Vector2(0.49, 0.49), ton("683031"))
	olej(7, p - Vector2(0, 7), Vector2(175, 102) * roz, -0.08, al, Vector2(0.49, 0.49), ton("f7b984"))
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
	olej(7, p, wym, kat, ciel, Vector2(0.51, 0.49), ton("e9ab89"))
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
		var szata: PackedVector2Array = _wygiecie(pocz, pocz + Vector2(143, -111 + 123 * luz), reka + Vector2(-104, 19 + 176 * luz), reka)
		impasto(szata, 79 + 33 * luz, ton("0c0a12", pieczec), ton("251524", pieczec), ton("985345", 0.86 * pieczec), 5, 2.56)
		olej_po_linii(7, szata, 144 + 46 * luz, pieczec, true, ton("75404a"), 8)
		var kleszcze: PackedVector2Array = _wygiecie(miejsce - Vector2(19, 2), miejsce + Vector2(51, -14 * szarp), stopa - Vector2(24, 136 * szarp), stopa, wbicie)
		impasto(kleszcze, 58, ton("171016", pieczec), ton("301521", pieczec), ton("eb783e", pieczec), 3, 2.19)
		olej(6, reka, Vector2(-148 * zlap, 133 * zlap), -1.06, pieczec, Vector2(0.34, 0.48), ton("77414a"), 8)
		var kaptur: PackedVector2Array = _wygiecie(stopa - Vector2(15, -12), stopa + Vector2(145, -18), brzuch - Vector2(3, 17), brzuch, zlap)
		olej_po_linii(2, kaptur, 149, pieczec * 0.84, true, ton("663240"))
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
	var n: int = 16
	var z: float = sin(0.191 * f)
	for j in range(n + 1):
		var y: float = j / float(n)
		for i in range(n + 1):
			var x: float = i / float(n)
			var welon: float = 1 - smoothstep(0.12, 0.68, x)
			var szczeka: float = smoothstep(0.36, 0.82, y) * (1 - welon)
			var zew: float = 0.076 * sin(f * 0.16 + 6.93 * x + 3.74 * y)
			var dt: Vector2 = Vector2((0.71 - x) * (1.13 + 0.63 * skurcz), y - 0.39)
			dt.y *= 1.0 - 0.57 * skurcz
			dt.y += szczeka * (0.18 * z - 0.17 * skurcz) + welon * (zew + 0.26 * cos(f * 0.09 + 4.65 * x))
			dt.x += (0.08 + 0.14 * skurcz) * szczeka + welon * zew
			xy.append(p + (dt * wys).rotated(kat))
			uv.append((motyw.position + motyw.size * Vector2(x, y)) / tekst.get_size())
			var swiatlo: Color = Color(0.63, 0.92, 0.99).lerp(Color(1.0, 0.83, 0.66), cieplo)
			swiatlo *= 1.16 - welon * 0.23 + 0.06 * cos(4.8 * x + f * 0.089)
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
	olej_po_linii(2, oddech, 99 + 45 * ruch, al * 0.68, true, ton("f8ac61" if zycie else "7ca0a6"))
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
		impasto(zebro, 21 - g * 8 + 4 * skos, zimny, zolc, brzeg, 38 + i * 17, 1.92)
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
	_latarnia(0.83 * pierwszy + 1.16 * ogien, Vector2(17 * pierwszy - 23 * ogien, -13 * ogien - 53 * buch))
	if not przod:
		_wilgoc(T.x - 39, 246, "415564", "92b3aa", zimno)
		_wilgoc(duch.x, 216, "688285", "c0ccad", maska * 0.81)
		_wilgoc(S.x + 82, 317, "b56c32", "f9c362", ogien)
		blask(piers, 263, 232, ton("5e8093", 0.58 * osabienie + 0.24 * poryw))
		blask(duch, 289, 232, ton("78aca7", 0.76 * maska))
		blask(odbiorca, 263, 240, ton("df8f3f", 0.66 * leczenie))
		blask(lampa + Vector2(1, 21), 382, 367, ton("e8933c", 0.76 * ogien + 0.44 * buch))
		_opona(piers + Vector2(103, -13), -353, 223, -0.63, 0.62 * zimno, ton("78929c"), 11)
		_opona(duch + Vector2(21, 33), 381, -238, -0.2, 0.7 * maska, ton("83b4b3"), 12)
		# Po nagłym wdechu cień ostatniej fałdy oświetla także niskie poszycie.
		_opona(S + Vector2(137, -74), 441, 137, 0.12, 0.55 * ogien, ton("d9854d"), 13)
		return
	blask(lampa, 57, 78, ton("150f1b", 0.91 * w(g2, chwyt, h2 + 11, h3 + 6)))
	var p: Vector2 = lampa + Vector2(0, -11)
	var szczyt: Vector2 = p + Vector2(38 + 37 * sin(f * 0.073), -93 - 43 * e(chwyt - 22, wyrzut))
	var zw: PackedVector2Array = _wygiecie(p, p + Vector2(-13, -71), szczyt + Vector2(47, 42), szczyt, e(g2 - 7, chwyt + 8))
	olej_po_linii(2, zw, 83, 0.57 * zimno, true, ton("738594"))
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
		olej_po_linii(2, welon, szer * (1 if j % 2 == 0 else -1), 0.69 * al, true, tint)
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
	olej_po_linii(2, wir, 151, w(h3, h3 + 8, 243, 264), true, ton("ffaa4f"))
	blask(lampa, 148, 143, ton("ffeab3", 0.79 * buch * moc))
	blask(zrodlo, 105, 121, ton("fdb84d", 0.68 * ogien))
	for j in range(32):
		var q: float = u(h3 - 3 + j * 0.27, h3 + 13 + 23 * r(j + 62))
		var os: Vector2 = Vector2.from_angle(2.39 * j + q * 0.92)
		var pos: Vector2 = lampa.lerp(odbiorca, q) + os * (43 + 94 * r(47 + j)) * sin(q * PI)
		_popiol(pos, 4 + 8 * r(91 + j), os.angle(), sin(PI * q))
	_oddech(odbiorca, 0.83 * leczenie, powrot, true)
	blask(odbiorca, 106, 123, ton("ffc774", 0.63 * leczenie))
	blask(A("oko"), 65, 53, ton("ffc668", 0.54 * puls(h3 + 21, 12)))
