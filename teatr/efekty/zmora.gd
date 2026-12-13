extends "res://teatr/efekty/pedzel.gd"

## Zmora. Rdza nigdy nie odrywa się od palców. Indygo przechodzi
## w szare, zimne światło odbite od dłoni, oddechu i zdartego srebra.
var portret: Texture2D
var oko_uv: Vector2
var dlon_uv: Vector2
var piers_uv: Vector2
const SR := Vector2(0.5, 0.5)


func maluj() -> void:
	if f <= g1 - 20 or f >= 287:
		return
	match nr:
		1: _wdech()
		2: _skrzydla()
		3: _krosno()
		4: _lustro()
		5: _calun()


func _luk(a: Vector2, b: Vector2, c: Vector2, z: Vector2, n: int = 18) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n + 1):
		pts.append(a.bezier_interpolate(b, c, z, float(i) / n))
	return pts


## Na ścieżce kolor odbija się w rozbitych grzbietach grud. Ciemny
## błękit zostaje w dołkach, wierzchołki ledwo łapią rudy lub liliowy brzeg.
func _odblysk(x: float, szer: float, alfa: float, cieplo: float, ziarno: int) -> void:
	if przod or alfa < 0.008:
		return
	var cien: Color = ton("130f22").lerp(ton("35121e"), cieplo)
	var spiz: Color = ton("636186").lerp(ton("aa5240"), cieplo)
	var jas: Color = ton("afbfbe").lerp(ton("ffc181"), cieplo)
	blask(Vector2(x, 734), 1.24 * szer, 113, Color(spiz, alfa * 0.43), -0.07)
	for i in 54:
		var j: int = i * 47 + ziarno
		var m: float = r(j)
		var xx: float = -65 + 1720 * r(j + 197)
		var p := Vector2(xx, 663 + m * 151 - 12 * sin(xx * 0.008))
		var a: float = alfa * (1.0 - smoothstep(0.0, 1.0, absf(xx - x) / szer)) * sin(m * PI)
		if a < 0.012:
			continue
		var n := Vector2(49 + 139 * r(j + 134), -3 - 10 * r(j + 43))
		var z: PackedVector2Array = _luk(p - n, p - n * 0.42 + Vector2(8, 12), p + n * 0.39 - Vector2(0, 17), p + n, 8)
		impasto(z, 2.8 + 14 * r(j + 182), Color(cien, a * 0.42), Color(spiz, a * 0.37), Color(jas, a * 0.41), j, 1.73)


func _szkliwo(ile: float, blysk: float, cieplo: float) -> void:
	if ile < 0.003:
		return
	var szklo: Vector2 = A("rekwizyt")
	var skos: Vector2 = A("druga").direction_to(szklo)
	var barwa: Color = ton("a1b3d2").lerp(ton("fc9b65"), cieplo)
	var p: Vector2 = szklo + skos * (6 + 8 * sin(f * 0.089))
	blask(p, 89, 84, Color(barwa, ile * (0.32 + 0.51 * blysk)))
	blask(A("dlon"), 81, 69, Color(barwa, ile * 0.43))
	blask(A("oko"), 53, 26, Color(barwa, ile * (0.33 + 0.23 * blysk)), -0.23)
	var lok: PackedVector2Array = _luk(szklo - skos * 18, p + Vector2(11, 5), p - Vector2(13, -2), szklo + skos * 21, 8)
	impasto(lok, 8.0, ton("422b46", ile), Color(barwa, ile), ton("f7d8b8", ile), 71, 2.57)
	for i in 8:
		var q: float = fposmod(f * (0.008 + 0.003 * r(i + 543)) + r(13 + i), 1)
		var kropla: Vector2 = szklo + Vector2(12 * sin(2.1 * i) + 5 * q, -13 + 36 * q * q)
		olej(8, kropla, Vector2(5, 9.3) * (0.55 + r(i + 129)), 0.14, ile * sin(PI * q), SR, barwa, 1)


## Skrawek oryginalnego portretu odbity w lodzie. Gasnące boki i barwa
## podmalówki zamykają odbicie we wnętrzu nieregularnej płaszczyzny.
func _portret(tekst: Texture2D, poz: Vector2, wiel: Vector2, kat: float, punkt: Vector2, zoom: float, ile: float) -> void:
	if ile < 0.003:
		return
	var miejsca := PackedVector2Array()
	var uv := PackedVector2Array()
	var kolory := PackedColorArray()
	for i in 21:
		var x: float = i / 20.0 - 0.5
		for j in 17:
			var y: float = j / 16.0 - 0.5
			var krawedz: float = 1.0 - smoothstep(0.49, 1.0, Vector2(x, y).length() * 2.0)
			var lokal := Vector2(x, y - 0.57 * x)
			var skos: Vector2 = (wiel * lokal).rotated(kat)
			miejsca.append(poz + skos)
			var zlamanie: float = sin(11 * x + 5 * y - 2.0 * kat)
			var wypukle: float = 1.0 + 0.083 * zlamanie * absf(x)
			uv.append(punkt + Vector2(-lokal.x * 0.217, lokal.y * 0.163) * zoom * wypukle)
			var refleks: float = 0.095 * zlamanie
			kolory.append(Color(0.86 + refleks, 0.79 + 0.17 * y + refleks, 0.96 + 0.062 * y, krawedz * ile))
	_trasa(miejsca, uv, kolory, 21, 17, tekst)


## Kłęby pary zyskują objętość w świetle. Gdy oba ich końce trafiają
## do jednej dłoni, szerokość i gęstość maleją razem. Ostatnie smugi
## nie odwracają szerokiego przekroju na krótkiej pętli.
func _para(pts: PackedVector2Array, szer: float, ile: float, pigment: Color, kod: int) -> void:
	var n: int = pts.size()
	var odl: float = pts[0].distance_to(pts[n - 1])
	var zycie: float = ile * smoothstep(4, maxf(31, 0.69 * absf(szer)), odl)
	if zycie < 0.005 or absf(szer) < 0.5:
		return
	var atlas: Texture2D = _paleta[8]
	var pole: Rect2 = _wycinki[81]
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var szerokosc: float = szer / sqrt(1 + pow(szer / maxf(2, 1.65 * odl), 2))
	var osie: PackedVector2Array = _kierunki(pts, szerokosc)
	var iskra: float = puls(h1, 6) + puls(h2, 5) + puls(h3, 5)
	for i in n:
		var q: float = float(i) / (n - 1)
		var dyfuzja: float = sin(q * PI)
		var faza: float = q * 8.6 - 0.068 * f + 2.71 * kod
		var os: Vector2 = osie[i]
		var skos: float = 0.5 + 0.29 * sin(faza)
		var k: float = 0.77 + 0.23 * dyfuzja + 0.06 * sin(faza * 0.71)
		for j in 8:
			var v: float = j / 7.0
			var wlokno: float = cos(7.7 * v + 5.3 * q + kod)
			var pos: Vector2 = pts[i] + os * szerokosc * (k * (0.5 - v) + 0.032 * wlokno * dyfuzja)
			var odb: float = (1 - smoothstep(0.0, 0.4, absf(v - skos))) * (0.18 + 0.14 * iskra)
			var sw: float = 0.86 + odb + 0.078 * wlokno
			var barwa: Color = pigment * Color(sw + 0.11 * q, sw + 0.039 * dyfuzja, sw + 0.081 * (1 - q))
			var brzeg: float = smoothstep(0, 0.17, dyfuzja) * smoothstep(0, 0.095, minf(v, 1 - v))
			xy.append(pos)
			uv.append((pole.position + Vector2(q, v) * pole.size) / atlas.get_size())
			barwy.append(Color(barwa, zycie * brzeg * (0.88 + 0.12 * dyfuzja)))
	_trasa(xy, uv, barwy, n, 8, atlas)


