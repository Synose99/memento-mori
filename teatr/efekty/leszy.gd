# Leszy. Każdy z pięciu obrzędów wyciska inny odcisk w tej samej wilgotnej ściółce.
extends "res://teatr/efekty/pedzel.gd"

# Nacisk włosia na krótki słój. Zmienna szerokość i ubytek farby po jednej
# stronie zostają z powierzchnią, światło zmienia się przy jej obrocie.
func _slok(p: Vector2, a: Vector2, b: Vector2, kon: Vector2, szer: float, cien: Color, blysk: Color, k: int) -> void:
	if szer < 0.28 or maxf(cien.a,blysk.a) < 0.007:
		return
	var dl: float = kon.distance_to(p)
	if dl < 1.3:
		return
	var n: Vector2 = p.direction_to(kon).orthogonal()
	var ws := PackedVector2Array()
	var uv := PackedVector2Array()
	var kol := PackedColorArray()
	var faza: float = r(513+k)*4.21
	var szerokosc: float = minf(szer, dl*0.49)
	for i in range(11):
		var t: float = i * 0.1
		var odcinek: Vector2 = p.lerp(kon,t)
		var os: Vector2 = odcinek + n*(p.bezier_interpolate(a,b,kon,t)-odcinek).dot(n)
		var nacisk: float = pow(maxf(0.0,sin(t*PI)),0.59+0.16*sin(faza))
		var pol: float = szerokosc*nacisk*(0.46+0.075*cos(t*8.6+faza)+0.051*sin(t*16.1+faza))
		var l: Color = cien.lerp(blysk,0.68+0.25*sin(t*7.7+faza))
		for j in range(3):
			var q: float = j*0.5
			ws.append(os + n * pol * (1.-2.*q))
			uv.append(Vector2(t,0.04+0.92*q))
			kol.append(l if j==1 else (cien if j==2 else blysk))
	_trasa(ws,uv,kol,11,3,_pigmenty[posmod(k,4)])


# Miejsca, w których włosie urywa się na wypukłościach konkretnej ilustracji.
# Każda czwórka leży w lokalnych współrzędnych jednej kwatery malatury.
const _BIEL = {
	1: [Vector2(.33,.31),Vector2(.51,.32),Vector2(.44,.20),Vector2(.61,.13),
		Vector2(.22,.49),Vector2(.34,.36),Vector2(.39,.45),Vector2(.51,.48)],
	2: [Vector2(.24,.75),Vector2(.42,.91),Vector2(.48,.57),Vector2(.59,.55)],
	3: [Vector2(.30,.47),Vector2(.41,.34),Vector2(.66,.09),Vector2(.85,.26)],
	6: [Vector2(.27,.76),Vector2(.4,.61),Vector2(.52,.63),Vector2(.59,.39),
		Vector2(.59,.44),Vector2(.71,.34),Vector2(.72,.42),Vector2(.81,.17)],
	7: [Vector2(.44,.32),Vector2(.57,.39),Vector2(.70,.27),Vector2(.62,.25),
		Vector2(.4,.5),Vector2(.63,.54),Vector2(.78,.42),Vector2(.86,.27)],
	8: [Vector2(.22,.55),Vector2(.40,.39),Vector2(.44,.38),Vector2(.65,.44),
		Vector2(.52,.39),Vector2(.72,.47),Vector2(.87,.41),Vector2(.94,.26),
		Vector2(.16,.33),Vector2(.20,.20),Vector2(.23,.18),Vector2(.31,.094)],
	9: [Vector2(.58,.19),Vector2(.68,.13),Vector2(.76,.14),Vector2(.83,.19),
		Vector2(.37,.37),Vector2(.45,.32),Vector2(.49,.33),Vector2(.55,.35)]
}


func _krawedzie(indeks: int, p: Vector2, wymiar: Vector2, kat: float, sila: float, pivot: Vector2, cieplo: float, k: int, ugiecie: float) -> void:
	if not _BIEL.has(indeks) or sila < .03:
		return
	var zylki: Array = _BIEL[indeks]
	var wym: float = minf(absf(wymiar.x),absf(wymiar.y))
	for j in range(0,zylki.size(),4):
		var os := PackedVector2Array()
		for i in range(4):
			var t: Vector2 = zylki[j+i]
			var s: Vector2 = (t-pivot)*wymiar
			if indeks==9:
				s.x += (1.0-smoothstep(0.06,0.57,t.y))*3.6*ugiecie*sin(k+t.x*6.7+f*0.16)
				s.y += sin(PI*t.x)*sin(PI*t.y)*4.6*ugiecie
			os.append(p+s.rotated(kat))
		var blik: float = .53+.39*sin(f*.085+kat+j+k)
		var a: float = sila*smoothstep(13.,83.,wym)*(.18+.45*cieplo)*(.52+.69*blik)
		var gr: float = wym*(.009+.013*r(k+j))
		var cien: Color = ton("bf7437",a*.62)
		var swiatlo: Color = ton("ffebbf" if indeks==8 or indeks==3 else "ffcd7d",a)
		_slok(os[0],os[1],os[2],os[3],gr,cien,swiatlo,k+j)
		if indeks==6 or indeks==8:
			var skos: Vector2 = os[0].direction_to(os[3]).orthogonal()*(.65*gr)
			_slok(os[0]+skos,os[1]+skos,os[2]+skos,os[3]+skos,gr*.42,ton("772f1d",a*.8),swiatlo,k+j+7)


# Sęki, odłamki, grzybnia i tyki. Wąski ciepły refleks jest przywiązany
# do krzywizny materiału. Głęboka strona zachowuje barwę podmalówki.
func _politura(indeks: int, p: Vector2, wymiar: Vector2, kat: float, sila: float, pivot: Vector2, barwa: Color, cieplo: float, k: int, kto_maluje: int = 5) -> void:
	if sila<0.005 or absf(wymiar.x)<1.0 or absf(wymiar.y)<1.0 or not _wycinki.has(kto_maluje*10+indeks):
		return
	var papier: Texture2D = _paleta[kto_maluje]
	var fragment: Rect2 = _wycinki[kto_maluje*10+indeks]
	var roz: Vector2 = papier.get_size()
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var pigment := PackedColorArray()
	var gestosc: int = 15
	var zwrot: float = sin(f*0.049 + r(k)*4.54 + kat)
	var plama_swiatla: float = 0.32 + 0.25*zwrot
	var skala: float = clampf(cieplo,0.,1.15)
	var ugiecie: float = skala*minf(1.0, minf(absf(wymiar.x),absf(wymiar.y))/76.0)
	for i in range(gestosc+1):
		var x: float = float(i)/gestosc
		var kres: float = 0.40 + 0.19*sin(4.37*x+k) + 0.08*zwrot
		for j in range(gestosc+1):
			var y: float = float(j)/gestosc
			var t: Vector2 = Vector2(x,y)
			var pos: Vector2 = (t-pivot)*wymiar
			var wzdluz: float = sin(PI*y)*sin(PI*x)
			if indeks==9 and kto_maluje==5:
				# Dno bryły nie przesuwa się, od nacisku uginają się same kapelusze.
				pos.x += (1.0-smoothstep(0.06,0.57,y))*3.6*ugiecie*sin(k+x*6.7+f*0.16)
				pos.y += wzdluz*4.6*ugiecie
			var swit: float = exp(-pow((x - plama_swiatla + (y-0.38)*0.46)*4.42,2.0))
			var odblask: float = exp(-pow((y-kres)*8.4,2.0))
			var nacisk: float = 0.89 + 0.13*(1-y) + 0.037*sin(x*5.9+k)
			var odbicie: float = (0.12 + skala*0.23)*swit + 0.16*skala*odblask
			var brzuch: float = 0.12*smoothstep(.57,.98,y)*skala
			var szkl: Color = Color(nacisk+odbicie+brzuch,nacisk+0.84*odbicie+brzuch*.67,nacisk+0.68*odbicie+brzuch*.35,clampf(sila,0,1))
			siatka.append(p+pos.rotated(kat))
			pigment.append(barwa*szkl)
			uv.append((fragment.position+t*fragment.size)/roz)
	_trasa(siatka,uv,pigment,gestosc+1,gestosc+1,papier)
	if kto_maluje==5:
		_krawedzie(indeks,p,wymiar,kat,sila,pivot,skala,k,ugiecie)


