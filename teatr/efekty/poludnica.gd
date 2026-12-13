extends "res://teatr/efekty/pedzel.gd"

## Południca. Czerwień zostaje na płatkach i powrozie. Światło odbite od
## skóry biegnie od zimnego, sinooliwkowego cienia do suszonej moreli.
const ZIARNO: Texture2D = preload("res://teatr/obrazy/F01-007.png")
const KSZTALTY := [Rect2(100, 550, 18, 30), Rect2(130, 582, 22, 30), Rect2(113, 636, 19, 32), Rect2(139, 682, 20, 32)]
var portret: Texture2D
var podstawa: Vector2
const NASADA := Vector2(0.5, 0.94)
const SRODEK := Vector2(0.5, 0.5)

func maluj() -> void:
	if f <= g1 - 20.0 or f >= 287.0:
		return
	match nr:
		1: _zenit()
		2: _mlocka()
		3: _lato()
		4: _straz()
		5: _pokos()


func _luk(a: Vector2, b: Vector2, c: Vector2, z: Vector2, ile: int = 13) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(ile + 1):
		pts.append(a.bezier_interpolate(b, c, z, float(i) / ile))
	return pts


func _zyto(p: Vector2, dl: float, kat: float, alfa: float, j: int, zar: float = 0.7) -> void:
	if dl < 0.8 or alfa < 0.004:
		return
	# Ziarno wycięte tuż pod palcami w oryginalnym portrecie.
	var skala: float = 0.39 + 0.38 * absf(cos(2.0 * kat + j))
	var rozmiar := Vector2(dl * skala, dl)
	var barwa: Color = ton("97757c").lerp(ton("fff9d8"), zar)
	var bliki: float = pow(maxf(0.0, sin(2.3 * kat + j)), 6.0)
	draw_set_transform(p, kat)
	draw_texture_rect_region(ZIARNO, Rect2(rozmiar * -0.5, rozmiar), KSZTALTY[j & 3], Color(barwa, alfa))
	draw_set_transform(Vector2.ZERO)
	if dl > 5.0 and bliki > 0.08:
		plama(p + Vector2.UP.rotated(kat) * dl * 0.17, dl * 0.22, dl * 0.12, ton("ffefb9", alfa * bliki), kat - 1.42)


## Ciemne zagłębienia istniejącej ścieżki gubią światło. Plamy siedzą
## w ziemi, zasięg światła zmienia się nad nimi przy ruchu źródła.
func _gleba(x: float, rozlew: float, ile: float, cien: String, glina: String, jasny: String, kod: int) -> void:
	if ile < 0.003 or przod:
		return
	blask(Vector2(x, 723), rozlew * 1.27, 128, ton(glina, ile * 0.51), -0.054)
	for i in 41:
		var j: int = kod + i * 19
		var m: float = r(j)
		var xx: float = -55.0 + r(j + 197) * 1720.0
		var p := Vector2(xx, 657.0 + m * 153.0 - 14.0 * sin(xx * 0.01))
		var a: float = ile * (1.0 - smoothstep(0.035, 1.0, absf(xx - x) / rozlew)) * sin(m * PI)
		if a < 0.012:
			continue
		var bruzda := Vector2(29.0 + 102.0 * r(j + 237), -1.0 - 9.0 * r(j + 89))
		var b: Vector2 = p - bruzda * 0.73 + Vector2(5, 6)
		var c: Vector2 = p + bruzda * 0.59 - Vector2(0, 9.0 * r(j + 417))
		impasto(_luk(p - bruzda, b, c, p + bruzda, 6), 2.8 + 14.0 * r(j + 841), ton(cien, a * 0.45), ton(glina, a * 0.36), ton(jasny, a * 0.26), j, 1.8)


## Fala dociska powiekę, pył zostaje pod łukiem brwiowym.
func _zmruz(oko: Vector2, sila: float, cieplo: float) -> void:
	var os: Vector2 = B("glowa").direction_to(B("oko"))
	var ciesn: Vector2 = Vector2.RIGHT.lerp(os, 0.46)
	var dol: Vector2 = -ciesn.orthogonal()
	var p: Vector2 = oko + dol * 0.7
	blask(p, 77, 42, ton("ffb454", cieplo * 0.56))
	impasto(_luk(p - ciesn * 14, p + dol * 4, p + ciesn * 7 + dol * 3, p + ciesn * 11 - dol * 2, 7), 5.6, ton("2c1021", sila), ton("61291f", sila), ton("f4ad62", sila * 0.79), 81, 1.7)
	var lza: Vector2 = p + ciesn * 4
	var bieg: float = e(h3, h3 + 30.0)
	impasto(_luk(lza, lza + Vector2(6, 11) * bieg, lza + Vector2(-1, 21) * bieg, lza + Vector2(3, 32) * bieg, 8), 3.1 * bieg, ton("4b1721", sila), ton("aa4b34", sila), ton("ffdfaa", sila * 0.51), 129, 1.1)