## Skradziony wdech. Skała z areny 09 i Szeptucha biorą wspólny
## oddech. W największym kłębie przez chwilę widać odbicie ust.
## Ostatni strumień wpada między nadgarstek i wyszczerbione lustro.
func _wdech() -> void:
	var szczeka: Vector2 = (B("glowa") - B("oko")).normalized()
	var usta: Vector2 = B("oko") + Vector2(9, 21).rotated(szczeka.angle() - PI)
	var szklo: Vector2 = A("rekwizyt")
	var reka: Vector2 = A("dlon")
	var skala := Vector2(491, 374)
	var szron: float = w(g1 - 20, chwyt, h3 + 15, 281)
	var zassanie: float = w(wyrzut - 5, h1, h3, h3 + 27)
	var cisza: float = w(h1, h2, 256, 285)
	var zwarcie: float = puls(h1, 5) + puls(h2, 5) + puls(h3, 5)
	var gest: float = puls(g1, 8) + puls(g2, 8) + puls(chwyt, 9)
	if not przod:
		blask(skala, 431, 242, ton("7d89a9", 0.57 * szron), -0.26)
		blask(szklo, 294, 365, ton("78486c", 0.64 * szron))
		_odblysk(690 + 237 * e(h1, h3), 717, szron, 0.05, 174)
		for j in 4:
			var ciag: float = w(g1 + 8 * j, chwyt, h1 + 4 * j, h3 + 6)
			var q: float = e(g1 + j * 7, wyrzut)
			var z: Vector2 = skala.lerp(reka, q)
			var p: Vector2 = skala.lerp(reka, e(wyrzut - 4, h2 + 5 * j))
			var pts: PackedVector2Array = _luk(p, p.lerp(z, 0.42) + Vector2(9, -216 + 71 * j) * q, p.lerp(z, 0.68) + Vector2(17, 91 * cos(j + f * 0.046)) * q, z, 32)
			_para(pts, (137 + 67 * j) * q, ciag * 0.46, ton("91accb"), j + 321)
		# Na drogę spada para ze skali skały, pełznie po niej za dłonią Zmory.
		for i in 6:
			var q: float = fposmod(f * 0.0058 + r(i + 61), 1)
			var pos := Vector2(216 + 1077 * q, 703 + 28 * sin(i) - 53 * q * q)
			olej(1, pos, Vector2(243 + r(i + 172) * 317, 103 + 41 * cos(i)), -0.17 * q, 0.27 * sin(q * PI) * szron, SR, ton("8798ac"))
	else:
		_szkliwo(w(g1 - 20, g1, h3 + 25, 279), gest + zwarcie, 0.09)
		blask(usta, 86, 60, ton("dcdeeb", 0.52 * zassanie))
		blask(B("piers"), 155, 173, ton("1a1323", 0.72 * cisza))
		blask(A("oko"), 69, 33, ton("efe2bf", puls(h3 + 5, 10) * 0.72))
		# Niedokończona inkantacja. Ze zwiotczałych palców zsuwa się kwiat.
		var znak: Vector2 = B("rekwizyt")
		var tli: float = w(g2 - 15, chwyt, h1 - 3, h1 + 8)
		var q: float = u(h1, h3 + 19)
		var kwiat: Vector2 = znak + Vector2(99 * q + 36 * sin(q * 7), -42 * q)
		kwiat.y = lerpf(kwiat.y, 732, q * q)
		olej(2, kwiat, Vector2(56, 83), -0.32 + 3.8 * q, w(g2 - 18, chwyt, 252, 285), SR, ton("fbd580").lerp(ton("58455f"), e(h1, h2)), 1)
		blask(znak, 131, 109, ton("ffac39", tli * 0.64))
		for j in 7:
			var t: float = u(h1 + r(j + 91) * 7, h3 + r(j + 39) * 34)
			var p: Vector2 = znak.lerp(Vector2(257 + 341 * r(j + 89), 736 + 13 * sin(j)), t * t)
			p += Vector2(69 * sin(j), -95 * r(j + 65)) * sin(t * PI)
			olej(6, p, Vector2(13, 37), 9 * t + j, sin(t * PI), SR, ton("a89578"), 1)
		var suchosc: PackedVector2Array = _luk(usta - Vector2(16, 2), usta + Vector2(2, 4), usta + Vector2(3, -6), usta + Vector2(7, 0), 8)
		impasto(suchosc, 8.1, ton("150b17", cisza), ton("281630", cisza), ton("967689", cisza), 63, 1.6)
		# Przyciemnienie pod włóknami i chłodna wilgoć na górnej wardze.
		blask(usta + Vector2(-4, 3), 24, 14, ton("2c1025", cisza * 0.69), 0.11)
		olej(9, usta, Vector2(27, 21), 0.24, cisza, SR, ton("90617d"))
		var lin: PackedVector2Array = _luk(usta - Vector2(13, 3), usta + Vector2(-8, -8), usta + Vector2(1, -3), usta + Vector2(7, -6), 13)
		impasto(lin, 3.8, ton("52172c", cisza * 0.48), ton("c9969b", cisza * 0.52), ton("eee0d5", cisza * 0.7), 141, 2.5)
		# Ostatni strzęp trzyma się wargi aż do drugiego ściśnięcia.
		# Puszcza najpierw przy ustach i dopiero potem zwija się w lustrze.
		var ostatni: float = w(chwyt - 5, wyrzut, h2 + 5, h3 + 3)
		var odlacz: float = e(h2 + 1, h3)
		var chwila: float = e(chwyt - 9, h3)
		var szczyt: Vector2 = tor(0, chwila, usta, reka.lerp(szklo, e(h2 - 8, h3)))
		szczyt.y -= 63 * sin(chwila * PI)
		var pod: Vector2 = usta.lerp(szczyt, odlacz)
		var ruch: float = maxf(0, sin(chwila * PI))
		var krzywa: PackedVector2Array = _luk(pod, pod.lerp(szczyt, 0.37) + Vector2(33, 38 + 18 * sin(f * 0.12)) * ruch, pod.lerp(szczyt, 0.62) + Vector2(-61, -91) * ruch, szczyt, 26)
		_para(krzywa, 46 + 43 * ruch, 0.77 * ostatni, ton("cecee6"), 381)
		impasto(krzywa, 18 + 7 * ruch, ton("44394e", ostatni * 0.42), ton("a496ae", ostatni * 0.46), ton("e4e6da", ostatni * 0.69), 286, 2.71)
		olej(1, pod + Vector2(22, 3), Vector2(-61, 43), -0.24, ostatni * 0.78, SR, ton("c6c5dc"))
	# Strumień cofa się od najdalszego brzegu. Trzy osobne zagęszczenia
	# dochodzą do dłoni w rytmie wydechu i znikają pod palcami.
	for i in range(int(przod), 9, 2):
		var j: int = 317 + i * 91
		var b: float = r(j + 80)
		var at: float = h1 + 18 * (i % 3)
		var start: float = g2 + 13 + 37 * b
		var q: float = u(at - 43, at)
		var front: float = e(start, wyrzut - 12)
		var ogon: float = e(at - 27, at + 7)
		var wys: float = w(start - 9, wyrzut - 12, at - 5, at + 10)
		if wys < 0.004:
			continue
		var do_szkla: Vector2 = reka.lerp(szklo, e(h1 - 2, h3))
		var od: Vector2 = tor(0, ogon, usta, do_szkla)
		var do_p: Vector2 = tor(i % 3, q, usta, do_szkla)
		do_p += (1.0 - q) * front * Vector2(106 + 84 * b, -117 + 101 * sin(i))
		var faza: float = i * 1.71 + f * 0.066
		var a: float = (0.32 * front + 0.68 * sin(PI * q)) * (1 - 0.44 * zwarcie)
		var g: Vector2 = od.lerp(do_p, 0.38) + Vector2(-42, -119 + 135 * sin(faza)) * a
		var h: Vector2 = od.lerp(do_p, 0.71) + Vector2(62, 184 * cos(faza)) * a
		var droga: PackedVector2Array = _luk(od, g, h, do_p, 32)
		_para(droga, (117 + 145 * b) * a * (1 if i % 3 else -1), wys * (0.69 if przod else 0.47), ton("c2d7e7" if i % 3 else "a386ac"), j)
		olej(1, do_p, Vector2(-136, 108) * a, 0.21 * sin(faza), wys * 0.74, SR, ton("d3c8d3"))
		if i == 5:
			_portret(portret, do_p, Vector2(117, 128), -0.22 * a, oko_uv, 1.3, wys * a * 0.71)
		for k in 6:
			var t: float = fposmod(0.013 * f + r(j + k), 1)
			var pos: Vector2 = od.bezier_interpolate(g, h, do_p, t)
			pos += Vector2(15 * sin(k), 59 * cos(j + k)) * a
			olej(2, pos, Vector2(8, 13) * a, t * 7 + k, wys * sin(PI * t), SR, ton("97b6c8"))
	if przod:
		var a: float = w(h2 - 4, h3, h3 + 29, 283)
		var blask_szkla: float = w(g2 + 7, wyrzut, h3 + 25, 279)
		var kat_szkla: float = A("druga").direction_to(szklo).angle() + 0.81
		olej(2, szklo, Vector2(51, 59), kat_szkla, blask_szkla * (0.65 + 0.27 * zwarcie), SR, ton("bdd4e0"))
		olej(1, szklo, Vector2(45, 50), -0.61, a * 0.79)
		_portret(portret, szklo, Vector2(35, 44), -0.44, oko_uv + Vector2(0.001,-0.005), 1.0, a)
		blask(szklo, 135, 101, ton("dee5dc", puls(h3 + 2, 6) * 0.83))