func _sek(p: Vector2, a: Vector2, b: Vector2, kon: Vector2, gr: float, k: int, q: float) -> Vector2:
	var s: Vector2 = p.bezier_interpolate(a,b,kon,q)
	var styczna: Vector2 = p.bezier_derivative(a,b,kon,q)
	var osc: float = 0.037*sin(21*q+k) + 0.069*sin(12*q+k*1.5)
	return s + styczna.normalized().orthogonal()*gr*osc*sin(q*PI)


# Krótkie rozdarcia biegną za skrętem konaru. Na wypukłości widać
# świeżą biel, brązowe szczeliny zbierają osad i podcinają jasny brzeg.
func _lyko(p: Vector2, a: Vector2, b: Vector2, kon: Vector2, gr: float, k: int, cieplo: float, wzrost: float, sila: float) -> void:
	if gr<23.0 or wzrost<0.1 or sila<0.035:
		return
	var ile: int = 9 if gr>52 else 5
	for i in range(ile):
		var kod: int = 87*k+i
		var od: float = 0.09+0.66*r(kod+25)
		var do_: float = minf(.963,od+0.074+0.21*r(kod+35))
		if wzrost<=od:
			continue
		var brzeg: float = smoothstep(od,minf(od+.09,do_),wzrost)
		var kat: float = r(kod+58)*4.3
		var bok: float = .52*r(123+kod)-.26
		var pkt := PackedVector2Array()
		for j in range(4):
			var t: float = lerpf(od,minf(wzrost,do_),j/3.)
			var os: Vector2 = p.bezier_derivative(a,b,kon,t).orthogonal().normalized()
			var q: Vector2 = _sek(p,a,b,kon,gr,k,t)
			var margines: float = sin(PI*t)*(bok+.036*sin(j*1.72+kat))
			pkt.append(q+os*gr*margines)
		var nacisk: float = gr*(.036+.059*r(kod+39))
		var oswietlenie: float = .49+.41*sin(4.2*od+0.058*f+kat)
		var al: float = smoothstep(0.1,0.28,wzrost)*brzeg*sila*(0.38+0.26*oswietlenie)
		if i>=5:
			al *= smoothstep(52.,63.,gr)
		var cie: Color = ton("231820",al)
		var zloty: Color = ton("c39258",al).lerp(ton("ffde8e",al),cieplo)
		_slok(pkt[0],pkt[1],pkt[2],pkt[3],nacisk,cie,ton("44291d",al) if i%3==0 else zloty,kod)
		if i%3==0:
			var luz: Vector2 = pkt[0].direction_to(pkt[3]).orthogonal()*(nacisk*.52)
			_slok(pkt[0]+luz,pkt[1]+luz,pkt[2]+luz,pkt[3]+luz,nacisk*.56,ton("785337",al),zloty,kod+6)



func maluj() -> void:
	if f <= g1 - 20.0 or f >= 287.0:
		return
	match nr:
		1: _trop()
		2: _klatka()
		3: _podszyt()
		4: _serce()
		5: _poroze()


# Kępy trafione od dołu. Mokra ziemia opada niemal pionowo.
# Lżejsze łuski odpływają bokiem, przelatują nad nią i lądują później.
func _strzep(p: Vector2, kiedy: float, wiatr: float, skala: float, kod: int, ile: int = 17) -> void:
	var wiek: float = f - kiedy
	if wiek <= 0.0 or wiek > 76.0:
		return
	for i in range(ile):
		var k: int = kod * 97 + i
		var t: float = wiek - 4.7 * r(k)
		if t < 0:
			continue
		var lekki: bool = r(k + 4) < 0.34
		var wznos: float = (4 + 11 * r(412 + k)) * skala * (0.65 + 0.35 * moc)
		var g: float = 0.169 if lekki else 0.462
		var szyb: float = wiatr + 16 * skala * (r(413 + k) - 0.5)
		var dno: float = T.y + 35 * r(k + 38) - 13
		var styk: float = (wznos + sqrt(maxf(0.0, wznos * wznos + 4 * g * (dno - p.y)))) / (2 * g)
		var lot: float = minf(t, styk)
		var opor: float = 1.0 / (1.0 + lot * (0.034 if lekki else 0.016))
		var miejsce: Vector2 = p + Vector2(szyb * lot * opor, (g * lot - wznos) * lot)
		miejsce.x += 19 * (r(k + 41) - 0.5) + (17 * sin(k + 0.135 * lot) if lekki else 0.0)
		var obrot: float = k * 1.27 + lot * (0.085 + 0.17 * r(128 + k))
		var wys: float = skala * (4 + 24 * pow(r(k + 1), 1.8))
		var sila: float = smoothstep(0.0, 3.0, t) * (1.0 - smoothstep(39.0, 69.0, t))
		if lekki:
			_listowie(miejsce, wys * 1.15, obrot, sila, 112 + k)
		else:
			_odlamek(miejsce, wys, obrot, sila, k, 0.79 + 0.27 * opor)


# Włoski przy ziemi wchodzą w cień na krótko przed właściwym uderzeniem.
func _sciolka(p: Vector2, szer: float, sila: float, k: int) -> void:
	if sila < 0.008:
		return
	blask(p, szer * 0.71, 0.17 * szer, ton("1e120f", sila * 0.82), -0.07)
	for i in range(8):
		var q: int = i + k * 37
		var m: float = szer * (0.12 + 0.16 * r(21 + q))
		var przes: Vector2 = Vector2((r(q) - 0.5) * szer * 0.78, (r(q + 29) - 0.5) * szer * 0.079)
		_odlamek(p + przes, m, -0.11 + 0.19 * r(q + 90), sila * 0.83, q, 0.44, 0.38 + 0.57 * r(q + 48))


func _odlamek(p: Vector2, wys: float, kat: float, sila: float, kod: int, tonacja: float, splaszczenie: float = 1.0) -> void:
	var bok: float = -1.0 if r(74 + kod) < 0.5 else 1.0
	olej(6, p, Vector2(wys * bok, wys * (0.36 + 0.51 * r(kod + 39)) * splaszczenie), kat, sila, Vector2(0.52, 0.47), Color(tonacja, tonacja * 0.91, tonacja * 0.83))


func _listowie(p: Vector2, wys: float, kat: float, sila: float, k: int) -> void:
	if wys < 1.8 or sila < 0.014:
		return
	var zgiecie: float = 0.14 * sin(0.09 * f + 2.45 * k)
	var kon: Vector2 = p + Vector2.UP.rotated(kat) * wys
	var punkty := PackedVector2Array([p, p.lerp(kon, 0.21), p.lerp(kon, 0.53) + Vector2.RIGHT.rotated(kat) * wys * zgiecie, p.lerp(kon, 0.82), kon])
	var jas: Color = ton("acb677" if k % 5 > 1 else "cf832e", sila)
	impasto(punkty, wys * (0.19 + 0.26 * r(k + 112)), ton("2c2d1f", sila), ton("646439", sila), jas, k, 1.2)
	if wys > 24:
		var widac: float = sila*smoothstep(24.,32.,wys)
		var cien: Color = ton("3a301e",widac*.78)
		var nerw: Color = ton("ffd188",widac*(.28+.17*cos(2*kat)))
		_slok(p,punkty[2],punkty[2],kon,wys*.043,cien,nerw,k+11)


# Słoje zachowują kolejność nawet przy wąskim zgięciu. Poprzeczne przekroje
# skórki są równoległe, nacisk gałęzi rozkłada się wzdłuż całej cięciwy.
func _w_zgieciu(indeks: int, os: PackedVector2Array, szer: float, sila: float, poziom: bool, kolor: Color, skad: int = 5) -> void:
	var n: int = os.size()
	if n < 3 or absf(szer) < 0.75 or sila <= 0.006 or not _wycinki.has(skad * 10 + indeks):
		return
	var dl: float = os[0].distance_to(os[n-1])
	if dl < 2:
		return
	var obraz: Texture2D = _paleta[skad]
	var wycinek: Rect2 = _wycinki[skad*10+indeks]
	var roz: Vector2 = obraz.get_size()
	var styczna: Vector2 = (os[n-1]-os[0])/dl
	var poprzeczna: Vector2 = styczna.orthogonal()
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var dlugosc: float = minf(1.0,0.31+1.49*dl/absf(szer))
	var widok: float = smoothstep(0.0,0.23,dl/absf(szer))*sila
	for i in range(n):
		var q: float = float(i)/(n-1)
		var prosta: Vector2 = os[0].lerp(os[n-1],q)
		var s: Vector2 = os[i]
		if i>0 and i<n-1:
			s = s*0.52+(os[i-1]+os[i+1])*0.24
		var krzywa: Vector2 = prosta + poprzeczna*(s-prosta).dot(poprzeczna)
		var nacisk: float = dlugosc*(0.66+0.34*sqrt(maxf(0.0,sin(PI*q))))
		var cien: float = 0.91+0.094*sin(7*q+f*0.056+indeks)
		var rosa: float = 0.31+0.16*sin(4.63*q+indeks+f*.044)
		var odbicie: float = 0.53+0.47*sin(11.*q-indeks+f*.074)
		for j in range(7):
			var t: float = j/6.0
			siatka.append(krzywa + poprzeczna*szer*nacisk*(0.5-t))
			var st: Vector2 = Vector2(q,t) if poziom else Vector2(t,1-q)
			uv.append((wycinek.position+st*wycinek.size)/roz)
			var polysk: float = exp(-pow((rosa-t)*6.7,2.0))*(.11+.18*odbicie)
			var mrok: float = cien*(1.015-.093*smoothstep(.55,.95,t))
			barwy.append(Color(kolor.r*(mrok+polysk), kolor.g*(mrok+.93*polysk), kolor.b*(mrok+.77*polysk), widok*kolor.a))
	_trasa(siatka,uv,barwy,n,7,obraz)