## Cień w zenicie. Ziarnko wpada w szczelinę istniejącego zaćmienia
## na płótnie 10. Żytnia korona wychodzi spod czarnej tarczy tylko po
## nasłonecznionej stronie, a jej cień podpełza Guślarzowi pod pięty.
func _zenit() -> void:
	var reka: Vector2 = A("dlon")
	var oko: Vector2 = B("oko")
	var narodziny: float = w(g1 - 20, g1 + 6, h1, h2)
	var ziarno: float = e(g1 + 2, g2)
	var siew: Vector2 = tor(1, ziarno, reka, Vector2(940, 332))
	var sila: float = w(g2 - 7, chwyt + 8, h2, 263)
	var poludnie: float = w(chwyt, h1, h3 + 6, 278)
	var zryw: float = puls(h1, 7) + puls(h2, 6) + puls(h3, 5)
	var zar: float = w(h1 - 9, h2, h3 + 11, 268)
	var tarcza := Vector2(806, 201)
	var brzask: float = puls(g2, 8) + puls(chwyt, 9)
	var obrot: float = e(g2, wyrzut) * 1.44
	var os: Vector2 = tarcza + Vector2.from_angle(0.77 + obrot) * 184.0
	if not przod:
		blask(siew, 157, 145, ton("d28a3c", narodziny * 0.55))
		blask(os, 667, 448, ton("cf6833", sila * 0.56), -0.4)
		# Niezależne kosmyki korony wydobywają las z cienia.
		for i in 16:
			var j: int = 173 + i * 43
			var kat: float = 0.67 + 1.92 * r(j) + 0.09 * sin(f * 0.039 + i)
			var a: float = sila * e(g2 + i * 0.8, chwyt + r(j + 8) * 18) * (1.0 - smoothstep(0.29, 1.82, absf(kat - obrot - 0.77)))
			if a < 0.004:
				continue
			var n: Vector2 = Vector2.from_angle(kat)
			var bok: Vector2 = n.orthogonal()
			var p: Vector2 = tarcza + n * 171.0
			var dl: float = (76.0 + 154.0 * r(j + 511)) * (0.6 + 0.4 * a + 0.14 * brzask)
			var ruch: Vector2 = n * dl
			var struga: PackedVector2Array = _luk(p, p + bok * 63 + ruch * 0.42, p + ruch * 0.51 - bok * (52 + 39 * sin(i + f * 0.052)), p + ruch - bok * 48)
			olej_po_linii(3, struga, 128 + 86 * r(j + 74), a * 0.58, false, ton("ffa564"))
			impasto(struga, 13 + 19 * r(j + 33), ton("5b211d", a * 0.42), ton("de5722", 0.62 * a), ton("fff2aa", 0.76 * a), j, 2.2)
		blask(os, 201, 168, ton("ffd977", sila * (0.71 + brzask * 0.18)))
		olej(1, os, Vector2(102, 248) * (0.62 + 0.41 * sila), obrot - 1.32, sila * 0.87)
		var faza: float = e(wyrzut - 6, h1)
		var kolumna: Vector2 = os.lerp(T, faza)
		if faza > 0.001:
			var smug: PackedVector2Array = _luk(os, os.lerp(kolumna, 0.36) + Vector2(-67, 25), os.lerp(kolumna, 0.82) + Vector2(45, -64), kolumna)
			olej_po_linii(3, smug, -360, poludnie * 0.48, false, ton("ffe2b7"))
			blask(kolumna, 207, 238, ton("ffc073", 0.52 * poludnie))
		_gleba(T.x + 113, 542, poludnie, "44221f", "b36330", "ffdc8d", 762)
		var skurcz: float = 1.0 - e(chwyt, h1 + 1)
		var cien := Transform2D(Vector2(0.26 + 0.08 * skurcz, 0.009), Vector2(0.24 * skurcz, -0.012 - 0.044 * skurcz), T)
		draw_set_transform_matrix(cien)
		draw_texture(portret, -podstawa, ton("160c18", sila * 0.74))
		draw_set_transform(Vector2.ZERO)
		blask(T, 130, 46, ton("1a0e17", 0.93 * sila), 0.08)
	else:
		blask(reka, 129, 78, ton("e78534", narodziny * (0.4 + 0.42 * puls(g1, 8))))
		blask(A("oko"), 64, 37, ton("ffcf6f", sila * 0.45))
		_zyto(siew, 13 + 31 * sin(ziarno * PI), ziarno * 5, narodziny, 2, 1)
		_zmruz(oko, w(h2 - 2, h2 + 5, 258, 284), zar + 0.38 * zryw)
	# Ściernisko pęka spod butów, wypluwa suchą glebę wprost w gałki.
	for i in range(int(przod), 17, 2):
		var j: int = 456 + i * 41
		var start: float = h1 - 8 + 11 * r(j)
		var wzrost: float = w(start, start + 13, h3 + 15, 285)
		if wzrost < 0.003:
			continue
		var xx: float = (r(j + 376) - 0.5) * 449
		var pod: Vector2 = T + Vector2(xx, 16 * sin(i) + (16 if przod else -17))
		var dym: float = e(start + 4, h2 + 3 + 10 * r(j + 8))
		var strzal: float = e(h2, h3 + 12)
		var wys: float = (105 + 123 * r(j + 71)) * (0.69 if przod else 1.0)
		var p: Vector2 = pod + Vector2(18 + 52 * sin(i) - strzal * 108, -wys) * wzrost
		olej_po_linii(2, _luk(pod, pod + Vector2(8, -wys * 0.43) * wzrost, p + Vector2(14, wys * 0.15), p, 8), (92 + 111 * r(j + 85)) * signf(xx), wzrost * 0.92, false, ton("ffda92"))
		var pos: Vector2 = p.lerp(oko + Vector2(3, -9), dym)
		pos += Vector2(sin(i * 2.5) * 87 * sin(PI * dym), -47 * sin(PI * dym))
		pos += Vector2(-111 - 248 * r(j + 41), 145 * sin(i) + 147 * strzal) * strzal
		var a: float = w(start + 5, h2, h3 + r(j + 72) * 5, h3 + 25) * moc
		olej(3, pos, Vector2(173 + 104 * r(j + 64), 132 + 82 * r(j + 37)), -0.7 - 1.75 * strzal + 0.25 * sin(i), a * (0.23 if przod else 0.73), SRODEK, ton("ffdc91"))
		for k in 6:
			var l: int = j + 49 * k
			var pij: Vector2 = pos + Vector2(146 * (r(l + 39) - 0.5), 170 * (r(l + 347) - 0.5)) * (0.72 + strzal + 0.42 * sin(PI * dym))
			_zyto(pij, 3.5 + 9 * r(l + 31), i + f * 0.098, a, l, 0.89)
	if not przod:
		return
	# Uwolnienie gorąca po nałożeniu pyłu. Czoło podmuchu dobiega do
	# oka na h3, wypala dwie bruzdy w pyle i rozszczepia się za skronią.
	for j in 3:
		var at: float = h2 - 5.0 + j * 2.0
		var a: float = w(at - 10, at, h3 + 3, h3 + 13) * moc
		if a < 0.005:
			continue
		var lot: float = u(at, h3)
		var kon: Vector2 = tor(j, lot, A("oko"), oko) + Vector2(-251, 64 - j * 54) * e(h3, h3 + 13)
		var pocz: Vector2 = tor(j, e(at + 5, h3 + 8), A("oko"), oko)
		var smuga: PackedVector2Array = _luk(pocz, pocz.lerp(kon, 0.42) + Vector2(0, 102 * sin(4.0 * lot + j)), kon + Vector2(139 * lot, -45 * sin(f * 0.1)), kon)
		olej_po_linii(3, smuga, 174 + 43 * j, a * 0.76, true, ton("ffd28d"))
		blask(kon, 184, 82, ton("ffd382", a * 0.6))