## Mrocznica. Środek tułowia pozostaje nieruchomy, a oba skrzydła
## składają się ze zwłoką na zewnętrznym brzegu i przy dolnych płatach.
func _cma(p: Vector2, dl: float, kat: float, j: int, ile: float, zegar: float, zloz: float = 0.0) -> void:
	if ile < 0.005 or dl < 2:
		return
	var atlas: Texture2D = _paleta[8]
	var pole: Rect2 = _wycinki[84]
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var faza: float = zegar * (0.29 + 0.17 * r(j + 453)) + j * 4.23
	var przechyl: float = 0.25 * sin(0.093 * zegar + j * 4.11)
	for i in 15:
		var x: float = i / 14.0
		var od: float = x - 0.516
		var bok: float = signf(od)
		var os: float = maxf(0, absf(od) - 0.069)
		for k in 8:
			var y: float = k / 7.0
			var fal: float = 0.56 + 0.54 * cos(faza - os * 1.76 - y * 0.71 + bok * 0.22)
			# Zgięcie zaczyna się na zawiasie, zewnętrzna część
			# dogania je z opóźnieniem. Dolne skrzydło chowa się ostatnie.
			var lag: float = smoothstep(0.53, 0.79, y)
			var klap: float = lerpf(fal, 1.43, zloz) + bok * przechyl
			var nasada: float = lerpf(0.56 + 0.49 * cos(faza - y * 0.52), 1.42, zloz) + bok * przechyl
			var m: float = 0.58 * cos(nasada) + 0.42 * cos(klap)
			var szew: float = 0.052 * os * lag * sin(faza - 0.66 - os)
			var lok := Vector2(od + bok * os * (maxf(0.11, m) - 1.0), y - 0.49 - 0.34 * os * sin(klap) + szew)
			xy.append(p + (lok * dl).rotated(kat + przechyl))
			uv.append((pole.position + Vector2(x, y) * pole.size) / atlas.get_size())
			var lsni: float = 0.27 * maxf(0, sin(klap + 9 * os + 3.7 * y + j)) * smoothstep(0.0, 0.21, os)
			var sw: float = 0.57 + 0.36 * m + 0.096 * sin(faza * 0.43 + j * 1.82) * bok - 0.08 * lag
			var zar: float = smoothstep(0.08, 0.39, os) * (1.0 - lag) * (0.18 + 0.07 * cos(j))
			barwy.append(Color(sw + lsni + zar, sw * 0.97 + lsni, 0.91 * sw + 0.19 + 0.51 * lsni, ile))
	_trasa(xy, uv, barwy, 15, 8, atlas)


## Powieka jest częścią wzoru skrzydła. Przy mrugnięciu przylega
## do tęczówki. Skrajne łuski zamykają się z mniejszym poślizgiem.
func _oko(grzbiet: Vector2, rozwin: float, mrug: float, kat: float) -> void:
	if rozwin < 0.005:
		return
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var atlas: Texture2D = _paleta[8]
	var pole: Rect2 = _wycinki[83]
	var rozmiar := Vector2(115 + 53 * rozwin, 137)
	for i in 20:
		var x: float = i / 19.0
		for j in 17:
			var y: float = j / 16.0
			var p := Vector2(x, y)
			var lok: Vector2 = p - Vector2(0.466, 0.507)
			var skos: float = 0.19 * lok.x
			var zmarszczka: float = 1 - smoothstep(0.12, 0.54, absf(lok.y + skos))
			var m: float = 1.0 - (1.0 - mrug) * (0.41 + 0.59 * zmarszczka)
			var ramie: Vector2 = Vector2(lok.x, (lok.y + skos) * m - skos)
			var sv: float = 0.91 + 0.11 * sin(7.5 * y - 4.0 * x + 0.77) - 0.19 * (1 - mrug) * zmarszczka
			var blik: float = exp(-24.0 * pow((x - 0.46) + 0.17 * sin(0.054 * f), 2)) * zmarszczka * mrug
			xy.append(grzbiet + (ramie * rozmiar).rotated(kat))
			uv.append((pole.position + p * pole.size) / atlas.get_size())
			barwy.append(Color(sv + 0.19 * blik, sv + 0.15 * blik, sv + 0.05, rozwin))
	_trasa(xy, uv, barwy, 20, 17, atlas)