func _zwis(p: Vector2, wys: float, kat: float, sila: float, k: int) -> void:
	if wys < 4 or sila < 0.01:
		return
	var bok: float = (0.27 + 0.45 * r(132 + k)) * (-1.0 if k % 2 == 0 else 1.0)
	var pek := PackedVector2Array()
	for i in range(19):
		var q: float = 1.0 - i / 18.0
		var lag: float = q * sin(f * 0.104 + k - 2.2 * q)
		pek.append(p + Vector2(0.06 * lag - 0.1 * q * q, q - 0.08).rotated(kat) * wys)
	_w_zgieciu(4, pek, wys * bok, sila, false, Color(0.85, 0.89, 0.64))


# Nieregularny przebieg osi wyznaczony przez rozkład sęków.
# Koniec odsłania istniejące drewno w miarę wychodzenia z ziemi.
func _drewno(p: Vector2, a: Vector2, b: Vector2, kon: Vector2, gr: float, sila: float, k: int, cieplo: float, wzrost: float = 1.0, kora: int = 0) -> void:
	if wzrost < 0.016 or sila < 0.012 or gr < 0.75:
		return
	var linia := PackedVector2Array()
	var plyta := PackedVector2Array()
	var krok: float = 1.0 / 39.0
	for i in range(40):
		var q: float = i * krok * wzrost
		var gora: Vector2 = p.bezier_derivative(a,b,kon,q).orthogonal().normalized()
		var s: Vector2 = _sek(p,a,b,kon,gr,k,q)
		linia.append(s)
		if i >= 5 and i <= 36:
			plyta.append(s + gora * gr * (0.17 + 0.081 * sin(q * 8.5 + k)))
	var bark: Color = ton("43342c", sila).lerp(ton("9b602e", sila), cieplo)
	var biel: Color = ton("ac8556", sila).lerp(ton("ffda82", sila), cieplo)
	var nacisk: float = gr * (0.44 + 0.56 * sqrt(wzrost))
	impasto(linia, nacisk, ton("1a1417", sila), bark, biel, k, 1.5)
	if kora > 0 and nacisk > 16:
		var ln: float = -1.0 if k % 2 == 0 else 1.0
		_w_zgieciu(kora, linia, nacisk * 1.76 * ln, sila * 0.94, kora != 6, Color(0.77 + 0.43 * cieplo, 0.75 + 0.29 * cieplo, 0.69 + 0.09 * cieplo))
	if nacisk > 12 and cieplo > 0.03:
		var swiatlo: float = sila * cieplo * 0.82
		impasto(plyta, nacisk * 0.17, ton("854929", swiatlo), ton("e4944a", swiatlo), ton("ffdf8a", swiatlo), k + 325, 2.0)
	_lyko(p,a,b,kon,gr,k,cieplo,wzrost,sila)

# Odwrócony trop. Ciężar przesuwa się przeciwnie do kolejności odbić.
# Ziemia wraz z grzybnią zostaje na pierwszym planie, kiedy stopa już odjechała.
func _trop() -> void:
	var reka: Vector2 = A("dlon")
	var kostka: Vector2 = B("stopa") + Vector2(-14, -30)
	var brzuch: Vector2 = B("brzuch")
	var nasada: Vector2 = S + Vector2(-167, 8)
	var szuka: float = w(g1 - 20, g2 - 11, h1, h2)
	var zrywa: float = e(h1 - 4, h2) - e(h3 + 4, 263)
	var szarp: float = puls(h2 + 1, 5) + 0.79 * puls(h3, 5)
	var chwyta: float = w(wyrzut - 6, h1, h3 + 31, 275)
	var lina: float = w(chwyt - 8, wyrzut - 9, h3 + 15, 265)
	var wyjscie: float = e(wyrzut - 2, h1)
	var chwytanie: float = w(h1 - 13, h1 + 1, h3 + 12, 267)
	var palce: Vector2 = nasada.lerp(reka, e(chwyt, wyrzut + 7) * e(262, h3 + 7))
	var cisnienie: float = puls(g1, 9) + puls(g2, 8) * 0.78 + puls(chwyt, 9)
	if not przod:
		blask(nasada, 287, 85, ton("996226", szuka * 0.84))
		blask(kostka, 254, 125, ton("cf6c23", chwyta * (0.32 + 0.56 * szarp)))
		# W jednym odcisku spod kępy widać jasne wnętrze darni.
		var miejsca := PackedVector2Array([Vector2(994,730), Vector2(903,701), Vector2(805,740), Vector2(723,716), Vector2(601,743), Vector2(504,725)])
		for j in range(miejsca.size()):
			var p: Vector2 = miejsca[j]
			var kiedy: float = g1 - 11 + j * 19.7
			var nacisk: float = 0.96 * puls(kiedy + 11, 9) + puls(h3 - 6.7 * j, 6)
			var scieg: float = w(kiedy, kiedy + 12, 233 + j * 3, 279)
			if scieg < 0.005:
				continue
			_sciolka(p, 143 + 47 * r(179+j), scieg, 42+j)
			var kat: float = 0.17 * sin(1.23 + j * 8.74) - 0.08
			blask(p, 119, 52, ton("ee853c", nacisk * 0.87), kat)
			_politura(2, p + Vector2(0, nacisk * 7), Vector2(-137, (45 + nacisk * 15) * (1 if j % 2 == 0 else -1)), kat, scieg, Vector2(0.5, 0.57), Color(0.77 + 0.93 * nacisk,0.69 + 0.49 * nacisk,0.66),nacisk,188+j)
			if j == 2 or j == 4:
				var torf: float = 1.0 - 0.66 * zrywa
				_politura(9, p + Vector2(-6,3), Vector2(-138, 109 * torf), -0.15 - torf * 0.2, scieg * 0.86, Vector2(0.56, 0.82), Color(0.75,0.8,0.71),nacisk+.28*szarp,671+j)
			_strzep(p, kiedy, 0.7, 0.44, j + 77, 9)
		# Wysoka pętla za Bartnikiem nie wraca od razu z ciągniętą piętą.
		var wiez: Vector2 = T + Vector2(-142,-2)
		var hak: Vector2 = kostka.lerp(brzuch, 0.26) - Vector2(31, 0)
		var szczyt: Vector2 = wiez + Vector2(-52, -327 + 121 * zrywa)
		_drewno(wiez, szczyt, hak - Vector2(69, 87), hak, 71, chwyta, 16, 0.34 + 0.23 * szarp, e(wyrzut, h1 + 9), 1)
		var pek: Vector2 = _sek(wiez,szczyt,hak-Vector2(69,87),hak,71,16,.22)
		_zwis(pek, 105, .32-.07*szarp, chwyta*smoothstep(.15,.24,e(wyrzut,h1+9)), 83)
		blask(brzuch + Vector2(8, 39), 235, 161, ton("e98a3b", 0.34 * szarp))
		return
	blask(reka, 124, 99, ton("ebae46", 0.45 * szuka + 0.34 * szarp))
	blask(A("oko"), 39, 20, ton("f7c261", szuka * 0.48 + 0.38 * cisnienie))
	var wyrywa: float = e(g2 - 17, chwyt + 8)
	_drewno(nasada, nasada + Vector2(72,-43), reka + Vector2(-77,84), reka, 49, szuka, 37, 0.22 + 0.61 * cisnienie, wyrywa, 6)
	for i in range(13):
		var q: float = u(g1 - 10 + r(182+i)*72, wyrzut + r(73+i)*14)
		var miejsce: Vector2 = tor(1,q,nasada,reka)
		miejsce.x += sin(PI * q) * (r(i + 153) - 0.47) * 154
		_odlamek(miejsce, 16 + 27 * r(i + 2), i + 4 * q, sin(PI*q) * 0.94, i, 0.89)
	# Jedna gruba bryła odrywa się od ścieżki, zwis prostuje się w dwóch szarpnięciach.
	var luz: float = (1 - 0.88 * szarp) * wyjscie
	var a: Vector2 = palce.lerp(kostka, 0.32) + Vector2(13, 118*luz - 65*zrywa)
	var b: Vector2 = kostka + Vector2(204 - 61*szarp, -62 + 79*luz)
	var kon: Vector2 = kostka + Vector2(-32, 0)
	_drewno(palce, a, b, kon, 66 - 17*szarp, lina, 95, 0.2 + 0.69 * szarp, wyjscie, 6)
	if wyjscie > 0.001:
		for i in range(6):
			var q: float = 0.12 + r(i + 47) * 0.79
			var p: Vector2 = _sek(palce,a,b,kon,66-17*szarp,95,q)
			var pelny: float = smoothstep(q - 0.06,q + 0.03,wyjscie) * lina
			_zwis(p, (62 + 85 * r(81 + i)) * (1.0 - 0.39 * szarp), -0.6 + 0.23*sin(f * 0.13+i) - 0.5*szarp + .11*puls(h2+6+q,4), pelny, i)
			if i == 2 or i == 5:
				_drewno(p, p + Vector2(-27, -81), p + Vector2(37, -67), p + Vector2(31, -111 + 37*szarp), 19, pelny, i + 553, 0.37)
	var chwila: float = puls(h1,7)*.56+.64*szarp
	blask(kostka+Vector2(-13,10),92,49,ton("241516",chwytanie*.68),-.41+.24*szarp)
	_politura(1, kostka + Vector2(7, 3), Vector2(-202 + 21 * szarp, 149 + 16 * zrywa), -0.41 + 0.24 * szarp, chwytanie,Vector2(.5,.5),Color.WHITE,chwila,753)
	_politura(9, kostka + Vector2(-99,35), Vector2(-185 - 96 * zrywa,104 - 31 * szarp), -0.16 - 0.21 * szarp, chwytanie, Vector2(0.52,0.83), Color(0.83,0.79,0.67),.4+.42*szarp,852)
	blask(kostka, 130, 69, ton("eea442", moc * (0.52 * puls(h1, 7) + 0.6 * szarp)))
	_strzep(T + Vector2(65,0), h1 - 2, -3.1, 0.84, 133)
	_strzep(T + Vector2(126,0), h2, -7, 1.13, 174)
	_strzep(T + Vector2(193,0), h3 - 2, -4.7, 0.71, 712)