## Młocka. Jedno szarpnięcie snopem podrywa remizę plew. Lej idzie
## nisko po ścieżce, zagina się na ramieniu i rozrasta ponad głowę.
func _mlocka() -> void:
	var snop: Vector2 = A("rekwizyt")
	var reka: Vector2 = A("dlon")
	var piers: Vector2 = B("piers")
	var garda: Vector2 = piers.lerp(B("dlon"), 0.39)
	var zryw: float = puls(g1, 6) + puls(g2, 8) + puls(chwyt, 9)
	var tli: float = w(g1 - 20, g1, wyrzut, h1)
	var lot: float = e(wyrzut - 6, h1)
	var ciezar: float = puls(h1, 5) + puls(h2, 4) + puls(h3, 5)
	var wir: float = w(chwyt - 6, wyrzut + 7, h3 + 5, h3 + 48)
	var srodek: Vector2 = tor(2, lot, reka, garda) + Vector2(0, 142 * sin(PI * lot))
	var opad: float = e(h3 + 1, h3 + 54)
	var zasieg: float = (0.25 + 0.75 * e(chwyt, h2)) * (1.0 - 0.38 * ciezar) * (1.0 - 0.45 * opad)
	if not przod:
		blask(srodek, 354, 427, ton("bd613a", wir * 0.61))
		_gleba(lerpf(935, 465, lot), 488, wir, "442326", "95522c", "ffc177", 78)
		# Ogień na łuku bramy przygasa pod szarpiącym nim wichrem.
		olej(3, Vector2(856, 402) + Vector2(-85, -30) * lot, Vector2(-291, 131), 0.27, wir * 0.47, SRODEK, ton("f69b64"))
	else:
		blask(snop, 135, 108, ton("f09641", tli * (0.47 + 0.41 * zryw)))
		blask(reka, 123, 94, ton("ffbb57", tli * 0.62))
		for i in 12:
			var q: float = e(g1 + 28 * r(i + 33), chwyt + 15 * r(i + 703))
			var poz: Vector2 = snop.lerp(reka, q) + Vector2(84 * sin(i), -45 * r(i + 96)) * sin(q * PI)
			olej(2 if i % 3 else 1, poz, Vector2(51, 96) * (0.55 + r(i + 82)), 4 * sin(q * PI) + i, tli * sin(q * PI))
		# Trzy fragmenty kryją różne miejsca. Ostatni pęka u samego obojczyka.
		for j in range(2, -1, -1):
			var kontakt: float = h1 + 18 * j
			var imp: float = puls(kontakt, 4)
			var q: float = u(kontakt, kontakt + 51 - j * 7)
			var miejsce: Vector2 = garda.lerp(piers, 0.46 * j) + Vector2(46 - 18 * j, 27 - 31 * j)
			var pekniecie: Vector2 = miejsce + Vector2(-64 * imp, j * 3 * imp)
			var balist: Vector2 = pekniecie + Vector2(-204 + j * 67, -228 + 51 * j + 818 * q) * q
			var odbicie: float = maxf(0, balist.y - (734 + 8 * j))
			balist.y -= odbicie + sin(minf(PI, odbicie / 44)) * 14
			var nacisk: float = (1.0 - imp * 0.48) * (1.0 - smoothstep(0.44, 0.69, q) * 0.49)
			var wiel: float = (156 - 16 * j) * e(g2 + j * 6, chwyt + j * 5)
			var istn: float = w(g2 + j * 6, chwyt + j * 5, 245 + 8 * j, 286)
			olej(1, balist, wiel * Vector2((0.79 - 0.11 * j) * nacisk, 1.0 - smoothstep(0.69, 0.91, q) * 0.6), -0.25 + j * 0.26 - q * (2.9 + j * 1.62), istn, SRODEK, ton("ede1cc"), 4)
			blask(miejsce, 174, 166, ton("f99748", imp * 0.83))
			if f >= kontakt:
				for k in 14:
					var z: int = k + 17 * j
					var t: float = u(kontakt, kontakt + 31 + 32 * r(z + 822))
					var odprysk: Vector2 = miejsce + Vector2(-99 - 267 * r(z + 96), -344 * r(z + 78) + 576 * t) * t
					var dl: float = 6 + 25 * r(z + 795)
					olej(1, odprysk, Vector2(0.47 * dl, dl), t * 9.0 + z, sin(t * PI) * moc, SRODEK, ton("ffb473" if k % 3 == 0 else "977d92"), 4)
		blask(piers, 102, 79, ton("ee8434", 0.77 * w(h3 - 4, h3 + 3, 216, 259)))
	if wir < 0.002:
		return
	# Osobne języki wiatru wirują po dwóch stronach gardy. Ziarna
	# wyprzedzają pylisty środek i przelatują poza niego po ostatnim ciosie.
	for i in range(int(przod), 12, 2):
		var j: int = i * 271 + 16
		var n: float = r(j)
		var a: float = w(chwyt - 5 + n * 25, wyrzut + n * 15, h3 + 9 * r(j + 96), 237 + 34 * n)
		if a < 0.006:
			continue
		var z: float = (f - wyrzut) * (0.071 + 0.043 * n) + 2.45 * i
		var rr: float = (154 + 214 * n) * zasieg
		var pocz: Vector2 = snop.lerp(reka, e(chwyt, wyrzut))
		pocz = pocz.lerp(srodek + Vector2(cos(z) * rr * 0.85, 302 + 57 * sin(i)), e(h1 - 7, h2 + 11 * n))
		var kon: Vector2 = srodek + Vector2((sin(z) + (0.36 if przod else 0.0)) * rr, -rr * (0.7 + 0.44 * n) + opad * 481)
		var wznies: Vector2 = srodek + Vector2((189 + 104 * cos(z)) * zasieg, rr * sin(z - 0.4) + 38)
		var wyrwa: Vector2 = srodek + Vector2(-rr * (0.68 + 0.38 * sin(z)), 61 * cos(z) - rr * 0.32)
		var pts: PackedVector2Array = _luk(pocz, wznies, wyrwa, kon, 22)
		var ile: float = a * (0.35 + 0.18 * n if przod else 0.8) * (0.81 + 0.19 * moc)
		if przod:
			var skron: Vector2 = B("glowa").lerp(piers, 0.24)
			var bliskosc: float = 1.0
			for p0 in pts:
				bliskosc = minf(bliskosc, smoothstep(44, 217, p0.distance_to(skron)))
			ile *= 0.31 + 0.69 * bliskosc
		olej_po_linii(3 if i % 4 else 8, pts, (1 if i % 3 else -1) * (114 + 117 * n), ile, i % 4 != 0, ton("ffd189" if przod else "d69866"))
		for k in 12:
			var l: int = j + 14 * k
			var t: float = fposmod((f - chwyt) * (0.014 + r(l + 831) * 0.014) + r(l + 118), 1.0)
			var p: Vector2 = pocz.bezier_interpolate(wznies, wyrwa, kon, t)
			p += Vector2((r(l + 77) - 0.5) * 133 * zasieg, 62 * sin(i + k) * t)
			p += Vector2(-310 * r(l + 632), 355 * sin(i * k) + 392 * opad) * opad
			p.y = minf(p.y, 742 + 22 * r(l))
			_zyto(p, 4 + 16 * r(l + 53), z + 6 * t, sin(t * PI) * a, l, 0.78)