func _skrzydla() -> void:
	var oko: Vector2 = B("oko")
	var gora: Vector2 = A("piers")
	var rozwin: float = w(g1 - 20, chwyt, h2, h3 + 38)
	var az: float = (gora - A("brzuch")).angle() + 1.66
	var grzbiet: Vector2 = gora + Vector2(132, 17).rotated(az)
	var mrok: float = w(g2, wyrzut, h3 + 24, 283)
	var sen: float = w(h1 - 1, h3 + 8, 255, 285)
	var opad: float = e(h3 - 4, h3 + 15)
	var zegar: float = f - 0.94 * maxf(0, f - h3)
	var mrug: float = 1.0 - 0.8 * puls(g2, 4) - 0.82 * puls(h3 + 6, 8)
	if not przod:
		blask(oko + Vector2(156, 95), 538, 384, ton("5f537a", 0.52 * mrok))
		blask(grzbiet, 262, 262, ton("a1684a", rozwin * 0.51))
		_odblysk(1116 - 602 * e(chwyt, h2), 510, mrok, 0.38, 25)
		# Pył odkleja się od korzeni nad czaszką i przechodzi w łuskę ćmy.
		olej(1, Vector2(1007, 497), Vector2(-638, 253), -0.16, mrok * 0.27, SR, ton("b5b79e"))
	else:
		blask(A("oko"), 47, 21, ton("ffd091", rozwin * 0.57 * mrug))
		blask(A("dlon"), 136, 87, ton("c8895e", rozwin * 0.54))
		blask(grzbiet, 127, 104, ton("f79f58", rozwin * 0.48))
		_oko(grzbiet, rozwin, mrug, 1.19 + az)
		blask(grzbiet - Vector2(7, 9), 30, 29, ton("ffe3ad", 0.47 * mrug * rozwin))
		blask(oko, 92, 63, ton("a46d52", 0.49 * sen))
		var cien: PackedVector2Array = _luk(oko + Vector2(-17, -2), oko + Vector2(-7, 6), oko + Vector2(7, 5), oko + Vector2(13, -3), 8)
		impasto(cien, 6.7 * opad, ton("140f20", sen), ton("452039", sen), ton("8a574d", sen), 73, 1.77)
	# Najmniejsze owady odbijają się od dłoni Bartnika, druga część
	# wpada w dużą falę znad korzeni. Po zaśnięciu opadają na ziemię.
	for i in range(int(przod), 46, 2):
		var j: int = 118 + i * 79
		var b: float = r(j + 96)
		var start: float = g2 + 16 + 53 * b
		var kon: float = h1 + 33 * r(j + 634)
		var alfa: float = w(start, start + 13, 245 + 27 * b, 286)
		if alfa < 0.005:
			continue
		var q: float = e(start, kon)
		var dryf: float = e(h3 + 8 * b, 262 + 17 * b)
		var theta: float = 11 * r(j) + zegar * (0.041 + 0.028 * b)
		var gniazdo: Vector2 = (B("dlon") if i % 4 == 2 else oko + Vector2(-78, 42))
		var prom: float = 49 + r(j + 77) * 168
		var torus: Vector2 = gniazdo + Vector2(prom * cos(theta), prom * 0.83 * sin(theta) + 24 * cos(theta * 1.61))
		var p: Vector2 = tor(i % 3, q, grzbiet, torus)
		p += Vector2(49 * sin(theta * 1.68), 141 * sin(theta + j) - 17) * sin(q * PI)
		p = p.lerp(Vector2(165 + r(j + 231) * 729, 712 + 46 * b), dryf)
		p.x += sin(dryf * PI) * 89 * sin(theta * 1.2 + 13 * dryf)
		var kat: float = -1.29 + 0.67 * cos(theta) + q * sin(theta) * 1.7 + 4.9 * dryf
		var dl: float = (21 + 76 * b * b) * (1.0 if przod else 0.58)
		if not przod:
			var cien: Vector2 = Vector2(p.x - 56, 741 + 13 * sin(j))
			blask(cien, dl * 1.16, dl * 0.35, ton("170f1c", mrok * alfa * 0.43))
			olej(4, cien, Vector2(dl * 1.54, dl * 0.41), 0.13 * sin(i), mrok * alfa * (0.27 + 0.27 * dryf), SR, ton("100f1f"))
		_cma(p, dl, kat, j, alfa * (0.9 if przod else 0.62), zegar, dryf * 0.51)
	if not przod:
		return
	for j in 3:
		var traf: float = h1 + 18 * j
		var q: float = e(chwyt + j * 16, traf)
		var a: float = w(chwyt - 4 + j * 16, chwyt + 8 + j * 16, 256, 285)
		var skron: Vector2 = oko + Vector2(-41 + 22 * j, -13 + 7 * j)
		var p: Vector2 = tor(j, q, grzbiet, skron) + Vector2(0, -117 + j * 104) * sin(q * PI)
		var dl: float = 26 + 126 * sin(q * PI) + 22 * q
		blask(skron, 121, 71, ton("ffd399", 0.66 * puls(traf, 5)))
		blask(skron + Vector2(1, 4), 35, 18, ton("1a0e17", a * e(traf - 5, traf + 3) * 0.79), -0.37)
		_cma(p, dl, -1.24 + j * 0.48 + 0.66 * sin(q * 9), 19 + j, a, minf(f, traf + 9), 0.28 * e(traf, traf + 6) + 0.72 * opad)
		for k in 17:
			var l: int = k + 121 * j
			var pylenie: float = u(traf, traf + 31 + 32 * r(l + 64))
			var poz: Vector2 = skron + Vector2((r(l) - 0.57) * 196, -59 * r(l + 82) + 269 * pylenie) * pylenie
			olej(3, poz, Vector2(4, 9) * (0.5 + r(l + 39)), k + 11 * pylenie, sin(pylenie * PI), SR, ton("f7c997"))


## Krosno. Przeguby na malaturze oraz początek nici są liczone tym
## samym przekształceniem. Najpierw schodzi nadgarstek, potem palce.
func _palec(uv: Vector2, dlon: int, baza: Vector2, rozmiar: float, kat: float, zgin: float) -> Vector2:
	var bok: float = -1.0 if dlon == 0 else 1.0
	var od: Vector2 = uv - SR
	var sila: float = smoothstep(0.17, 0.79, uv.y)
	var kier: float = -0.058 if dlon == 0 else 0.067
	od.x += sila * (zgin * kier + 0.012 * sin(f * 0.149 + uv.x * 8))
	od.y -= sila * zgin * (0.057 + 0.047 * cos(uv.x * 7))
	od.x *= bok
	return baza + od.rotated(kat) * rozmiar


func _dlon(dlon: int, baza: Vector2, wiel: float, kat: float, zgin: float, alfa: float) -> void:
	if alfa < 0.003 or przod:
		return
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var atlas: Texture2D = _paleta[8]
	var pole: Rect2 = _wycinki[85 + dlon]
	for i in 21:
		for k in 23:
			var v := Vector2(i / 20.0, k / 22.0)
			xy.append(_palec(v, dlon, baza, wiel, kat, zgin))
			uv.append((pole.position + v * pole.size) / atlas.get_size())
			var posw: float = 0.69 + 0.16 * sin(2.94 * v.y - 0.36) + 0.24 * zgin * v.y
			# Czerwień od sznura na pierwszym zgięciu. Uparcie
			# przywiera do tej samej kostki nawet po obrocie ręki.
			var p1 := Vector2(0.308, 0.659) if dlon == 0 else Vector2(0.409, 0.554)
			var p2 := Vector2(0.469, 0.591) if dlon == 0 else Vector2(0.363, 0.495)
			var d1: float = minf(v.distance_to(p1), v.distance_to(p2))
			var nap: float = (1 - smoothstep(0.0, 0.131, d1)) * (0.32 + 0.41 * zgin)
			var kosci: float = 0.11 * sin(13 * v.x + 5.1 * v.y - 0.73 * zgin)
			var sw: float = posw + kosci - 0.05 * zgin
			barwy.append(Color(sw + 0.43 * nap, sw * 0.93, 0.89 + 0.56 * kosci - 0.2 * nap, alfa * smoothstep(0.018, 0.28, v.y)))
	_trasa(xy, uv, barwy, 21, 23, atlas)


func _nic(pazur: Vector2, kotwa: Vector2, luz: float, alfa: float, kod: int, scieg: float) -> void:
	if alfa < 0.004 or pazur.distance_squared_to(kotwa) < 14:
		return
	var s: float = -1 if kod % 2 else 1
	var od: Vector2 = kotwa - pazur
	var bok: Vector2 = od.orthogonal().normalized()
	var p: PackedVector2Array = PackedVector2Array()
	var krawedz := PackedVector2Array()
	for i in 73:
		var t: float = i / 72.0
		var szarp: float = sin(t * 19 - f * 0.27 + kod * 17) * 0.046
		var nap: float = 0.08 + 0.92 * luz
		var luk: float = sin(PI * t)
		var zas: float = 43 * sin(6.7 * t + 0.85 * cos(kod + f * 0.068)) + 18 * cos(11 * t + kod)
		var ruch: Vector2 = bok * (zas + 71 * szarp) * s + Vector2(17, 71 + 23 * sin(11 * t))
		var punkt: Vector2 = pazur + od * t + ruch * nap * luk
		p.append(punkt)
		var petla: float = sin(t * 36 + kod + 1.53 * cos(t * 13 + kod)) * 0.36
		krawedz.append(punkt + bok * scieg * (0.51 + petla) * luk * s)
	impasto(p, scieg, ton("200e24", alfa), ton("8b2f3a", alfa), ton("f39b78", alfa), 591 + kod, 2.4)
	if scieg > 4:
		var b: float = alfa * (0.68 - 0.21 * luz)
		impasto(krawedz, 2.58, ton("3a1522", b), ton("9c3d43", b), ton("f9a780", b * 0.86), 324 + kod, 2.58)
	if scieg > 6:
		olej_po_linii(9, p, (27 + 37 * luz) * s, alfa * 0.76, true, ton("d57077"))
	# Zgrubienia pozostają przy przędzy. Pojedynczy błysk schodzi po niej
	# wzdłuż skrętu podczas szarpnięcia i zastyga po dociągnięciu supła.
	for i in 5:
		var k: int = 5 + floori(r(711 + i * 31 + kod) * 62)
		var odb: float = exp(-pow((k - 64 * (1.0 - luz)) / 12.0, 2))
		var kat: float = (p[k + 1] - p[k - 1]).angle()
		olej(9, p[k], Vector2(17, 8) * (0.6 + 0.58 * r(k)), kat, alfa * (0.55 + odb * 0.44), SR, ton("f39985"))