# Klatka kniei. Dwa wywrócone dęby stanowią oś klatki.
# Żebra wychodzą spod kory za postacią, dopiero końce zachodzą na ciało.
func _klatka() -> void:
	var reka: Vector2 = A("dlon")
	var druga: Vector2 = A("druga")
	var nacisk: float = w(g1 - 20, chwyt, h3 + 9, 271)
	var grzebien: float = w(chwyt - 16, wyrzut + 2, h3 + 19, 284)
	var scisk: float = puls(h1, 5) * 0.63 + puls(h2, 6) * 0.79 + puls(h3, 5)
	var stopy: Vector2 = B("stopa").lerp(B("tyl"),0.54)
	var piers: Vector2 = B("piers")
	var wezly := PackedVector2Array([stopy - Vector2(-4, 102), B("brzuch") + Vector2(11, 33), piers.lerp(B("dlon"), 0.28) + Vector2(-14,28)])
	var poczatek := PackedVector2Array([T + Vector2(-191, 8), T + Vector2(188, -9)])
	for j in range(2):
		var bok: float = -1.0 if j == 0 else 1.0
		var zar: Vector2 = druga if j == 0 else reka
		var start: float = g1 if j == 0 else g2
		var sila: float = w(start - 18, start + 7, h2, h3 + 24)
		var podstawa: Vector2 = poczatek[j]
		var przechyl: float = (e(h1 - 10,h3 - 1) + 0.35*scisk) * e(274,247)
		var wys: float = 388 + 111 * j
		var szczyt: Vector2 = podstawa + Vector2(bok * (41 - 102 * przechyl), -wys)
		var a: Vector2 = podstawa + Vector2(117*bok,-173)
		var b: Vector2 = szczyt + Vector2(bok * 66, 122)
		var pobudka: float = e(chwyt - 11 + 12*j, h1 + 8 + 5*j)
		if not przod:
			blask(podstawa, 276,173,ton("728046", grzebien * 0.77))
			_sciolka(podstawa, 278, grzebien, 29 + j)
			_drewno(podstawa, a, b, szczyt, 98 - j * 18, grzebien, 52+j, 0.28 + 0.19 * scisk, pobudka, 1)
			var hak: Vector2 = _sek(podstawa,a,b,szczyt,98-j*18,52+j,pobudka)
			_politura(3, hak, Vector2(-bok * 153, 217) * pobudka, -bok * 0.89, grzebien, Vector2(0.52,0.87),Color(0.68,0.64,0.53),scisk,218+j)
			_zwis(hak, 194 * pobudka, bok * (-0.11 + 0.24 * scisk), grzebien, 19 + j)
			var puszcza: Vector2 = S + Vector2(-186 - 222*j, 18)
			var strona: Vector2 = puszcza + Vector2(-53,-196 + scisk*36)
			_drewno(puszcza, strona, zar + Vector2(-146,96), zar, 47, sila, 56+j, 0.61, e(start - 12,chwyt + j*14), 3)
			for i in range(8):
				var t: float = u(start + r(177+i)*49, wyrzut + 18*r(i+93) + 11*j)
				var lot: Vector2 = tor(2, t, zar, podstawa)
				lot.y += 39 * sin(7 * t + i) * sin(t*PI)
				_listowie(lot, 18 + 24*r(111+i), 4.1*t + i + j, sin(t*PI) * 0.91, 71+i)
		else:
			blask(zar, 138,128, ton("cbbd66", sila * (0.32 + 0.37 * scisk)))
			var paproc: float = w(chwyt + 15 + j*14, h1 + 5*j, 245 + j*6, 285)
			var wilgoc: float = .28+.52*scisk+.19*puls(h3+9+j,7)
			blask(podstawa,166,35,ton("190e15",paproc*.7),-.06*bok)
			var runo: Color = Color(.87,.84,.75) if j==0 else Color(.96,.95,.89)
			_politura(9, podstawa, Vector2(-bok * 271, 150 + 42 * j) * (0.7 + 0.3*paproc), -0.07*bok, paproc, Vector2(0.46, 0.85),runo,wilgoc,621+j)
			_strzep(podstawa, wyrzut + j*9, bok*2.7, 0.83, 87+j)
		for i in range(3):
			var styka: float = h1 if i == 0 else (h2 if i == 1 else h3)
			var oddech: float = 5 * sin(i + f*0.18) + puls(styka, 4.2) * 20
			var zapadka: float = e(styka - 27 - 4*j, styka + j*2)
			var mocowanie: float = 0.19 + i * (0.27 if j == 0 else 0.23)
			var z: Vector2 = _sek(podstawa,a,b,szczyt,98-j*18,52+j,mocowanie)
			var opada: float = e(240 - 6*i + 4*j, 278 - 4*i)
			var widoczne: float = grzebien * smoothstep(0.0, 0.34, zapadka) * (1.0 - opada * opada)
			if widoczne < 0.01:
				continue
			var wierzch: Vector2 = z + Vector2(bok * (44 - 88 * zapadka), -162 + 32*i + 83*opada)
			var brzeg: Vector2 = wezly[i] + Vector2(bok * (82 - oddech + 27 * j), -88 + 19*i)
			var domknij: Vector2 = wezly[i] + Vector2(-bok * (22 + oddech), bok * (13 + 4*i))
			domknij += Vector2(bok*124, 203) * opada
			var przelom: Vector2 = _sek(z,wierzch,brzeg,domknij,49-5*i,274+j+3*i,.31)
			if not przod:
				_drewno(z, wierzch, brzeg, domknij, 49 - 5*i, widoczne, 274+j+3*i, 0.29, minf(0.64, zapadka), 6)
			elif zapadka > 0.26:
				var blysk: float = puls(styka, 4.5)
				var rosnie: float = smoothstep(0.26, 1.0, zapadka)
				_drewno(przelom, przelom + Vector2(-bok*37, -53), brzeg, domknij, 40 - 4*i, widoczne, 68+2*i+j, 0.44 + 0.42 * blysk, rosnie, 3)
				var pobok: Vector2 = _sek(przelom,przelom+Vector2(-bok*37,-53),brzeg,domknij,40-4*i,68+2*i+j,rosnie*.53)
				_zwis(pobok, (64 + i*31 - 17*j) * rosnie, 0.1 * bok + 0.19 * scisk - bok*.087*puls(styka+6,3.8), widoczne, 51+j+2*i)
				if j == 1:
					blask(wezly[i], 154, 94, ton("ffbb69", blysk*0.75*moc), 0.14)
					_strzep(wezly[i], styka, -1.7, 0.61, 321+i, 12)
	# Po zaciśnięciu pęd zielarki wplątuje się w palce kniei.
	if przod:
		var uwiez: float = w(h2 - 3, h3, 230, 268)
		var nadgarstek: Vector2 = B("dlon")
		_drewno(wezly[2], nadgarstek + Vector2(16, 23), nadgarstek + Vector2(-14,-49), B("rekwizyt"), 24, uwiez, 521, 0.37)
		_politura(1, B("rekwizyt"), Vector2(-84,116), 0.74 - uwiez, uwiez * 0.89, Vector2(0.26,0.86), Color(0.94,0.89,0.67), scisk,513,1)
		blask(nadgarstek, 113, 81, ton("f7c466", 0.62*uwiez))
	else:
		blask(piers, 428, 384, ton("526c49", 0.54*grzebien))
		var fala: float = e(chwyt - 24,wyrzut + 6)
		var skraj: Vector2 = S - Vector2(138,6)
		var lewo: Vector2 = T + Vector2(154,0)
		_drewno(skraj, skraj + Vector2(-84,-174), lewo + Vector2(158,112), lewo, 64, nacisk, 887, 0.42, fala, 1)
		for j in range(4):
			var pos: Vector2 = lewo.lerp(skraj, r(1010 + j))
			olej(9 if j == 2 else 4, pos, Vector2((1 if j % 3 == 0 else -1) * (98 + 49*r(j+68)), 87 + 66*r(j+10)), -0.24 + 0.13*j, nacisk*e(g2+j*13, h1), Vector2(0.57,0.9),Color(0.67,0.73,0.62))