## Pożyczone lato. Przechodząca przez łan susza kładzie dojrzałe kłosy
## w stronę dłoni Południcy. Kontrolujemy osobno ciężar nasady i wierzchu.
func _lato() -> void:
	var reka: Vector2 = A("dlon")
	var stopy: Vector2 = B("stopa")
	var bark: Vector2 = B("piers") + Vector2(20, -44)
	var gest: float = w(g1 - 20, g1, wyrzut, h1)
	var lato: float = w(chwyt - 16, wyrzut, h3 + 5, 283)
	var powrot: float = w(h1 + 6, h3, 260, 286)
	var wysiew: float = u(wyrzut - 3, h1)
	var rdzen: Vector2 = tor(2, wysiew, reka, stopy)
	var maj: float = w(g2, wyrzut, h1, h2)
	if przod:
		# Odmierzanie czasu pomiędzy dwoma zwisającymi bukietami.
		var kat: float = 0.07 + (PI - 0.18) * e(g2, chwyt)
		var p: Vector2 = reka + Vector2(-21, 19)
		blask(p, 111, 145, ton("ef9a34", 0.49 * gest))
		for i in 2:
			var kier: Vector2 = Vector2.UP.rotated(kat + i * PI)
			var syp: float = (0.68 + 0.32 * cos(kat + PI * i))
			olej(4, p + kier * 39, Vector2(53, 78) * syp, kat + i * PI, gest)
		for j in 23:
			var q: float = fposmod(r(205 + j) + 0.018 * f, 1)
			var pos: Vector2 = Vector2((q - 0.5) * 61 * sin(j), (q - 0.5) * 126).rotated(kat)
			_zyto(p + pos, 4 + 6 * r(j + 57), kat + q * 5 + j, gest * sin(q * PI), j)
		var siew: float = w(wyrzut - 9, wyrzut, h1, h1 + 3)
		olej(1, rdzen, Vector2(72, 131), 3.8 * wysiew + 1.0, siew)
		blask(rdzen, 124, 96, ton("ffc263", 0.84 * siew))
		var starosc: Vector2 = stopy.lerp(bark, e(h1, h3))
		blask(starosc, 108, 175, ton("ffda83", 0.68 * w(h1 - 1, h1 + 6, h3 + 2, h3 + 22)))
		blask(B("glowa"), 79, 111, ton("504b44", 0.46 * powrot))
		blask(A("piers"), 141, 212, ton("ffb444", 0.67 * powrot))
		blask(A("glowa"), 84, 121, ton("ffc779", 0.47 * powrot))
	else:
		_gleba(T.x + 201, 740, lato, "2f2625", "736132", "fcdd6e", 373)
		_gleba(S.x, 327, powrot, "643419", "a46b2d", "f9be6d", 427)
		blask(T + Vector2(270, -303), 658, 350, ton("b19349", 0.46 * lato), -0.33)
		# Na zimnym brzegu mostu pierwsze ściernisko wybiega przed nasiono.
		olej(3, Vector2(887, 633), Vector2(769, 168), -0.15, 0.53 * maj, SRODEK, ton("b3b980"))
	for i in range(int(przod), 51, 2):
		var j: int = i * 141
		if przod and r(j + 939) < 0.22:
			continue
		var x: float = 109 + 991 * r(j + 177)
		var glebia: float = r(j + 682)
		var a: float = absf(stopy.x - x)
		var at: float = h1 - 4 - 0.035 * maxf(0, x - stopy.x) + 11 * r(j + 65) + 0.047 * maxf(0, stopy.x - x)
		var wzrost: float = e(at - 8, at + 16)
		if wzrost < 0.008:
			continue
		var wiaz: float = e(h1 - 2 + glebia * 19, h2 + a * 0.057 + 6)
		var wiotki: float = e(h2 + a * 0.029, h3 + 13 + a * 0.044)
		var zgas: float = e(286, 260 + 17 * r(j + 546))
		var wys: float = (167 + 278 * r(j + 460)) * wzrost
		if przod:
			wys *= (0.28 + 0.44 * smoothstep(0.0, 135.0, a)) * (1.0 - 0.39 * glebia) * (0.5 + 0.58 * r(j + 172))
		else:
			wys *= 1.0 - 0.58 * smoothstep(231, 686, a)
		var pod := Vector2(x, 742 + (glebia * 48 if przod else -81 * glebia))
		var wiatr: float = -0.18 * sin(0.048 * f + x * 0.014) + (r(j + 91) - 0.52) * 0.5 + wiotki * 0.61
		var p: Vector2 = pod + Vector2(wiatr, -1.0 + 0.53 * wiotki) * wys
		var szczyt: Vector2 = p + Vector2(wiotki * 71, wiotki * wiotki * wys * 0.36)
		var pts: PackedVector2Array = _luk(pod, pod + Vector2(wiatr * 0.23, -0.44) * wys, p + Vector2(-wiatr * wys * 0.24, -23 * wiotki), szczyt, 11)
		var kolor: Color = ton("769251").lerp(ton("ffde8a"), wiaz).lerp(ton("8b6960"), wiotki)
		var doza: float = zgas * wzrost * (0.96 if przod else 0.86)
		var szer: float = (68 + 113 * r(j + 36)) * (0.5 + 0.5 * wzrost) * (-1 if r(j + 339) < 0.31 else 1)
		var gatunek: int = [2, 8, 1, 2, 4, 1, 2, 8, 1][i % 9]
		if przod:
			szer *= 0.64 + 0.32 * r(j + 321)
			kolor = kolor.lerp(ton("996039"), 0.39 * r(911 + i))
		olej_po_linii(gatunek, pts, szer, doza * (1.0 - wiotki), false, kolor)
		olej_po_linii(5 if i % 3 else 8, pts, szer * 1.08, doza * wiotki, false, kolor)
		if wiotki > 0.01:
			var opad: Vector2 = szczyt.lerp(Vector2(szczyt.x + wiotki * 46, pod.y), wiotki * wiotki)
			_zyto(opad, 11, i + 6 * wiotki, wiotki * zgas, i)
	# Po głównym tchnieniu z barków odpadają kłosy. Barwa wraca do
	# Południcy pod prąd. U korony rozwija się nowy, zgięty pod ciężarem pęd.
	for i in range(int(przod), 25, 2):
		var j: int = i * 15
		var zacz: float = h1 + 3 + 35 * r(j + 65)
		var q: float = u(zacz, zacz + 36 + 13 * r(j + 649))
		if q <= 0.0 or q >= 1.0:
			continue
		var z: Vector2 = B("brzuch").lerp(bark, e(h1, h3)) + Vector2(36 * sin(j), -74 * r(j + 382))
		var cel: Vector2 = A("piers").lerp(A("glowa"), r(j))
		var p: Vector2 = tor(i % 2, q, z, cel) + Vector2(17 * sin(i), -44 + 75 * sin(i + q * 8)) * sin(PI * q)
		var sila: float = sin(q * PI) * moc
		olej(1 if i % 3 else 5, p, Vector2(38, 105) * (0.61 + 0.42 * r(i)), 1.29 + q * 0.53 + 0.27 * sin(i), sila)
		_zyto(p + Vector2(-43, 7 * sin(i)), 11, 6 * q, sila, j, 0.95)
	if not przod:
		olej(1, A("glowa") + Vector2(-52, 33), Vector2(-211, 251) * powrot, 0.67, powrot, NASADA)