func _krosno() -> void:
	# Szkielet celu zwalnia uchwyty w 66% odcinka pozostałego po h3.
	var zerwij: float = roundf(h3 + (288 - h3) * 0.66)
	var mrok: float = w(g1 - 20, chwyt, zerwij, 285)
	var sila: float = w(g1 - 20, g1, zerwij, zerwij + 9)
	var szarp: float = puls(h1, 5) + puls(h2, 4) + puls(h3, 5)
	var zastyg: float = w(h2 - 3, h3, zerwij, zerwij + 5)
	var wyjscie: float = e(zerwij, 285)
	var szyja: Vector2 = B("glowa").lerp(B("piers"), 0.39)
	var stawy := [B("dlon"), B("druga"), szyja]
	if not przod:
		blask(Vector2(452, 226), 531, 517, ton("5e5878", mrok * 0.61))
		blask(A("dlon"), 313, 269, ton("9f3248", sila * 0.41))
		_odblysk(421, 463, mrok, 0.58 + 0.38 * szarp, 119)
		# Cień zgiętych palców wyprzedza ich ruch na ziemi.
		olej(5, T + Vector2(-74, 11), Vector2(-321, 83), -0.12, mrok * 0.71, SR, ton("251126"))
		olej(6, T + Vector2(226, 4), Vector2(413, 129), 0.067, mrok * 0.56, SR, ton("150b1b"))
	else:
		blask(A("dlon"), 114, 94, ton("c65049", sila * 0.52))
		blask(A("druga"), 93, 72, ton("b86b64", sila * 0.42))
		blask(B("oko"), 71, 34, ton("bfc7da", zastyg * 0.67), -0.21)
		olej(9, A("dlon"), Vector2(43, 74), 0.21 * cos(f * 0.12), sila)
		olej(9, A("druga"), Vector2(62, 41), -0.24, sila * 0.89)
	for j in 2:
		var poz: float = e(g2 - 13 + 13 * j, wyrzut - 6)
		var nad: float = w(g2 - 13 + 13 * j, wyrzut - 12, zerwij + 3, 285)
		var kontakt: float = h2 if j == 0 else h1
		var wykrok: float = puls(kontakt - 3, 7)
		var skurcz: float = 0.41 * puls(chwyt + 7 * j, 6) + e(kontakt - 1, kontakt + 11) + 0.27 * puls(h3, 6)
		var s: float = -1 if j == 0 else 1
		var baza := Vector2(448 + s * (223 + 43 * (1 - poz)), -154 + 288 * poz + (17 if j == 1 else 0))
		baza += Vector2(s * (14 * skurcz - 57 * wyjscie), 34 * wykrok - 37 * skurcz - 132 * wyjscie + 7 * sin(f * 0.066 + 2.4 * j))
		var kat: float = s * (-0.21 + 0.25 * skurcz - 0.31 * wyjscie + 0.06 * sin(f * 0.08))
		var dl: float = 278 + j * 54 + 17 * poz
		var pazur: Vector2 = _palec(Vector2(0.308, 0.659) if j == 0 else Vector2(0.409, 0.554), j, baza, dl, kat, skurcz)
		if not przod:
			var z: Vector2 = A("dlon" if j == 1 else "druga")
			var kon: Vector2 = tor(1, e(g1 + 4 * j, chwyt + 8 * j), z, pazur)
			var pocz: Vector2 = z.lerp(kon, e(wyrzut + j * 11, h3))
			var pom: Vector2 = pocz.lerp(kon, 0.31) + Vector2(-47, -156 + 33 * sin(f * 0.06))
			var osnowa: PackedVector2Array = _luk(pocz, pom, kon + Vector2(136, 88 - 74 * j), kon, 29)
			var a: float = w(g1, g2 + 11, wyrzut - 2, h2 + 18)
			olej_po_linii(9, osnowa, -123 + 35 * j, a * 0.52)
			impasto(osnowa, 8.3, ton("210b1b", a), ton("793147", a), ton("ee8466", a), j * 51, 2)
			olej(7, baza - Vector2(s * 30, 106), Vector2(364 * s, 402), -0.22 * s, nad * 0.7, SR, ton("877b98"))
			_dlon(j, baza, dl, kat, skurcz, nad)
			blask(pazur, 99, 73, ton("c44a54", nad * 0.59))
		# W uchwycie małego palca zostaje krótsza nitka. Druga
		# rozkręca się i chwyta pod gardłem dopiero po obu rękach.
		for k in 4:
			if przod != (k == 1 or k == 3):
				continue
			var id: int = 1 - j if k < 2 else 2
			var traf: float = h1 + 18 * id
			var staw: Vector2 = stawy[id]
			var palec: Vector2 = pazur
			if j == 0 and k >= 2:
				palec = _palec(Vector2(0.469, 0.591), j, baza, dl, kat, skurcz)
			var lot: float = e(wyrzut - 11 + 4 * k, traf)
			var zer: float = e(zerwij + k * 0.51, zerwij + 8 + 4 * j)
			var luz: float = (1.0 - e(traf - 16, traf + 8)) + zer * 0.87
			var cel: Vector2 = staw + Vector2(10 * sin(k * 5 + j), 9 * cos(k * 3 - j))
			var pocz: Vector2 = palec.lerp(cel, lot * (1 - zer))
			pocz += Vector2(58 * cos(k + j * 3), 24) * (sin(lot * PI) + sin(zer * PI))
			_nic(palec, pocz, luz, nad * (1.0 - zer) * (0.64 + 0.36 * moc), 79 * j + k, 7.3 if k == 1 else 4.7)
	if not przod:
		return
	for j in 3:
		var traf: float = h1 + 18 * j
		var staw: Vector2 = stawy[j]
		var petla: float = w(traf - 4, traf + 5, zerwij, zerwij + 7)
		var obwod: float = (67 if j < 2 else 86) * (1.0 - 0.19 * puls(traf + 4, 6))
		var kat: float = (0.59 - 0.67 * j) * e(traf, traf + 9)
		blask(staw + Vector2(-4, 5), obwod * 0.59, obwod * 0.31, ton("260d1d", petla * 0.88), kat)
		olej(9, staw, Vector2(obwod, obwod * 0.76), kat, petla)
		blask(staw, 84, 79, ton("ef9071", 0.36 * petla + 0.43 * puls(traf + 2, 6)))
		for k in 13:
			var l: int = 153 * j + k
			var zer: float = u(zerwij + 3 * r(l), 279 + r(l + 321) * 7)
			var p: Vector2 = staw + Vector2(377 * (r(l + 58) - 0.5), 316 * zer - 271 * r(l + 763)) * zer
			olej(9, p, Vector2(12 + r(l + 52) * 32, 9.0), k + 5 * zer, sin(zer * PI), SR, ton("df7d63"))