# Czarny podszyt. Współrzędne w obrębie pola 5 odpowiadają stawom kruka.
# Oś lotu przechodzi przez pierś. Po łokciu pracuje nadgarstek, dalej lotki.
func _kruk(p: Vector2, wys: float, kat: float, sila: float, k: int, zar: float) -> void:
	if sila <= 0.008 or not _wycinki.has(55):
		return
	var obraz: Texture2D = _paleta[5]
	var wycinek: Rect2 = _wycinki[55]
	var roz: Vector2 = obraz.get_size()
	var wychyl: float = k * 1.41 + f * (0.25 + 0.161 * r(370+k))
	var lotki: float = 0.69 * sin(wychyl - 0.96) + 0.31 * sin(wychyl)
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var segmenty: int = 22 if k<=321 else 13
	var policzek: float = sin(k*1.6+f*.115)
	var luk: float = .33+.18*sin(wychyl-1.6)
	for i in range(segmenty + 1):
		var x: float = float(i) / segmenty
		var ramie: float = smoothstep(0.23,0.83,x)
		var ruch: float = sin(wychyl-1.41-.56*ramie)
		var wachlarz: float = sin(5.4*x+wychyl*.75)
		for j in range(segmenty + 1):
			var y: float = float(j) / segmenty
			var skrzydlo: float = (1.0 - smoothstep(0.48,0.66,y)) * smoothstep(0.22,0.41,x)
			# W złożonym skrzydle przekroje dalej zachowują kolejność.
			# Górny brzeg ma ten sam zamach, bark zostaje na osi lotu.
			var przegub: float = smoothstep(.22,.41,x)
			var napiecie: float = maxf(0.,1.-y/.65)
			var zlozenie: float = (.26+.31*lotki)*(.11+.78*ramie)+.061*sin(wychyl)
			var boczny: float = (.08+.088*sin(wychyl-1.6))*(.11+.78*ramie)
			var ogon: float = smoothstep(0.5,0.98,x) * smoothstep(0.65,0.96,y)
			var q: Vector2 = Vector2(x - 0.34, y - 0.605)
			q.x += przegub*napiecie*(boczny+.014*ruch*ramie)
			q.y += przegub*napiecie*(zlozenie+napiecie*.012*ruch*ramie)
			q.y -= .17*ogon*cos(wychyl-.67)
			var krawedz: float = exp(-pow((y-luk+.27*(x-.5))*11.,2.))*skrzydlo
			var lotka: float = sin((y+.39*x)*31.+3.5*x)
			var blask_lotki: float = krawedz*(.32+.17*wachlarz+.08*lotka)*(.76+.33*zar)
			var chlod: float = (.11+.08*policzek)*ogon
			var swiatlo: float = .75+.24*skrzydlo*sin(wychyl-.8)+zar*(.95-x*.57)
			siatka.append(p + (q * wys).rotated(kat))
			barwy.append(Color(swiatlo+blask_lotki,.82*swiatlo+.11+.83*blask_lotki,.59+.36*swiatlo+.57*blask_lotki+chlod,sila))
			uv.append((wycinek.position + Vector2(x, y) * wycinek.size) / roz)
	_trasa(siatka, uv, barwy, segmenty + 1, segmenty + 1, obraz)
	if k<=321:
		var zrenica: Vector2 = p + (Vector2(-.1713,-.1231)*wys).rotated(kat)
		var zaplon: float = sila*(.51+.16*policzek+.31*zar)
		blask(zrenica,wys*.043,wys*.033,ton("ff953a",zaplon),kat)
		var wlos: Vector2 = Vector2(wys*.008,0).rotated(kat-.35)
		_slok(zrenica-wlos,zrenica-wlos*.47,zrenica+wlos*.44,zrenica+wlos,wys*.009,ton("ffaf55",zaplon),ton("fff4b1",zaplon),k)