## Makowa straż. Pędy rozwijają się z wianka. Pąk ugina się pod ciężarem
## miodu, strząsa pierwsze płatki i odsyła napastnikowi pył nasenny.
func _straz() -> void:
	var korona: Vector2 = A("glowa") + Vector2(17, -29)
	var oko: Vector2 = B("oko")
	var odp: float = w(g1 - 20, g1, h2, 247)
	var maki: float = w(g2 - 7, chwyt + 7, 234, 281)
	var sen: float = w(h2 - 3, h3 + 9, 266, 286)
	var zapach: float = w(h1, h2, h3 + 8, 262)
	if przod:
		blask(korona, 105, 78, ton("ec5c38", 0.41 * odp))
		blask(A("dlon"), 139, 86, ton("e06735", 0.39 * maki))
		blask(B("dlon"), 96, 71, ton("ffbc61", 0.61 * w(wyrzut - 11, wyrzut, h2, h3)))
		blask(oko, 104, 55, ton("af3424", 0.5 * sen))
	else:
		_gleba(893, 539, maki, "281326", "993026", "e59564", 319)
		_gleba(408, 297, sen, "1c1219", "882d28", "ff8d4a", 743)
		# W stronę wianka ciągnie też dym z kopca na lewym skraju polany.
		olej_po_linii(7, _luk(Vector2(258, 484), Vector2(308, 338), Vector2(456, 454), Vector2(742, 206)), -245, 0.33 * zapach, false, ton("a65765"), 8)
	var cele := [Vector2(987, 283), Vector2(803, 416), Vector2(929, 561)]
	for j in 3:
		var traf: float = h1 + 18 * j
		var schyl: float = puls(traf + 4, 5) - 0.27 * puls(traf + 14, 6)
		var rozwin: float = e(g1 + 16 * j, wyrzut + 2 * j)
		var kwiat: float = e(traf - 5, traf + 9)
		var zwiad: float = e(h3 + 3 + j * 7, 280)
		var ziel: float = w(g1 + 14 * j, g2 + 16 * j, 243 + j * 6, 285)
		var cel: Vector2 = cele[j] + Vector2(23 * schyl + 12 * sin(0.063 * f + 4 * j), 34 * schyl + 84 * zwiad + 7 * cos(0.05 * f + j))
		var pak: Vector2 = tor(1, rozwin, korona, cel)
		var wzrost: float = (0.13 + 0.87 * rozwin) * (1 - 0.41 * zwiad)
		var wiel: float = (122 + 72 * sin(j * 1.65) + j * 13) * wzrost
		var kat: float = -0.61 + 0.46 * j + schyl * 0.48 - zwiad
		if not przod:
			var luk: Vector2 = korona.lerp(pak, 0.57) + Vector2(-72.0 - 92 * j, -164.0 + 29 * j) * rozwin
			var odnoga: Vector2 = pak + Vector2(-54 - j * 21, 107 - 24 * j) * rozwin
			var petla: PackedVector2Array = _luk(korona, luk, odnoga, pak, 28)
			impasto(petla, (11 + 4 * j) * wzrost, ton("3a261c", ziel), ton("8a6737", ziel), ton("eea85f", ziel), 59 + 91 * j, 2.5)
			for k in 6:
				var nasada: Vector2 = petla[4 + k * 4]
				var blad: float = 0.31 + sin(k * 14 + 5.2 * j + f * 0.039) * 0.32 - j * 0.51
				var rozmiar: float = 73 + r(76 + 13 * j + k) * 86
				var os: float = -1.0 if k % 2 else 1.0
				olej(2 if k % 3 else 1, nasada, Vector2(0.58 * os, 0.97) * rozmiar * wzrost, -1.25 + blad - os * 0.71, ziel, Vector2(0.11, 0.96), ton("aaa873" if k % 2 else "dfad6c"))
			blask(cel, 203, 146, ton("cb4425", ziel * 0.38 + 0.35 * kwiat * ziel))
			continue
		# Osobne płatki odsuwają się od dna kwiatu, ostatni z nich
		# przegina się pod kroplą i zabiera pomarańczowe światło w dół.
		olej(6, pak, wiel * Vector2((0.27 + 0.74 * kwiat) * (-1 if j == 2 else 1), 0.56 + 0.45 * kwiat), kat, ziel, Vector2(0.53, 0.47), ton("b98272").lerp(ton("ffe2b9"), kwiat))
		for k in 3:
			var krok: float = -1.45 + 1.67 * k + j * 0.58
			var odst: Vector2 = Vector2.from_angle(krok + kat) * wiel * (0.105 + kwiat * 0.28)
			var pos: Vector2 = pak + odst + Vector2(0, zwiad * 28 * (1 + k))
			olej(7, pos, wiel * Vector2(0.36 + kwiat * 0.18, 0.38 - kwiat * 0.18), krok + kwiat * 1.11, ziel * (1.0 - 0.39 * kwiat), SRODEK, ton("cb5c44" if k == 1 else "ffa976"))
		var lot: float = u(traf - 27, traf)
		var miod: Vector2 = tor(j, lot, B("dlon"), pak)
		var nacisk: float = w(traf - 31, traf - 24, traf + 1, traf + 6)
		var ogon: Vector2 = tor(j, maxf(0, lot - 0.29), B("dlon"), pak)
		var ciag: PackedVector2Array = _luk(miod, miod.lerp(ogon, 0.38) + Vector2(4, -26), ogon + Vector2(38, 17), ogon)
		olej_po_linii(4, ciag, 74 + 18 * j, nacisk, false, Color.WHITE, 3)
		blask(miod, 103, 68, ton("ffbd51", nacisk * 0.71))
		blask(pak, 145, 94, ton("ffdb88", puls(traf, 5) * 0.85))
		# Dwa strumienie. Miód spływa, płatki usypiają dłoń, skroń i oko.
		var cel_snu: Vector2 = B("dlon") if j == 0 else (B("glowa") if j == 1 else oko)
		var q: float = e(traf, traf + 21)
		var kropla: Vector2 = pak + Vector2(-21 * q, wiel * 0.21 + 107 * q * q)
		olej(4, kropla, Vector2(31, 87) * (0.31 + q), 0.08, sin(q * PI), NASADA, ton("ffa96e"), 3)
		for k in 19:
			var l: int = k + 41 * j
			var t: float = u(traf - 1 + 8 * r(l + 44), traf + 17 + 27 * r(l + 617))
			var sp: float = e(traf + 4 + 19 * r(l), 271 + 9 * r(l + 111))
			var sila: float = w(traf, traf + 5, 245 + 31 * r(l + 42), 286)
			if sila < 0.005:
				continue
			var p: Vector2 = tor((k + j) % 3, t, pak, cel_snu)
			p += Vector2(48 * sin(l), 161 * (r(l + 292) - 0.5) + 32 * sin(f * 0.13 + l)) * sin(PI * t)
			var waga: float = 9 + 31 * r(l + 65)
			if k % 3 == 0:
				p = pak.lerp(Vector2(498 + 532 * r(l + 37), 741 + 24 * sin(k)), sp)
				p += Vector2(-111, -115 * r(l + 317)) * sin(PI * sp)
			elif k > 1:
				sila *= sin(t * PI)
			else:
				waga *= 1.0 - 0.56 * t
			olej(7, p, waga * Vector2(1.11, 0.36 + 0.47 * absf(sin(l + t * 9))), 4.9 * t + sp * 4 + l, sila * moc, SRODEK, ton("fac095"))
			_zyto(p + Vector2(13, -11), 7, 7 * t + l, sila * sin(t * PI), l, 0.9)
	if przod:
		_zmruz(oko, sen, sen * 0.29)
		olej(7, oko + Vector2(2, 3), Vector2(29, 13), 0.42, sen * 0.82, SRODEK, ton("d77862"))