## W nadłamanej krawędzi szkła słońce odbija się dwiema drogami.
## Jaśniejszy refleks zewnętrzny prowadzi zarys, ciemniejsza smuga
## w środku przechodzi przez odbicie bez zmiany jego proporcji.
func _srebro(p: Vector2, rozmiar: Vector2, kat: float, ile: float, zar: float, kod: int, kolor: Color) -> void:
	var atlas: Texture2D = _paleta[8]
	var pole: Rect2 = _wycinki[82]
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var blizna: float = 0.19 * sin(1.48 * kat + kod) + 0.05 * cos(0.061 * f + 2.4 * kod)
	for i in 23:
		for j in 23:
			var v := Vector2(float(i) / 22, float(j) / 22)
			var pos: Vector2 = p + ((v - SR) * rozmiar).rotated(kat)
			var skos: float = v.y + 0.73 * v.x + 0.016 * cos(11 * v.x + 3.8 * v.y)
			var glebszy: float = 1 - smoothstep(0.02, 0.27, absf(skos - 0.69 - blizna))
			var refleks: float = 1 - smoothstep(0.0, 0.083, absf(skos - 0.87 + blizna))
			var polysk: float = 0.21 * cos(8 * v.x + 11 * v.y - 4.4 * kat)
			var b: float = 0.86 + 0.3 * glebszy + polysk * 0.53
			var lacz: float = 0.31 * refleks + 0.18 * zar * (glebszy + refleks)
			var tonacja: Color = kolor * Color(b + lacz, b + lacz * 0.96, b + 0.17 * v.y + 0.49 * lacz)
			xy.append(pos)
			uv.append((pole.position + v * pole.size) / atlas.get_size())
			barwy.append(Color(tonacja, ile))
	_trasa(xy, uv, barwy, 23, 23, atlas)
	var porys: PackedVector2Array = _luk(Vector2(0.08, 0.86), Vector2(0.11, 0.68), Vector2(0.16, 0.61), Vector2(0.14, 0.39), 12)
	for k in porys.size():
		porys[k] = p + ((porys[k] - SR) * rozmiar).rotated(kat)
	var a: float = ile * (0.29 + 0.42 * zar) * smoothstep(63, 180, rozmiar.y)
	impasto(porys, 3.8, ton("693e57", a), ton("c89279", a), ton("ffe4b2", a), kod * 11 + 209, 1.71)


## Druga strona szkła. Każdy ostry fragment inaczej załamuje twarz,
## płaszcz i dłoń Strażniczki. Przy obrocie przesuwa się także refleks.
func _tafla(p: Vector2, wiel: Vector2, kat: float, ile: float, zar: float, nr_szkla: int) -> void:
	if ile < 0.006 or wiel.length_squared() < 9:
		return
	var obrot: float = sin(kat * 2.4 + nr_szkla * 0.87)
	var ksztalt: Vector2 = wiel * Vector2(0.82 + 0.18 * obrot, 1)
	var barwa: Color = ton("acb3db").lerp(ton("ffbc8f"), zar)
	var odb: Vector2 = oko_uv
	if nr_szkla == 1:
		odb = dlon_uv
	elif nr_szkla == 2:
		odb = piers_uv
	odb.x += 0.051 * obrot
	var sw: Vector2 = p + (Vector2(obrot, -0.75 * obrot) * ksztalt * 0.23).rotated(kat)
	_srebro(p, ksztalt, kat, ile, zar, nr_szkla, barwa)
	_portret(portret, p, ksztalt * Vector2(0.78, 0.55), kat, odb, 1.24 + 0.32 * obrot, ile * (0.77 - 0.45 * zar))
	blask(sw, ksztalt.x * 0.58, ksztalt.y * 0.19, ton("ffbc7a", ile * (0.26 + 0.54 * zar)), kat - 0.59)
	var a: Vector2 = p + (ksztalt * Vector2(-0.43, 0.39)).rotated(kat)
	var b: Vector2 = p + (ksztalt * Vector2(0.28, -0.45)).rotated(kat)
	impasto(_luk(a, p.lerp(a, 0.53) + Vector2(11, -7), sw, b, 11), 9 + 12 * zar, ton("5c405c", ile * 0.34), ton("f9b17c", ile * 0.34), ton("ffefb5", ile * 0.77), 315 + nr_szkla, 1.72)


func _zwrot(zrodlo: Vector2, cel: Vector2, q: float, szer: float, ile: float, id: int, zlam: float) -> void:
	if ile < 0.004:
		return
	var czolo: Vector2 = tor(id, q, zrodlo, cel)
	var odw: float = maxf(0, q - 0.41)
	var ogon: Vector2 = tor(id, odw, zrodlo, cel)
	czolo.y += zlam * sin(q * PI)
	ogon.y += zlam * sin(odw * PI)
	var os: Vector2 = ogon.direction_to(czolo)
	var garb: Vector2 = os.orthogonal() * sin(f * 0.19 + id * 4) * 34
	var pts: PackedVector2Array = _luk(ogon, ogon.lerp(czolo, 0.34) + garb, ogon.lerp(czolo, 0.79) - garb * 1.61, czolo, 33)
	blask(czolo, szer * 1.37, szer, ton("ef722a", ile * 0.76))
	var rozbieg: float = smoothstep(1, szer * 1.1, ogon.distance_to(czolo))
	olej_po_linii(2, pts, szer * 1.33 * rozbieg, ile * rozbieg, true, ton("ffcca9"), 4)
	impasto(pts, szer * 0.13 * rozbieg, ton("761b23", ile * 0.21), ton("eb552e", ile * 0.33), ton("ffe696", ile * 0.44), id * 41, 2.29)
	olej(2, czolo, Vector2(szer, szer * 0.81), os.angle() + 0.76, ile, Vector2(0.58, 0.42), Color.WHITE, 4)
	blask(czolo, szer * 0.58, szer * 0.44, ton("ffe485", ile * 0.79))
	for k in 8:
		var j: int = k + 73 * id
		var m: float = fposmod(r(j) + f * 0.031, 1.0)
		var p: Vector2 = czolo.lerp(ogon, m) + os.orthogonal() * (r(j + 945) - 0.47) * m * szer
		olej(2, p, Vector2(7, 23), os.angle() - 0.9 + 0.58 * sin(k), ile * sin(m * PI), SR, ton("ffc394"), 4)