func _podszyt() -> void:
	var grzbiet: Vector2 = A("rekwizyt") + Vector2(63, 117)
	var swieca: Vector2 = B("rekwizyt")
	var zlot: float = w(g1 - 20, chwyt, h3, 269)
	var zwroty := PackedVector2Array([Vector2(828, 387), Vector2(930, 527), Vector2(758, 303)])
	var powrot: float = e(h3 - 13, h3)
	if not przod:
		blask(grzbiet, 436, 301, ton("100f18", zlot * 0.9))
		blask(swieca, 197,186,ton("f9a446", w(chwyt,wyrzut,h2,h3)*0.81))
		# Cień i rozsypane pióra zdradzają stado wcześniej od pierwszego uderzenia.
		for i in range(9):
			var po: float = u(g1 - 18 + i * 7, h3 + 22 + r(192+i)*19)
			var p: Vector2 = tor(1, po, grzbiet, T + Vector2(133,4))
			p.y = T.y - 7 + 34*sin(i + 2.8 * po)
			olej(5, p, Vector2(256 * r(176+i)+69, 72 - 28*cos(9*po)), -0.22 + 0.21*sin(i), 0.58 * sin(PI*po), Vector2(0.5,0.5),Color(0.1,0.08,0.13))
		# Długie, chłodne rozdarcie powietrza od barku do zasłony.
		for j in range(3):
			var smuga := PackedVector2Array()
			for i in range(17):
				var q: float = e(g1 + 16*j, wyrzut + 7*j) * i / 16.0
				var p: Vector2 = tor(j,q,grzbiet,zwroty[j])
				p.y += 39 * sin(5*q - f*0.032+j) * sin(q*PI)
				smuga.append(p)
			_w_zgieciu(2, smuga, 167 + j*35, zlot * 0.62, true, Color(0.28,0.31,0.41), 2)
			impasto(smuga, 28+j*11, ton("101019",zlot), ton("322632",zlot*0.91), ton("9e735b",zlot*0.72), j+370, 1.3)
	for i in range(21):
		if przod != (i == 0 or i == 2 or i == 9 or i == 11):
			continue
		var j: int = i % 3
		var rusza: float = g1 - 13 + r(330+i)*81
		var kiedy: float = h1 if j == 0 else (h2 if j == 1 else h3-13)
		var prowadzacy: bool = i < 3
		if not prowadzacy:
			kiedy += (r(i+81) - 0.55)*58
		var z: float = u(rusza,kiedy)
		var ucieka: float = u(kiedy,273 + 12*r(100+i))
		var cel: Vector2 = zwroty[j]
		if not prowadzacy:
			cel += Vector2((r(970+i)-0.44)*303, (r(444+i)-0.5)*288)
		var p: Vector2 = tor(i, z, grzbiet + Vector2(28,-16), cel)
		p += Vector2(sin(z*PI)*64, sin(z*PI)*61*sin(i + 7.5*z))
		p += Vector2(-ucieka*(365+420*r(i)), -666*ucieka*ucieka + 77*ucieka*sin(i+6.6*ucieka))
		var odbicie: float = puls(kiedy+1, 7)
		var kat: float = 0.37 * cos(i + z*6.8) + 1.06*ucieka - 0.31*odbicie
		var wielkosc: float = (147 + 63*r(i+93)) if prowadzacy else 44 + 61*r(i+78)
		var widac: float = w(rusza, rusza+12, 237+17*r(i+36), 278)
		_kruk(p, wielkosc * (0.43 + 0.57 * z), kat, widac * (1.0 if prowadzacy else 0.72), i+319, odbicie)
	if not przod:
		return
	blask(A("oko"), 53,38,ton("ffa846",zlot*0.66))
	for i in range(14):
		var opad: float = u(g1 + 43 * r(i+89), h2 + 29*r(8+i))
		var p: Vector2 = grzbiet + Vector2(86*sin(6.7*opad+i)*opad - 337*opad*r(i+13),opad*(622*opad - 178*r(92+i)))
		_listowie(p, 14+18*r(411+i), opad*6+i, sin(opad*PI), i+5)
	for j in range(3):
		var kiedy: float = h1 if j == 0 else (h2 if j == 1 else h3 - 13)
		var punkt: Vector2 = zwroty[j]
		var rzucil: float = kiedy - (38 if j == 0 else 26)
		var zycie: float = w(rzucil, rzucil + 8, h3 if j == 2 else kiedy, h3 + 8 if j == 2 else kiedy + 9)
		if f < rzucil:
			continue
		# Płomień obrywa lotki. Na ostatniej, jeszcze rozgrzanej, trafia z powrotem do oka Guślarza.
		var knot := PackedVector2Array()
		var ogon: float = maxf(rzucil,f-17.0*.88)
		var czub: float = minf(f,h3 if j==2 else kiedy)
		for i in range(28):
			var wiek: float = lerpf(ogon,czub,i/27.)
			var q: float = clampf((wiek-rzucil)/(kiedy-rzucil), 0,1)
			var p: Vector2 = tor(j, q, swieca, punkt)
			if wiek > kiedy and j == 2:
				p = tor(0, clampf((wiek-kiedy)/13.0,0,1), punkt, B("oko"))
			knot.append(p)
		impasto(knot, 33+9*j, ton("81432a",zycie),ton("f2872e",zycie),ton("ffe9ab",zycie),45+j,2.4)
		_w_zgieciu(2, knot, -79, zycie * 0.73, true, Color(1.13,0.72,0.42),2)
		blask(knot[27],107,73,ton("ef992f",zycie*0.83))
		for i in range(3):
			var indeks: int = 4+7*i
			var golen: Vector2 = (knot[indeks+6]-knot[indeks]).normalized().orthogonal()
			var wlos: Vector2 = golen*(7+3*j)*sin(2.4*i-.089*f)
			var tli: float = zycie*(.61+.28*sin(.15*f+i))
			_slok(knot[indeks],knot[indeks+2]+wlos,knot[indeks+4]+wlos*1.49,knot[indeks+6],4.7+1.1*i,ton("923f25",tli),ton("ffdda3",tli),172+i)
		var uderza: float = puls(kiedy, 5)
		blask(punkt,178,142,ton("ffc957",0.79*uderza))
		blask(Vector2(punkt.x,S.y),254,67,ton("c78441",0.63*uderza))
		for i in range(14):
			var k: int = i + 73*j
			var q: float = u(kiedy - 4 + 8*r(k), kiedy + 48 + r(k+44)*31)
			if q <= 0 or q >= 1:
				continue
			var p: Vector2 = punkt + Vector2((r(12+k)-0.64)*410*q+22*sin(q*9.61+k), (637*q-327*r(k+18))*q)
			p.y = minf(p.y, S.y + 24*r(k+61))
			var wys: float = 13 + 73*pow(r(k+91),1.6)
			var skos: float = k + q * (2.1 + r(k+38)*6.7)
			olej(6, p, Vector2(wys*(0.39+0.56*sin(6.8*q+k)),wys), skos, sin(PI*sqrt(q)), Vector2(0.52,0.46), Color(0.8+0.8*uderza,0.79+0.62*uderza,0.82),2)
	var oko: Vector2 = B("oko")
	_politura(6, zwroty[2].lerp(oko,powrot), Vector2(-132,75), 0.83+0.46*powrot, w(h3-15,h3-10,h3+1,h3+10),Vector2(.2,.8), Color(1.46,1.22,0.89),puls(h3,6),310,2)
	blask(oko, 147,126,ton("ffca6c",0.84*puls(h3,6)*moc))
	blask(swieca, 108,76,ton("29202d",w(h3-3,h3+3,241,275)))