## Ostatni pokos. Po szarpnięciu z węzła na sukni wypada koniec
## sznura. Łączy się ze skibą. Przed ciałem splata się dopiero po
## zamknięciu drugiej części snopa za plecami Guślarza.
func _pokos() -> void:
	var snop: Vector2 = A("rekwizyt")
	var reka: Vector2 = A("dlon")
	var wez: Vector2 = A("brzuch") + Vector2(-9, -2)
	var dol: Vector2 = B("stopa").lerp(B("tyl"), 0.46)
	var pas_celu: Vector2 = B("brzuch") + Vector2(4, 38)
	var siew: float = w(g1 - 20, g1 + 8, wyrzut + 5, h1)
	var lot: float = u(wyrzut - 4, h1)
	var zboze: float = w(h1 - 8, h2, h3 + 27, 286)
	var zacisk: float = e(h2 - 6, h3)
	var luz: float = e(h3 + 30, 286)
	var skurcz: float = puls(h1, 5) + puls(h2, 5) + puls(h3, 5)
	var orka: Vector2 = tor(2, lot, reka, B("stopa"))
	orka.y = lerpf(orka.y, 742, smoothstep(0.0, 0.34, lot))
	if not przod:
		blask(snop, 167, 162, ton("c67430", siew * 0.59))
		_gleba(720, 612, w(wyrzut, h1, 242, 285), "2c111b", "7c301d", "f88e48", 422)
		blask(orka, 122, 76, ton("ffb64f", w(wyrzut, wyrzut + 9, h1, h1 + 18) * 0.86))
		for i in 12:
			var t: float = i * 0.076 + 0.1
			var at: float = lerpf(wyrzut, h1, t)
			var q: float = e(at - 5, at + 7)
			var p := Vector2(1068 - 736 * t + r(i + 144) * 35, 735 + 17 * sin(t * 11) + 9 * r(i + 32))
			var a: float = w(at - 5, at + 7, 237 + 29 * r(i), 286)
			if a < 0.003:
				continue
			var wyrwa: float = 108 + 122 * r(i + 633)
			olej(7, p, Vector2(wyrwa, 73 * q), -0.19 * cos(t * 9), a, SRODEK, ton("aa785b"), 4)
			var wzlot: float = u(at - 2, at + 44)
			olej(8, p + Vector2(-107 * wzlot, -119 * sin(PI * wzlot) * r(179 + i)), Vector2(77, 102) * q, 7 * wzlot - i, a * sin(wzlot * PI), SRODEK, ton("d2a35c"))
	else:
		blask(wez, 131, 79, ton("d54926", 0.48 * siew))
		blask(reka, 91, 87, ton("ffa459", siew * 0.49))
		blask(pas_celu, 227, 136, ton("ed8b2f", 0.54 * skurcz + 0.19 * zboze))
		var lin: Vector2 = wez.lerp(reka, e(g1 - 8, g2))
		var rzut: Vector2 = lin.lerp(orka, e(chwyt, wyrzut))
		var zaloz: PackedVector2Array = _luk(wez, wez + Vector2(-81, 127 + 42 * sin(f * 0.079)), rzut + Vector2(84, 87 - 94 * lot), rzut, 24)
		impasto(zaloz, 10.0, ton("3d121c", siew), ton("ba3023", siew), ton("ed8052", siew), 157, 2.4)
		olej(9, rzut, Vector2(69, 92), -0.61 - lot * 2.6, siew, Vector2(0.49, 0.38))
	# U nasady słoma jest osadzona w gruncie. Zbiera się w pasie i
	# rozchodzi w znacznie szerszy wachlarz powyżej unieruchomionych dłoni.
	for i in range(int(przod), 23, 2):
		var j: int = 72 * i + 583
		var b: float = r(j)
		var bok: float = -1 if i % 4 < 2 else 1
		var start: float = h1 - 6 + 14 * b
		var wzrost: float = e(start, h2 + 11 * r(j + 49))
		if wzrost < 0.005:
			continue
		var korzen: Vector2 = dol + Vector2(bok * (64 + b * 108), (19 if przod else -4) + 13 * sin(i))
		var pasmo: Vector2 = pas_celu + Vector2(bok * (173 + b * 102 - zacisk * 111 - skurcz * 14), 35 * sin(i))
		var szczyt: Vector2 = B("piers") + Vector2(bok * (92 + b * 52), -84 + 181 * b)
		szczyt += Vector2(bok * 115, 238) * luz
		var droga: Vector2 = korzen.lerp(szczyt, wzrost)
		var ramie: Vector2 = korzen.lerp(pasmo, wzrost)
		var forma: PackedVector2Array = _luk(korzen, korzen.lerp(ramie, 0.56) + Vector2(19 * sin(i), 21), ramie, droga, 16)
		impasto(forma, 13 + b * 9, ton("5b2e1d", zboze), ton("b4773e", zboze), ton("f9ce82", zboze), j, 1.6)
		olej_po_linii(8 if i % 3 else 2, forma, bok * (81 + 64 * b), zboze * wzrost, false, ton("e5c597" if przod else "bf9069"))
		olej(1 if i % 3 else 5, droga, Vector2(63 * bok, 119) * wzrost, bok * (0.43 + 0.28 * b + 0.75 * luz), zboze, Vector2(0.11, 0.9), ton("f2bb6f"))
	for i in 3:
		var at: float = h1 + 18 * i
		var nap: float = e(at - 9, at + 4)
		if nap < 0.005:
			continue
		var cel: Vector2 = dol.lerp(pas_celu, 0.34 + 0.28 * i)
		if i == 2:
			cel = cel.lerp(B("dlon").lerp(B("druga"), 0.5), 0.38)
		var szer: float = 129 + 86 * (1.0 - nap) - 21 * puls(at + 3, 4) + 84 * luz
		var s: float = 1.0 if przod else -1.0
		var p: Vector2 = cel + Vector2(-szer, 14 * cos(i))
		var kon: Vector2 = cel + Vector2(szer, -26 * sin(i * 3.73))
		var pts: PackedVector2Array = _luk(p, cel + Vector2(-szer * 0.52, s * 44 + 167 * (1 - nap)), cel + Vector2(szer * 0.47, 21 * s + 87 * luz), kon, 23)
		var a: float = nap * e(286, 255)
		impasto(pts, 18 - 2 * i, ton("360f1d", a), ton("a62f26", a), ton("e67949", a), 235 + 11 * i, 2.2)
		if not przod:
			continue
		var supelek: Vector2 = pts[7 + i * 3]
		olej(9, supelek, Vector2(91 + i * 21, 94 + i * 12) * nap, 0.26 - i * 0.57 + 0.06 * sin(f * 0.18), a, Vector2(0.48, 0.38))
		blask(supelek, 134, 64, ton("ffac60", 0.81 * puls(at + 1, 5)))
		for k in 18:
			var j: int = i * 317 + k
			var q: float = u(at, at + 23 + r(j + 95) * 29)
			var p1: Vector2 = supelek + Vector2(471 * (r(j) - 0.5), -168 * r(j + 786) + 309 * q) * q
			_zyto(p1, 6 + r(j + 82) * 9, 8 * q + k, sin(q * PI) * moc, j)