func _lustro() -> void:
	var reka: Vector2 = B("dlon")
	var szklo: Vector2 = A("rekwizyt")
	var plecy: Vector2 = B("piers") - Vector2(63, 23)
	var od: float = w(g1 - 20, chwyt, h3 + 5, 273)
	var powrot: float = w(h1, h3 - 10, h3 + 8, 262)
	var odb: float = puls(h1, 5) + puls(h2, 6) + puls(h3 - 10, 4)
	var portal: Vector2 = Vector2(242, 419) + Vector2(-86, 24) * powrot
	var cios: float = w(h3 - 4, h3 + 2, h3 + 11, 268)
	var tarcze := [Vector2(939, 234), Vector2(858, 361), Vector2(926, 544)]
	var wielkosci := [Vector2(147, 203), Vector2(249, 253), Vector2(166, 289)]
	if not przod:
		blask(szklo, 249, 317, ton("605b89", od * 0.67))
		blask(plecy, 238, 279, ton("ed7335", cios * 0.81))
		_odblysk(891, 386, od, 0.19 + 0.68 * odb, 339)
		_odblysk(279, 314, powrot, 0.65 + 0.33 * cios, 851)
		# Wyrwa otwiera się w miejscu ucha śpiącego olbrzyma z płótna.
		var odchylenie: float = -0.49 - 0.14 * sin(0.048 * f)
		_tafla(portal, Vector2(248, 415) * (0.41 + 0.61 * powrot), odchylenie, powrot, puls(h3 - 8, 5), 3)
		olej(1, portal + Vector2(18, 123), Vector2(308, 129), 0.27, powrot * 0.36, SR, ton("bd8c81"))
		olej(2, Vector2(portal.x + 38, 739), Vector2(307, 87), 0.12, powrot * 0.33, SR, ton("ab7772"))
	else:
		_szkliwo(w(g1 - 20, g1, h3 + 2, 257), 0.58 * puls(g1, 8) + puls(g2, 7) + puls(chwyt, 9) + odb, odb)
		blask(reka, 142, 113, ton("efa03b", 0.65 * w(chwyt, wyrzut, h2, h3 + 1)))
	for j in 3:
		var traf: float = h1 + 18 * j - (10 if j == 2 else 0)
		var q: float = e(g1 + 14 * j, wyrzut - 6 + 8 * j)
		var pek: float = u(h3 - 4 + 7 * j, 257 + 9 * j)
		var nacisk: float = puls(traf + 2, 5) - 0.29 * puls(traf + 11, 5)
		var ruch: Vector2 = tor(j, q, szklo, tarcze[j])
		ruch += Vector2(24 * sin(f * 0.068 + j) + 32 * nacisk, 15 * cos(f * 0.047 + j)) * q
		var opad: Vector2 = ruch.lerp(Vector2(725 + 168 * j, 732 + 9 * j), pek * pek)
		opad += Vector2(-92 + 51 * j, -137) * sin(pek * PI)
		var kat: float = -0.43 + 0.34 * j + 0.17 * sin(0.056 * f + 2.1 * j) - 0.24 * nacisk - 3.28 * pek
		var wiel: Vector2 = wielkosci[j] * (0.075 + 0.94 * q)
		wiel.y *= 1.0 - 0.86 * smoothstep(0.61, 1.0, pek)
		var a: float = w(g1 + 6 * j, g2 + 8 * j, 246 + 8 * j, 285)
		if przod:
			_tafla(opad, wiel, kat, a, puls(traf, 6), j)
			_zwrot(reka, ruch, u(traf - 25, traf), 88 + j * 15, w(traf - 29, traf - 21, traf - 2, traf + 2), j, 0)
			blask(ruch, 176, 113, ton("ffbc6e", puls(traf, 4) * 0.78))
			for k in 19:
				var l: int = k + 117 * j
				var odlam: float = u(traf, traf + 44 + 21 * r(l + 80))
				var p: Vector2 = ruch + Vector2(-344 * r(l + 77) + 86, -301 * r(l) + 657 * odlam) * odlam
				var z: float = 9 + 47 * r(l + 792)
				p.y = minf(p.y, 717 + 46 * r(l + 528))
				olej(2, p, Vector2(z * 0.44, z), l + 8.3 * odlam, sin(odlam * PI) * moc, SR, ton("fbb680" if k % 3 == 0 else "bcbedb"))
		else:
			olej(2, Vector2(opad.x - 22, 726 + j * 11), -Vector2(wiel.x, wiel.y * 0.19), -0.12, 0.29 * a, SR, ton("a37281"))
			if j < 2:
				_zwrot(ruch, portal, u(traf, traf + 28 - j * 10), 85, sin(PI * u(traf, traf + 28 - j * 10)) * moc, j, -158 if j == 0 else 244)
			else:
				_zwrot(portal, plecy, u(traf, h3), 167, w(traf - 2, traf + 3, h3 + 1, h3 + 6), 2, -37)
	if not przod:
		return
	blask(B("piers"), 148, 103, ton("f37a33", cios * 0.67))
	for k in 27:
		var q: float = u(h3 - 2 + 4 * r(k), h3 + 27 + 27 * r(k + 83))
		var p: Vector2 = plecy + Vector2(89 + r(k + 976) * 303, -238 + 326 * r(k + 63) + 331 * q) * q
		var szer: float = (52 if k % 5 == 0 else 14) + 22 * r(k + 311)
		olej(8 if k % 5 == 0 else 2, p, Vector2(szer, szer * 0.71), k + 7 * q, sin(PI * q) * moc, SR, ton("ffbb75"), 4)


## Całun bez twarzy. Każda fałda ma dwie ruchome krawędzie. Jasne
## pasmo wędruje po wypukłym brzegu, a splot pozostaje związany z UV.
func _falda(a: Vector2, b: Vector2, c: Vector2, z: Vector2, szer: float, ile: float, kod: int, nap: float) -> void:
	if ile < 0.004 or a.distance_squared_to(z) < 121:
		return
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var pigment := PackedColorArray()
	var atlas: Texture2D = _paleta[8]
	var pole: Rect2 = _wycinki[87]
	# Falowanie narasta od wszytego brzegu. Ustabilizowana rama
	# zapobiega wywijaniu prostych narożników na zakręcie materiału.
	var droga: PackedVector2Array = _luk(a, b, c, z, 44)
	var rozp: float = smoothstep(7, 0.62 * absf(szer), a.distance_to(z))
	var rozwin: float = szer * (0.37 + 0.63 * rozp)
	var osie: PackedVector2Array = _kierunki(droga, rozwin * 0.84)
	var garb := PackedVector2Array()
	for i in 45:
		var q: float = i / 44.0
		var p: Vector2 = droga[i]
		var bok: Vector2 = osie[i]
		var os: Vector2 = -bok.orthogonal()
		var brzeg: float = smoothstep(0.0, 0.12, q) * smoothstep(0.0, 0.12, 1.0 - q)
		var nacisk: float = 1.0
		if i > 0 and i < 44:
			var dlugosc: float = droga[i - 1].distance_to(droga[i + 1])
			var luk: float = osie[i - 1].distance_to(osie[i + 1]) * 0.47 * absf(rozwin)
			nacisk = 1.0 / sqrt(1.0 + pow(luk / maxf(0.1, dlugosc), 2))
		var kat: float = q * 6.7 - f * 0.067 + 3.14 * r(117 + kod)
		var wah: float = sin(q * PI)
		var ruch: float = (0.18 - 0.097 * nap) * sin(kat) * wah
		var pol: float = 0.54 + 0.46 * wah - 0.12 * nap
		for j in 14:
			var v: float = j / 13.0
			var plis: float = sin(10 * v + kat)
			var fal: float = ruch + (v - 0.5) * pol + plis * wah * 0.041
			var dl: float = 0.033 * cos(kat * 1.3 + 9 * v) * wah
			var pos: Vector2 = p + (bok * fal + os * dl) * rozwin * nacisk
			xy.append(pos)
			uv.append((pole.position + Vector2(1.0 - v, 1.0 - q) * pole.size) / atlas.get_size())
			var krawedz: float = smoothstep(0, 0.11, minf(v, 1 - v))
			var odblask: float = pow(maxf(0.0, cos(5.1 * v - 4.3 * q + 0.67 * kat)), 5.0)
			var sw: float = 0.66 + 0.17 * cos(kat - 4.0 * v) + 0.16 * plis + 0.13 * odblask
			var rudy: float = nap * maxf(0, q - 0.42) * (0.45 + 0.28 * odblask)
			var alfa: float = ile * brzeg * krawedz * (0.51 + 0.49 * rozp) * (0.55 + 0.45 * nacisk)
			pigment.append(Color(sw + rudy, sw * 0.91 + 0.09 * odblask, 0.12 + sw * 0.9, alfa))
			if j == 6 and i >= 9 and i <= 36:
				garb.append(pos)
	_trasa(xy, uv, pigment, 45, 14, atlas)
	# Pasmo miękkiego światła odbitego od zagiętego rąbka. Wygasa na gruncie.
	var smuga: float = ile * rozp * (0.18 + 0.13 * nap)
	impasto(garb, 0.036 * absf(szer), ton("251731", smuga), ton("504467", smuga), ton("ba9aab", smuga), kod * 17, 1.81)


## Usta pozostają zamknięte dopóki zgięcie materii nie minie skroni.
## Dolna część kaptura opada w rytmie krzyku, górna napina się na nosie.
func _kaptur(p: Vector2, skala: float, kat: float, ile: float, zew: float) -> void:
	if ile < 0.003:
		return
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var atlas: Texture2D = _paleta[8]
	var pole: Rect2 = _wycinki[88]
	for i in 29:
		var x: float = i / 28.0
		for j in 33:
			var y: float = j / 32.0
			var twarz: float = smoothstep(0.19, 0.58, x)
			var szczeka: float = smoothstep(0.395, 0.676, y)
			var os: Vector2 = Vector2(0.52 - x, y - 0.44)
			os.y += twarz * szczeka * (0.21 * zew - 0.14)
			os.x -= twarz * zew * 0.07 - (1.0 - twarz) * 0.057 * sin(8 * y - 0.11 * f)
			xy.append(p + os.rotated(kat) * skala)
			uv.append((pole.position + Vector2(x, y) * pole.size) / atlas.get_size())
			# Wypukła kość pod okiem dostaje wąski odbity akcent.
			# Oczodół zostaje zimny nawet przy pełnym otwarciu ust.
			var policzek: float = 1.0 - smoothstep(0.016, 0.11, Vector2(x, y).distance_to(Vector2(0.597, 0.358)))
			var arkada: float = 1.0 - smoothstep(0.0, 0.094, absf(y + 0.17 * x - 0.301))
			var blik: float = 0.71 + 0.23 * twarz + 0.18 * policzek * zew + 0.12 * arkada
			var rudy: float = zew * twarz * (0.093 + policzek * 0.28)
			var rant: float = smoothstep(0.0, 0.053, minf(minf(x, 1 - x), minf(y, 1 - y)))
			barwy.append(Color(blik + rudy, blik, 0.96 + 0.06 * arkada - 0.26 * zew, ile * rant))
	_trasa(xy, uv, barwy, 29, 33, atlas)