# Serce pnia. Podskórne słoje wynikają kolejno zza krawędzi darni.
# Wyrzuca środek rdzenia. Dwie strony pęknięcia mają różny moment bezwładności.
func _serce() -> void:
	var reka: Vector2 = A("dlon")
	var nasada: Vector2 = S + Vector2(-188, 0)
	var cel: Vector2 = T + Vector2(17, 9)
	var bije: float = puls(g1, 9) * 0.41 + puls(g2, 8) * 0.62 + puls(chwyt, 9)*0.84 + puls(wyrzut,6)
	var zar: float = w(g1 - 20, chwyt, wyrzut+3, h1+12)
	var ziemia: float = w(chwyt-9, wyrzut, 253, 286)
	var wyrasta: float = e(h1 - 13, h2 - 3)
	var pekniecie: float = e(h2 - 9,h3 + 4)
	var zwala: float = e(h2 - 1,h3 + 6)
	var rosnie: float = w(h1 - 17,h1, h3+24,281)
	var korona: float = puls(h1, 4) + 0.64*puls(h2-2, 5) + 0.83*puls(h3+1, 6)
	if not przod:
		blask(A("piers"),207,183,ton("da7736",zar*0.52))
		blask(nasada,332,138,ton("e79537",zar*0.76))
		blask(cel - Vector2(0,123),462,318,ton("c46624",rosnie*(0.39+0.69*korona)))
		_sciolka(cel,617,ziemia,24)
		# Trzy odległe przekroje przemieszczają się pod niezerwaną skórą korzeni.
		for j in range(3):
			var czas: float = wyrzut - 19 + 10*j
			var kon: float = h1 - 4 + 5*j
			var q: float = e(czas,kon)
			var p: Vector2 = tor(j,q,nasada,cel)
			p.y = nasada.y + (p.y-nasada.y) * 0.12 - 17 * sin(PI*q)
			var wielkosc: float = 127 + 87*j + 114*q
			var zyje: float = w(czas - 9,czas+2,kon-5,kon+15)
			var nachyl: float = -0.21 + 0.27 * sin(j+q*3.86)
			_politura(7,p,Vector2(wielkosc,56 + 75*zyje),nachyl,zyje*0.94, Vector2(0.52,0.64), Color(1.11,0.77+0.2*q,0.69),zyje,149+j)
			blask(p,233,93,ton("ea8c3f",zyje*0.49),nachyl)
		for j in range(8):
			var k: int = j + 511
			var p: Vector2 = nasada.lerp(cel, 0.12 + j*0.119)
			p.y += r(k)*31 - 17
			var czas: float = wyrzut - 15 + j * 4
			var wypor: float = w(czas - 7,czas+8, czas+18,czas+48)
			_odlamek(p-Vector2(7,46*wypor), 113 + 58*r(k+18), -0.18 + (r(k+1)*1.8-0.8)*wypor, ziemia*e(czas-9,czas+10), k,0.60+0.31*wypor, 0.39 + 0.38*wypor)
			if j % 3 == 1:
				_strzep(p,czas,-2.5,0.8,k,12)
		var cieplo: Vector2 = cel - Vector2(2, 87 + 66*wyrasta)
		_politura(7,cel,Vector2(348, 97 + 179*wyrasta*(1-0.61*zwala)),-0.05,rosnie,Vector2(0.5,0.87),Color(1.21,0.92,0.79),korona,391)
		blask(cieplo,247,146,ton("ffb849",korona*rosnie*0.81))
		olej(8,cieplo,Vector2(162,226)*wyrasta,-0.32,w(h1-9,h1+3,h2-2,h3+1),Vector2(.5,.71),Color(1.12,0.88,0.63),3)
	else:
		var sila: float = w(g1-16,g2,wyrzut-4,wyrzut+11)
		var palec: Vector2 = reka + Vector2(-13,10)
		var szer: float = 68 + 53*zar + 17*bije
		blask(palec+Vector2(0,21),szer*.5,33,ton("30161a",sila*.83),-.27)
		_politura(7,palec,Vector2(szer,63+41*bije),-0.28 + 0.25 * sin(f*0.063),sila,Vector2(0.52,0.23),Color.WHITE,bije,380)
		blask(palec,154,129,ton("ffbe59",zar*0.36 + bije*0.57))
		var dotyk: float = w(wyrzut-18,wyrzut-3,wyrzut+6,wyrzut+18)
		_drewno(palec, palec+Vector2(-56,57), nasada+Vector2(24,-109), nasada, 103, dotyk, 249, 0.8, e(wyrzut-16,wyrzut),6)
		_strzep(nasada, wyrzut - 4,-6,1.06,82)
	if rosnie < 0.01:
		return
	# Sprężona biel wychodzi spod stóp. Na szczycie rozszczepia się
	# wzdłuż włókien i wywraca całe płaty w stronę Leszego.
	var powietrze: float = w(h1 - 15,h1 + 3,h2 + 5,h3 + 25)
	if powietrze > 0.008:
		for j in range(3):
			if przod != (j == 2):
				continue
			var start: float = h1 - 12 + j * 3
			var lot: float = e(start,h2 + 5*j)
			var spada: float = e(h2 - 1 + j*4,h3 + 16 + j*4)
			var wyrwa: float = sin(PI * spada)
			var chwila: float = 0.37 + 0.6 * puls(h2 + j*3,9)
			var z: Vector2 = cel + Vector2(63 + 44*j, 18)
			var szer: float = 437 if j == 0 else (267 if j == 1 else 311)
			var wys: float = 347 if j == 0 else (448 if j == 1 else 157)
			var hak: Vector2 = z + Vector2(szer + 193*spada, -wys*(1.-spada) - 53*wyrwa)
			var pod: Vector2 = z + Vector2(175,-44-111*lot + 97*spada)
			var nad: Vector2 = hak + Vector2(-106 - 74*wyrwa,114-191*spada)
			var os := PackedVector2Array()
			for i in range(24):
				var q: float = i/23.0 * lot
				var p: Vector2 = z.bezier_interpolate(pod,nad,hak,q)
				p.y += 39*sin(6.7*q + j*2.7 + f*0.068)*sin(q*PI)
				os.append(p)
			var zaplon: float = powietrze * smoothstep(0.0,0.27,lot)
			impasto(os,62-13*j,ton("4a2720",zaplon),ton("ba6833",zaplon),ton("fcca63",zaplon),337+j,1.9)
			_w_zgieciu(6,os,137-22*j,zaplon*0.9,false,Color(1.0+.23*chwila,.81+.13*chwila,.68))
			blask(os[18],175,137,ton("e89041",zaplon*.45))
			# Żywica odsłania się za pęknięciem, stygnie od nasady.
			for i in range(5):
				var indeks: int = 2+3*i
				var szerokosc: float = 6+7*r(104+i+j)
				var bok: Vector2 = os[indeks].direction_to(os[indeks+8]).orthogonal()
				var kier: Vector2 = bok*(.67-r(135+i+7*j))*27.
				var od: Vector2 = os[indeks]+kier
				var szyja: Vector2 = os[indeks+3]+kier*1.6
				var trzewia: Vector2 = os[indeks+6]+kier*.74
				var do_: Vector2 = os[indeks+8]+kier*.39
				var stopien: float = zaplon*(.23+.46*puls(h1+4*i+j*3,8.3))*(1.-.72*spada)
				_slok(od,szyja,trzewia,do_,szerokosc,ton("87502e",stopien),ton("ffe096",stopien),369+j+i)
				_slok(od-bok*3.,szyja-bok*6.,trzewia-bok*4.,do_,szerokosc*.35,ton("63291b",stopien),ton("ed9b47",stopien),327+i)
			if j == 0:
				_zwis(os[17],131,1.18*lot-.65*spada,zaplon*.86,33)
			for i in range(8):
				var k: int = 181+i+j*41
				var rozpad: float = u(h1 + 3 + i*1.6,h3+17+11*r(k+87))
				var p: Vector2 = os[10+i] + Vector2(46 + r(k)*113,-121-r(57+k)*110)*sin(PI*rozpad)
				var dl: float = (23 + r(k+2)*74)*(1.0-rozpad*.58)
				var odleglosc: float = smoothstep(25.,425.,cel.y-p.y)
				var podloze: Vector2 = Vector2(p.x+19*odleglosc,cel.y+20*r(k)-10)
				blask(podloze,dl*(.58+.33*odleglosc),dl*.15,ton("291415",sin(PI*rozpad)*zaplon*(.53-.31*odleglosc)))
				_odlamek(p,dl,i+5*rozpad,sin(PI*rozpad)*zaplon,k,0.76+0.38*chwila)
		if not przod:
			var grzbiet: Vector2 = cel + Vector2(-82,0)
			var skok: float = e(h1-9,h2+2)
			var lot: float = e(h2-3,h3+12)
			var krawedz: Vector2 = grzbiet + Vector2(-141-87*lot,-356*(1-lot))
			_drewno(grzbiet,grzbiet + Vector2(-189,-133),krawedz+Vector2(-39,96),krawedz,79,powietrze,191,.49+.41*korona,skok,6)
			_strzep(grzbiet-Vector2(102,131),h1+7,-7,1.03,34,29)
			blask(cel - Vector2(-48,111),265,219,ton("ef963d",0.73*powietrze*moc))
			blask(cel + Vector2(292,-18),386,94,ton("bb702d",.61*powietrze))
			for j in range(2):
				var t: float = e(h1-15+j*2,h3+14)
				var p: Vector2 = cel + Vector2(159+337*t,-68-111*sin(t*PI)-61*j)
				olej(2,p,Vector2(431,214+49*j),-0.64+0.53*t,powietrze*.53,Vector2(.44,.55),Color(.81,.52,.32),2)
	# Oddzielona kora odgina się po włóknie, lewy płat zahacza o opadającą stopę.
	for j in range(7):
		if przod != (j == 1 or j == 4 or j == 6):
			continue
		var bok: float = -1.0 if j%2 == 0 else 1.0
		var korzen: Vector2 = cel + Vector2((31 + 79*r(147+j))*bok, 9 - 18*r(411+j))
		var wysokosc: float = (134 + 177 * r(j + 197)) * wyrasta * (0.66 if przod else 1.0)
		var wykrzywienie: float = e(h2 - 7 + 7*r(j),h3 + 4 + 16*r(j+14))
		var kat: float = bok*(0.09+0.33*r(117+j) + 1.13*wykrzywienie - 0.18*puls(h3+8+j, 4))
		var kon: Vector2 = korzen + Vector2.UP.rotated(kat) * wysokosc
		var gr: float = 78 + r(j + 31)*68
		_drewno(korzen, korzen.lerp(kon,0.22)+Vector2(23*bok,-19), korzen.lerp(kon,0.76)+Vector2(-43*bok,9), kon, gr*0.57, rosnie,578+j,0.31 + 0.61*korona,1.0,6)
		_politura(6,korzen,Vector2(gr*bok,maxf(21,wysokosc)*1.1),kat-bok*0.19,rosnie,Vector2(0.23,0.87),Color(0.74+0.38*korona,0.7+0.33*korona,0.63),korona,343+j)
		if j == 2 or j == 3:
			_zwis(kon,102 - 65*zwala, -0.36*bok*pekniecie, rosnie, 62+j)
	if przod:
		var celuj: Vector2 = B("stopa").lerp(B("tyl"),0.54)
		blask(celuj, 219, 92, ton("ffba60", 0.71*korona*moc))
		_strzep(cel, h1 - 4, 0.83,1.21,198,30)
		_strzep(cel-Vector2(11,173), h2 - 5, 2.71,1.18,478,26)
		_strzep(cel, h3-2,-2.37,0.93,590,19)
		# Na uderzenie obu pięt odpowiada niski obłok bielu i mączki drzewnej.
		for i in range(5):
			var bok: float = 1.0 if i%2 == 0 else -1.0
			var pych: float = e(h3-2+i, h3+32+i)
			var p: Vector2 = cel + Vector2(bok*(75+187*pych)*r(341+i),-34*pych)
			olej(2, p, Vector2(bok*(189+133*pych), 81+98*r(34+i)), bok*(-0.18+0.27*sin(i)), w(h3-4+i,h3+7+i,h3+14+i,274)*0.46,Vector2(0.37,0.64),Color(0.67,0.54,0.39),2)