func _calun() -> void:
	var zrodlo: Vector2 = A("piers") + Vector2(72, 39)
	var ziemia: Vector2 = S + Vector2(-72, -14)
	var wstaje: float = w(g1 - 20, chwyt, h3 + 14, 281)
	var mrok: float = w(g1 - 20, g2, h3 + 30, 285)
	var fala: float = e(wyrzut - 6, h1)
	var chwytanie: float = e(h1 - 4, h2)
	var kaptur: float = e(h2 - 12, h3)
	var otworz: float = w(h2 - 6, h3 - 3, h3 + 19, 279)
	var krzyk: float = puls(h3 + 4, 8)
	var powiew: float = e(h3 + 4, 284)
	var twarz: Vector2 = B("glowa")
	var figurant: Vector2 = B("piers") + Vector2(186, -23)
	var maska: Vector2 = figurant.lerp(twarz + Vector2(176 - 37 * krzyk, -67 - 149 * powiew), kaptur)
	maska += Vector2(217 * powiew, 14 * sin(0.071 * f))
	var calosc: float = w(g2 + 11, wyrzut, h3 + 20, 286)
	var wiatr: float = puls(g1, 7) + puls(g2, 8) + puls(chwyt, 9)
	if not przod:
		blask(zrodlo, 306, 346, ton("9e6875", 0.52 * wstaje))
		blask(T + Vector2(186, -348), 536, 423, ton("57445e", 0.71 * calosc))
		blask(maska, 246, 297, ton("c99783", 0.54 * otworz))
		_odblysk(1089 - 612 * fala, 617, mrok, 0.17 + 0.41 * krzyk, 492)
		# Wyrwane skrzydło rozwija się od barku do pięty. Dolny skraj
		# idzie wcześniej. Na mokrej ziemi zostaje rozmyte odbicie kaptura.
		for j in 3:
			var q: float = e(g1 + 16 * j, wyrzut - 7 + 4 * j)
			var p: Vector2 = tor(2, q, zrodlo, ziemia + Vector2(-61 * j, 8 * sin(j)))
			var b: Vector2 = p.lerp(zrodlo, 0.16) + Vector2(64, 46 * cos(f * 0.071 + j))
			var c: Vector2 = p.lerp(zrodlo, 0.83) + Vector2(286 - j * 36, -179 * sin(PI * q))
			_falda(p, b, c, zrodlo, 218 + 71 * j, w(g1 - 12, g2, h1, h2 + 18) * 0.84, 852 + j, wiatr)
		olej(8, Vector2(maska.x + 19, 747), Vector2(-362, -93), -0.02, 0.27 * otworz, SR, ton("c38886"))
		for i in 5:
			var b: float = r(i + 134)
			var q: float = e(wyrzut - 8 + 11 * b, h1 + 8 * b)
			var pod: Vector2 = ziemia + Vector2(-173 * b, 48 * b)
			var wezel: Vector2 = pod.lerp(T + Vector2(-127 + 65 * i, 19 + 26 * sin(i)), q)
			var szczyt: Vector2 = B("piers").lerp(maska + Vector2(-195 + 93 * i, -132 + 57 * sin(i)), kaptur)
			var z: Vector2 = wezel.lerp(szczyt, chwytanie)
			var dol: Vector2 = pod.lerp(wezel, 0.65) + Vector2(-84 * fala, -74 * b * fala)
			var gora: Vector2 = wezel.lerp(z, 0.48) + Vector2(-141 + i * 57, -42 * sin(f * 0.1 + i))
			_falda(pod, dol, gora, z, 189 + i * 65, calosc * (0.57 + 0.35 * b), 55 + i, chwytanie)
		return
	blask(A("dlon"), 123, 116, ton("97768a", mrok * 0.53))
	blask(A("druga"), 108, 87, ton("db9784", wiatr * 0.44))
	blask(B("stopa"), 154, 77, ton("9983a1", puls(h1, 7) * 0.51))
	blask(B("piers"), 127, 154, ton("84415b", puls(h2, 7) * 0.52))
	blask(twarz, 111, 121, ton("ffc882", krzyk * 0.58))
	# Podwinięcie na kostkach. Dwie klapy po przeciwnych stronach
	# łokcia zbierają ciężar i wysuwają pustą twarz z lewej krawędzi.
	for j in 3:
		var q: float = e(h1 - 6 + 6 * j, h2 - 2 + 4 * j)
		var pasmo: Vector2 = T + Vector2(-89 + j * 114, 18 + j * 6)
		var brzeg: Vector2 = B("brzuch").lerp(B("piers"), 0.43 * j)
		var s: float = -1 if j == 0 else 1
		var kolano: Vector2 = pasmo.lerp(brzeg, 0.4) + Vector2(84 * s, 16 * cos(j + f * 0.094))
		var chwytka: Vector2 = brzeg + Vector2(31 - j * 58, 42 * sin(2 * j))
		var z: Vector2 = brzeg.lerp(maska + Vector2(59 * sin(2 * j), 89 + 43 * j), kaptur)
		_falda(pasmo, pasmo.lerp(kolano, q), pasmo.lerp(chwytka, q), pasmo.lerp(z, q), s * (152 + 51 * j), q * calosc * (0.83 - 0.42 * powiew), 48 + j, krzyk)
	var skala: float = (159 + 113 * kaptur + 44 * krzyk) * (1.0 - 0.24 * powiew)
	_kaptur(maska, skala, -0.26 + 0.16 * krzyk + 0.27 * powiew, otworz, krzyk)
	for i in 5:
		var start: float = h3 - 4 + 2 * i
		var q: float = u(start, start + 24)
		var usta: Vector2 = maska + Vector2(-56, 49)
		var cios: Vector2 = usta.lerp(twarz + Vector2(-131, 77 * sin(i)), q)
		var dym: PackedVector2Array = _luk(usta, usta + Vector2(-79, 42 * sin(i)), cios + Vector2(34, 24 * cos(i + 0.06 * f)), cios)
		_para(dym, (39 + 43 * r(87 + i)) * sin(q * PI), 0.61 * sin(PI * q), ton("d5ac91"), 513 + i)
	# Strzępy odchodzą od kaptura, lecz dłuższe nitki zostają pod
	# stopami do czasu, kiedy Szeptucha znowu złapie oparcie.
	for i in 38:
		var j: int = 312 + 37 * i
		var q: float = u(h3 - 5 + 13 * r(j + 482), 281 + 5 * r(j))
		if q <= 0.003:
			continue
		var p: Vector2 = maska + Vector2(76 * sin(i * 3.8), 96 + 49 * cos(i))
		var ziem: Vector2 = T + Vector2(-166 + 739 * r(j + 62), 17 + 24 * sin(i))
		p = p.lerp(ziem, q * q) + Vector2(-117 - 216 * r(j + 719), -114 * r(j + 751)) * sin(PI * q)
		var dl: float = 11 + 71 * r(j + 87)
		olej(7, p, Vector2(0.34 * dl, dl), i + 6.21 * q, sin(PI * q) * moc, SR, ton("938496" if i % 4 else "f4b790"))