# Poroże głodu. Cień z grzbietu rośnie za głową Leszego.
# Wyrasta z niego ciężar pochylonego łba. Pierwsza tyka wchodzi pod gardę,
# druga cofa łokieć. Po obrocie między rozwidleniami zostaje źdźbło paproci.
func _poroze() -> void:
	var rog: Vector2 = A("rekwizyt")
	var reka: Vector2 = B("dlon")
	var oko: Vector2 = A("oko")
	var szarza: float = e(wyrzut - 17, h1)
	var chwyta: float = e(h1 - 4, h2 + 5)
	var miazdzy: float = e(h2, h3)
	var odskok: float = e(h3 - 1, h3 + 38)
	var drga: float = 0.8*puls(h1, 5) + 0.74*puls(h2+1, 5) + puls(h3, 5)
	var pelnia: float = w(g1-20, chwyt, h3 + 7, 282)
	var lapa: Vector2 = reka + Vector2(72 - 39*chwyta,71 - 59*chwyta - 24*miazdzy)
	var atak: Vector2 = lapa + Vector2(82 + 32*drga, 44 - 87*chwyta)
	var grzywa: Vector2 = tor(2, szarza, rog+Vector2(7,69), atak)
	grzywa += Vector2(98,18) * sin(PI*szarza)
	grzywa = grzywa.lerp(rog+Vector2(71,61), odskok)
	var czaszka: Vector2 = oko + Vector2(30,53)
	var kark: Vector2 = czaszka.lerp(grzywa, 0.42)
	var ryczy: float = w(g2-17, wyrzut+3, h3-2, h3+34)
	if not przod:
		blask(rog,252,205,ton("af7343",pelnia*0.68))
		blask(grzywa,329,281,ton("130f19",ryczy))
		# Naciągnięty cień przenosi ciężar poroża ponad prześwitem polany.
		for j in range(4):
			var strona: float = 1 if j == 0 else -1
			var os := PackedVector2Array()
			for i in range(18):
				var t: float = i/17.0
				var od: Vector2 = rog + Vector2(49+21*j, 30+61*j)
				var do_: Vector2 = grzywa + Vector2(37*j,27*j)
				var p: Vector2 = od.bezier_interpolate(od+Vector2(-123,171),do_+Vector2(102,-167),do_,t)
				p.y += 39 * sin(6*t + j - f*0.052) * sin(t*PI)
				os.append(p)
			_w_zgieciu(2,os,208 * strona,0.65*ryczy,true,Color(0.33,0.28,0.31),2)
			impasto(os,78+12*j,ton("14131d",ryczy),ton("332625",ryczy),ton("774738",ryczy),417+j,2.4)
		_drewno(czaszka, kark+Vector2(88,121),grzywa+Vector2(82,-136),grzywa, 83, ryczy, 357,0.14+0.38*drga, 1,6)
		var barwa: Color = Color(0.57+0.42*drga,0.51+0.29*drga,0.47+0.23*drga)
		_politura(8,grzywa + Vector2(45,53),Vector2(-387,-285)*pelnia,-0.41 + 0.89*chwyta - 0.59*miazdzy,pelnia,Vector2(.33,.84),barwa,.5*drga,192)
		_politura(8,grzywa+Vector2(157,87),Vector2(302,238)*pelnia,0.38 + 0.35*szarza,pelnia*0.84,Vector2(.33,.88),Color(.41,.34,.31),.28*drga,438)
		blask(lapa,261,218,ton("827741",0.57*pelnia))
		var ziemia: Vector2 = Vector2(grzywa.x+31,T.y)
		olej(8,ziemia,Vector2(-635,117)*pelnia,0.04,pelnia*0.83,Vector2(.47,.56),Color(.12,.1,.17))
		for j in range(5):
			var start: float = wyrzut - 8 + 5*j
			var p: Vector2 = S.lerp(T,0.22+0.13*j)
			_strzep(p,start,-4,0.53,28+j,9)
			_sciolka(p,179,w(start,start+8,236,277)*0.63,j+79)
		return
	blask(oko,85,62,ton("eda345",pelnia*0.62))
	blask(reka,117,129,ton("daab5a",0.41*pelnia+0.35*drga))
	# Opór pochodzi z trzech różnych części roślinnej gardy.
	var wzrost: float = e(g2-27,chwyt+3)
	var opor: float = w(g2-24, chwyt+3, h3-2, h3+7)
	var kat: float = -0.61 - 0.74*chwyta + 0.39*miazdzy + 0.084*drga
	var bok: Vector2 = Vector2(16, 97).rotated(kat)
	for j in range(3):
		var kiedy: float = h1 if j == 0 else (h2 if j == 1 else h3)
		var od: Vector2 = lapa + (bok * (j-1)*0.55)
		var t: float = u(kiedy-1, kiedy+41)
		var lot: Vector2 = Vector2((-262 + 192*j) * t, (733*t - 229 - 67*j)*t)
		var p: Vector2 = od + lot
		p.y = minf(p.y, T.y - 7)
		var rot: float = kat - 0.66 + 0.84 * j + (1.0-j*0.81)*t*5.1
		var m: float = wzrost * (1.0 - 0.56*sqrt(t))
		var swiatlo: float = puls(kiedy+1,6.)
		var sila: float = w(g2-24,chwyt+5,kiedy+28,kiedy+54)
		var nacisk: float = sila*(1.-smoothstep(.0,.11,t))
		blask(p+Vector2(12,13),85,62,ton("211920",nacisk*.38),rot)
		var krawedz: float = 1.-.17*sin(PI*t)*sin(t*4.3+j)
		_politura(1 if j == 1 else 6,p,Vector2(123*krawedz,183)*m,rot,sila,Vector2(.37,.63),Color(.89,.88,.62),swiatlo,833+j,1)
		_strzep(od,kiedy,-3,0.69,52+j,11)
	_politura(5, lapa, Vector2(148,185)*wzrost,kat,opor,Vector2(0.57,0.63),Color(0.86,0.92,0.71),drga,631,1)
	# Po złamaniu trzeci ruch szyi strząsa blaszki, odłamek jedzie z rogiem.
	var haczyk: Vector2 = grzywa + Vector2(-14,28)
	var kier: float = -0.46 + 0.77*chwyta - 0.67*miazdzy - 0.18*drga
	var skala: float = pelnia * (0.48 + 0.52*szarza)
	blask(haczyk+Vector2(-39,-21).rotated(kier),122*skala,54*skala,ton("261317",pelnia*opor*.67),kier)
	_politura(8, haczyk, Vector2(-305,246)*skala,kier,pelnia,Vector2(.25,.69), Color(.89+.41*drga,.76+.34*drga,.69+.13*drga),.32+.52*drga,449)
	var trzazga: Vector2 = haczyk + Vector2(-91,-61).rotated(kier)*skala
	var odprysk: float = w(h3-5,h3+1,261,284)
	_politura(1, trzazga, Vector2(62,115)*odprysk, -0.45 + odskok*0.97, odprysk,Vector2(.21,.82),Color(1.02,0.96,0.73),drga,134,1)
	blask(trzazga,89,61,ton("eabd59",0.72*odprysk))
	blask(lapa,204,182,ton("fcca76",drga*0.82*moc))
	blask(B("piers"),162,141,ton("d97935",puls(h3+4,7)*0.79))
	for i in range(16):
		var wiek: float = u(h3 - 5 + 9*r(33+i), 260 + 21*r(148+i))
		var p: Vector2 = lapa + Vector2((r(131+i)-.6)*758*wiek, wiek*(864*wiek-346*r(44+i)))
		p.y = minf(T.y + 21*r(i),p.y)
		_listowie(p, 14+56*r(77+i), i+6*wiek, sin(PI*sqrt(wiek)), 293+i)
