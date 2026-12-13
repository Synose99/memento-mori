# Wodnik. Mały ruch błony między palcami daje początek pracy całego starorzecza.
extends "res://teatr/efekty/pedzel.gd"

func maluj() -> void:
	if f <= g1 - 20 or f >= 287.0:
		return
	match nr:
		1: _nurt()
		2: _zaciag()
		3: _oddech()
		4: _lawica()
		5: _rozmycie()


# Dla szerokiej wody promień krzywizny bywa krótszy niż pół szerokości fali.
# Dlatego sąsiednie przekroje pozostają równoległe. Nacisk zmienia rozstaw
# włosia, a składowa poprzeczna przenosi ruch grzywy, płetwy lub ogona.
func _powloka(indeks: int, os: PackedVector2Array, szer: float, sila: float, poziom: bool = true, tint: Color = Color.WHITE, skad: int = 6, k: int = 0, cieplo: float = 0.0) -> void:
	var n: int = os.size()
	if n < 3 or absf(szer) < 0.81 or sila < 0.005:
		return
	var dlugosc: float = os[0].distance_to(os[n-1])
	if dlugosc < 2:
		return
	var t: Vector2 = (os[n-1]-os[0])/dlugosc
	var normal: Vector2 = t.orthogonal()
	var widoczne: float = smoothstep(0.0,0.19,dlugosc/absf(szer))*sila
	var papier: Texture2D
	var wycinek: Rect2
	var farbowany: bool = indeks == 0
	if farbowany:
		papier = _pigmenty[posmod(k,4)]
		wycinek = Rect2(Vector2.ZERO, papier.get_size())
	else:
		if not _wycinki.has(10*skad+indeks):
			return
		papier = _paleta[skad]
		wycinek = _wycinki[10*skad + indeks]
	var roz: Vector2 = papier.get_size()
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var warstwy: int = 8 if farbowany else 2
	var mul: Color = ton("101b25").lerp(ton("372222"),cieplo)
	var szklo: Color = ton("265253").lerp(ton("906341"),cieplo)
	var swiatlo: Color = ton("adc4b7").lerp(ton("ffce79"),cieplo)
	var ryba: bool = indeks == 6 and skad == 6
	var cien: float = 1.0 if ryba else smoothstep(0.0,0.87,dlugosc/absf(szer))
	var skala: float = 1.0 if ryba else minf(1.0,0.46+1.27*dlugosc/absf(szer))
	for i in range(n):
		var q: float = float(i)/(n-1)
		var prog: float = maxf(0.0, sin(PI*q))
		var z: Vector2 = os[0].lerp(os[n-1],q)
		var pkt: Vector2 = os[i]
		if i>0 and i<n-1 and not ryba:
			pkt = pkt*0.52 + (os[i-1]+os[i+1])*0.24
		var krzywa: float = (pkt-z).dot(normal)*(0.71+0.29*cien)
		var s: Vector2 = z + normal*krzywa
		var nacisk: float = 1.0
		if farbowany:
			nacisk = (0.057 + 0.94*sqrt(prog)) * (0.97 + .08*sin(k+11*q))
		elif not ryba:
			nacisk = 0.68 + 0.32*sqrt(prog)
		var ogon: float = smoothstep(0.57,.96,q)
		var blik: float = 0.39 + 0.16*sin(9*q+k+0.041*f)
		var polysk: float = 0.70 + 0.27*cos(12*q-f*0.069+k)
		for j in range(warstwy):
			var v: float = float(j)/(warstwy-1)
			var col: Color = tint
			if farbowany:
				col = mul.lerp(szklo,1.0-0.73*absf(v-.46)*2)
				var grzbiet: float = exp(-pow((v-blik)*6.7,2.0))
				col = col.lerp(swiatlo,grzbiet*polysk)
			elif ryba:
				col = tint * (0.93 + 0.14*cos(8.7*q+0.25*f+k) + 0.08*ogon)
			col.a = tint.a*widoczne
			siatka.append(s + normal*((0.5-v)*nacisk*szer*skala))
			uv.append((wycinek.position+(Vector2(q,v) if poziom else Vector2(v,1.0-q))*wycinek.size)/roz)
			barwy.append(col)
	_trasa(siatka,uv,barwy,n,warstwy,papier)


# Rozdział ciepłego odbicia nieba i śniedzi płynącej pod powierzchnią.
func _strumien(os: PackedVector2Array, szer: float, sila: float, k: int, zar: float = 0.0, piana: float = 0.0) -> void:
	if sila <= 0.007 or szer < 0.8 or os.size() < 3:
		return
	var wez: float = -1.0 if os[0].x > os[os.size()-1].x else 1.0
	_powloka(0,os,szer*wez,sila,true,Color.WHITE,6,k,zar)
	if piana > 0.012:
		_powloka(2,os,szer*2.08*wez,sila*piana,true,Color(0.74 + 0.33*zar, 0.92, 0.98-0.26*zar))


func _prad(p: Vector2, c1: Vector2, c2: Vector2, kon: Vector2, szer: float, sila: float, k: int, zar: float, piana: float, zasieg: float = 1.0) -> void:
	if sila <= 0.01 or zasieg < 0.02:
		return
	var os := PackedVector2Array()
	for i in range(22):
		var q: float = zasieg * i / 21.0
		var wez: Vector2 = p.bezier_interpolate(c1,c2,kon,q)
		var n: Vector2 = p.bezier_derivative(c1,c2,kon,q).normalized().orthogonal()
		var grzbiet: float = 0.105 * sin(11.9*q+k-0.071*f) + 0.023 * sin(22.0*q-0.107*f+k)
		os.append(wez + n * szer * grzbiet * sin(PI*q))
	_strumien(os, szer, sila, k, zar, piana)


# Rzut z oporem. Podświetlone brzuszki kropli wyprzedzają pył wodny,
# który opada jeszcze po uderzeniu ciężkiej wody.
func _bryzg(p: Vector2, kiedy: float, wiatr: float, impet: float, k: int, ile: int = 29, mul: float = 0.0) -> void:
	var wiek: float = f - kiedy
	if wiek <= 0.0 or wiek >= 72:
		return
	for i in range(ile):
		var j: int = k * 53 + i
		var t: float = wiek - r(724 + j)*5.7
		if t < 0.0:
			continue
		var masa: float = pow(r(j + 123),1.9)
		var g: float = 0.297 + 0.21*masa
		var vy: float = -impet * (0.32 + r(j + 9) * 0.69) * (0.75 + 0.25 * moc)
		var vx: float = wiatr + 21 * (r(j) - 0.5)
		var opor: float = 1.0 / (1.0 + t*(0.016 + 0.022 * (1-masa)))
		var kropla: Vector2 = p + Vector2(vx*t*opor + (r(j+80) - 0.5)*39, (vy+g*t)*t)
		var brzeg: float = T.y + 24*r(j+412)
		if kropla.y > brzeg:
			continue
		var kier: Vector2 = Vector2(vx*opor*opor,vy+2*g*t)
		var wys: float = 2.5 + 10.4*masa
		var nacisk: float = smoothstep(0.0,2.4,t) * (1.0-smoothstep(42.0,68.0,t))
		var lin: Color = Color(0.86 + 0.19*mul,0.96 - 0.18*mul,1.08 - 0.45*mul)
		if masa > 0.67:
			olej(8, kropla, Vector2(wys*0.69,wys+0.38*kier.length()),kier.angle()-1.53,nacisk*0.89,Vector2(.44,.67),lin,1)
		else:
			var kolor: String = "bfd5cc" if i % 3 == 0 else ("cbaa78" if mul > 0.45 else "809d9e")
			plama(kropla, wys*0.61 + 0.12*kier.length(),wys*0.32,ton(kolor,nacisk*0.79),kier.angle())


# Woda osiada po obu stronach przerwanej darni. Ukośne pasma
# kładą się coraz niżej, aż zostają tylko połyski na dnie.
func _osad(p: Vector2, szer: float, sila: float, k: int, parcie: float = 0.0, cieplo: float = 0.0) -> void:
	if sila < 0.01:
		return
	blask(p,szer*0.69,98,ton("092027",0.76*sila))
	for i in range(6):
		var j: int = i + k*23
		var bok: float = 1.0 if r(j+59) < 0.56 else -1.0
		var przes: Vector2 = Vector2(szer*(r(j+662)-0.45)*0.82,46*(r(j+90)-0.53))
		var dlon: float = sin(j*4.3 + f*0.074)
		var roz: Vector2 = Vector2(bok*szer*(0.33+0.37*r(580+j)), 31+11*dlon+parcie*64*r(j+23))
		var tonacja: Color = Color(0.48+0.42*cieplo,0.61+0.09*dlon,0.72-0.28*cieplo)
		olej(2,p + przes + Vector2(18*dlon,-12*parcie),roz,0.12*(r(j)-0.5),sila*(0.46+0.23*r(j+46)),Vector2(.5,.52),tonacja)


func _rozchodzenie(p: Vector2, kiedy: float, szer: float, k: int, przewaga: float = 0.0) -> void:
	var ruch: float = u(kiedy,kiedy+53)
	if ruch <= 0 or ruch >= 1:
		return
	var q: float = 1 - pow(1-ruch,1.73)
	var al: float = sin(PI*sqrt(ruch))
	for j in range(2):
		var bok: float = -1 if j == 0 else 1
		var nacisk: float = (1 + przewaga*bok) * (0.7 + 0.42*r(81+j+k))
		var s: Vector2 = p + Vector2(bok*szer*q*nacisk,7*sin(k+j)+3*q)
		var kon: Vector2 = s + Vector2(bok*(47+99*q),-3)
		var skl: Vector2 = p.lerp(s,0.74) + Vector2(-4, 17*nacisk*al)
		_prad(p,skl,s - Vector2(13*bok,31*al),kon,(9+19*al)*nacisk,al*0.9,k+j,0.09,0.97)

# Nurt pod skórą. Grzbiet biegnie pod ziemią od prawej do lewej.
# Po odebraniu odbicia ciepły brzeg przechodzi za tylną nogę i odwraca kierunek.
func _nurt() -> void:
	var reka: Vector2 = A("dlon")
	var zrodlo: Vector2 = S + Vector2(-171, 4)
	var tyl: Vector2 = B("tyl")
	var stopa: Vector2 = B("stopa")
	var oparcie: Vector2 = stopa.lerp(tyl,0.51)
	var narodziny: float = w(g1 - 20, g2 - 7, h3 + 15, 268)
	var podcina: float = e(chwyt - 21, wyrzut+2)
	var zrywa: float = e(wyrzut - 6, h1 + 6)
	var impet: float = w(wyrzut - 16,h1, h3+5,267)
	var kotla: float = puls(h1, 6) + 0.69*puls(h2+1, 7) + puls(h3, 5)
	var powrot: float = e(h3 - 1, 265)
	var nos: Vector2 = zrodlo.lerp(T + Vector2(-176,-9), podcina)
	nos += Vector2(-33,0) * sin(PI*podcina)
	var cieplo: float = 0.43 + 0.21*sin(f*0.063)
	var brzeg: Vector2 = oparcie + Vector2(63,-81)
	var lom: Vector2 = brzeg.lerp(reka,0.47) + Vector2(-3,42+68*powrot)
	if not przod:
		_osad(zrodlo.lerp(nos,0.52), zrodlo.distance_to(nos) + 261, narodziny, 42, 0.45 + 0.3*kotla)
		blask(nos,334,99,ton("609694", narodziny*0.7))
		blask(lom,481,246,ton("193335",impet*0.79))
		# Najniższa struga przebiega na wysokości cholewki.
		var pod: Vector2 = nos + Vector2(-17,23)
		_prad(zrodlo,zrodlo + Vector2(-111,-171),pod + Vector2(194,47),pod,118,narodziny,19,0.22,0.95)
		var leci: float = w(g2-26,chwyt,wyrzut+8,h1+2)
		var fala: Vector2 = tor(2,podcina,zrodlo,tyl)
		fala.y = T.y + (fala.y - T.y) * 0.095
		olej(1,fala,Vector2(238,127+71*podcina),-0.18,leci,Vector2(0.38,0.86),Color(0.7,0.83,0.86))
		# Wyrwana od tyłu woda unosi resztki trzcin, wyżej od kolan.
		var kolano: Vector2 = tyl + Vector2(-91,20)
		var narasta: float = w(wyrzut-18,h1+2,h2+2,h3+26)
		var ramie: Vector2 = kolano + Vector2(26 + 161*e(h1,h3),-292*narasta)
		_prad(kolano,kolano+Vector2(-127,-142),ramie-Vector2(32,7),ramie+Vector2(117,71),127,narasta,36,0.32,0.84)
		olej(1,kolano,Vector2(-311,361)*(.58+.42*narasta),0.19,narasta,Vector2(.58,.93),Color(.81,.94,.98))
		olej(9,kolano+Vector2(-54,-4),Vector2(-169,167),0.26+0.69*zrywa,narasta,Vector2(.55,.87),Color(.71,.81,.76))
		blask(tyl-Vector2(12,82),204,201,ton("83bda1",0.67*narasta))
		# Woda nieświadomie naśladuje wygięcie grzbietu przewoźnika.
		var a: Vector2 = brzeg + Vector2(183,-167*impet)
		var b: Vector2 = reka + Vector2(-191,317-142*kotla)
		_prad(brzeg, a, b, reka, 164+34*kotla,impet,302,0.08,0.57)
		var podloze: Vector2 = brzeg+Vector2(33,81)
		_prad(podloze, lom + Vector2(-171,134), lom + Vector2(67,207), reka + Vector2(11,14),114,impet,893,0.46,0.74)
		olej(1, lom+Vector2(21,51),Vector2(-317,263+46*kotla), -0.07-0.29*kotla,impet,Vector2(.57,.53),Color(.84,.9,.91))
		for i in range(10):
			var t: float = u(wyrzut - 11 + 42*r(259+i), h3 + 5+29*r(154+i))
			var p: Vector2 = brzeg.bezier_interpolate(a,b,reka,t)
			var wysokosc: float = 36 + 89*r(i+508)
			p.y += 53 * sin(t*9.41+i) * sin(t*PI)
			if i == 2 or i == 7:
				olej(9,p,Vector2(-wysokosc,wysokosc*.68),0.83+2.6*t,sin(t*PI),Vector2(.5,.4),Color(.74,.82,.62))
			else:
				olej(2,p,Vector2(-wysokosc*1.93,wysokosc),-0.51+0.52*sin(t*9.41+i),sin(t*PI)*0.84)
		return
	blask(reka,131,116,ton("a1d1b3",narodziny*0.46+0.31*kotla))
	blask(A("glowa")+Vector2(-19,61),110,97,ton("78afa4",0.41*narodziny))
	blask(B("brzuch")+Vector2(-14,87),183,164,ton("6ba8b5",0.58*impet*moc))
	var spietrza: float = w(g1-20,g1+22,wyrzut+14,h3+13)
	_prad(reka,reka + Vector2(-118,59),zrodlo+Vector2(-88,-68),zrodlo,58,spietrza,91,cieplo,0.78,e(g1-17,g2))
	olej(9,reka,Vector2(85,-143)*(0.65+0.35*spietrza),-0.33+0.24*sin(f*.11),spietrza,Vector2(0.54,.87))
	# Pozornie odwrócona kaskada zapina się na kostce i przesuwa po goleni zamiast po ziemi.
	var lina: Vector2 = stopa + Vector2(-6,-18)
	var bark: Vector2 = reka+Vector2(-17,9)
	var falowanie: float = 0.23*sin(f*0.18)
	_prad(lina,lina+Vector2(83,-192+30*kotla),bark+Vector2(-161,254-169*kotla),bark,64+21*kotla,impet,117,cieplo,0.78,zrywa)
	olej(1,lina+Vector2(24,12),Vector2(-197,146+83*kotla),-0.33+falowanie,impet,Vector2(.37,.84),Color(.78,.93,.91))
	_bryzg(tyl,h1-4,9.3,14,31)
	_bryzg(stopa,h2-2,7.3,17,110)
	_bryzg(oparcie,h3-4,10.1,13.3,113,36)
	_bryzg(reka,h3+1,-2.8,5.3,341,19)
	_rozchodzenie(zrodlo,g1+11,127,81)
	_rozchodzenie(T,h1-1,211,227,0.31)
	_rozchodzenie(oparcie,h3,267,189,0.34)

# Zaciąg. Brzegi są obciążone nierówno. Każdy punkt płótna dostaje
# własną fazę napinania, a skrajne ciężarki opadają po przeciwnych stronach celu.
func _okno_sieci(x: float, y: float, zrodlo: Vector2, podstawa: Vector2, reka: Vector2) -> Vector2:
	var bok: float = x * 2.0 - 1.0
	var prawo: float = x*x
	var front: float = 1.0 if przod else -1.0
	var szarpie: float = e(h1+2,h2+4)
	var zaciska: float = e(h2-6,h3+1)
	var wypada: float = e(242,280)
	var dotyk: float = h1 + 36 * x + 7 * sin(x * TAU) * sin(PI * (2*x))
	var t: float = dotyk - (1-y)*(4+17*x) + 8*sin(y*PI)
	var q: float = e(wyrzut - 12 + x*7 + y*4,t)
	var odleglosc: float = sin(q*PI)
	var luk: float = sin(PI*x)
	var opada: float = 46.0 * sin(y * PI) * sin(6*x + 3.5*y - f*.086)
	var obwod: float = (1.0 - 0.39*zaciska) * (1.0 - 0.29*sin(PI*y)*szarpie)
	var punkt: Vector2 = podstawa + Vector2(198 * obwod * sin(1.34*bok),0)
	punkt = punkt.lerp(podstawa + Vector2(217*bok,-427),1-y)
	punkt.y += (1-y)*(83*(1.0-x) + (41*luk+7)*front + opada)
	punkt += Vector2(38*sin(x*4.6+f*.08), 74*luk)*sin(y*PI)
	var cel: Vector2 = reka + Vector2(-49 + 51*prawo, -22 + y*153)
	var zagiecie: float = smoothstep(0.42,1.0,x) * (1.0-smoothstep(0.0,0.64,y))
	punkt = punkt.lerp(cel,zagiecie*(0.39+0.61*szarpie))
	punkt.x += (12 * sin(y*7.7+x*5) + front*29) * (1-y)
	punkt.y += (T.y+9-punkt.y) * wypada * (0.32+0.59*x)
	punkt.x += wypada * (63 * y + 97 * luk)
	# Po zetknięciu z gruntem drga już tylko miękki środek.
	var dol: float = smoothstep(0.81,1.0,y)
	punkt.y = lerpf(punkt.y, T.y-21+14*x+12*sin(2.4*x)*front,dol)
	punkt.y -= 9*exp(-pow((f-dotyk-6)/3.7,2.0))*dol
	var zgarnianie: float = e(g2, wyrzut-3)
	var tu: Vector2 = zrodlo + Vector2((x-0.44)*(76+44*zgarnianie),y*(117+45*zgarnianie) - 61)
	tu.x += sin(y*PI)*(-32+8*sin(f*0.128+3*x))
	var droga: Vector2 = tor(1,q,tu,punkt)
	droga += Vector2((x-0.51)*244 + 47*sin(y*PI),-142-38*luk + 49*y) * odleglosc
	return droga


func _zaciag() -> void:
	var reka: Vector2 = A("dlon")
	var zrodlo: Vector2 = A("rekwizyt").lerp(reka,e(g2-8,wyrzut-6))
	var nadgarstek: Vector2 = B("dlon")
	var noga: Vector2 = B("stopa")
	var podstawa: Vector2 = T.lerp(noga,0.22)
	var naciag: float = w(g1-20,g2+9,h3+28,283)
	var napor: float = puls(h1, 5) + puls(h2, 4) + puls(h3, 5)
	var zbiera: float = w(g1-20,g1+22,wyrzut+8,h1)
	var sciska: float = e(h1-5,h3)
	var woda: float = w(wyrzut-18,h1+11,250,284)
	if not przod:
		_osad(podstawa+Vector2(7,8),588,woda,83,napor,.46)
		blask(nadgarstek,272,259,ton("556c3e",woda*0.53))
		blask(zrodlo,192,146,ton("728551",zbiera*.49))
		olej(9,podstawa+Vector2(-144,11),Vector2(-264,176),-.23,woda,Vector2(.51,.89),Color(.66,.65,.59))
		olej(9,podstawa+Vector2(77,14),Vector2(214,221),.42,woda*.89,Vector2(.45,.94),Color(.61,.71,.64))
	if not _wycinki.has(63):
		return
	var obraz: Texture2D = _paleta[6]
	var wycinek: Rect2 = _wycinki[63]
	var roz: Vector2 = obraz.get_size()
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var oczka: int = 18
	var zapina: float = puls(h2, 11)
	var odrywa: float = puls(h3, 8)
	for i in range(oczka+1):
		var x: float = float(i)/oczka
		for j in range(oczka+1):
			var y: float = float(j)/oczka
			var p: Vector2 = _okno_sieci(x,y,zrodlo,podstawa,nadgarstek)
			var zwrot: float = 0.84 + 0.12 * sin(x*9 + y*5 + f*0.08)
			zwrot += 0.29 * zapina * x * (1-y) + 0.34*odrywa*y*y
			var al: float = 0.96 if przod else 0.48
			if not przod:
				zwrot *= 0.43
				p.x += (1-sin(x*PI))*28
			siatka.append(p)
			uv.append((wycinek.position+Vector2(x,y)*wycinek.size)/roz)
			barwy.append(Color(zwrot*.86,zwrot*.94,zwrot*.86,naciag*al))
	_trasa(siatka,uv,barwy,oczka+1,oczka+1,obraz)
	if not przod:
		return
	# Powróz przesuwa się przez dłoń. W połowie skoku wciąż ma wodę na spodzie.
	var zaczep: Vector2 = _okno_sieci(.92,.09,zrodlo,podstawa,nadgarstek)
	var luz: float = 141 - 114*sciska - 29*napor + 21*sin(f*.14)
	var a: Vector2 = zaczep.lerp(reka,0.3) + Vector2(17,luz)
	var b: Vector2 = reka + Vector2(-101,luz*1.41)
	var sznur := PackedVector2Array()
	for i in range(27):
		var q: float = i/26.0
		var p: Vector2 = zaczep.bezier_interpolate(a,b,reka,q)
		p.y += sin(q*PI)*sin(f*.21+q*12) * (16-12*sciska)
		sznur.append(p)
	var linka: float = w(wyrzut-11,wyrzut+11,246,274)
	impasto(sznur,18+6*napor,ton("28181a",linka),ton("816044",linka),ton("f0cb8b",linka),551,2.2)
	_powloka(2,sznur,49,linka*(1-sciska)*0.82,true,Color(.87,.86,.75))
	# Zostaje ciężka kępka pod pętlą. Mniejsza zjeżdża ku dłoni
	# i odrywa się przy drugim szarpnięciu.
	var luzny: float = e(h2-5,h3+13)
	var zjazd: float = 13.7 + 4.8*e(wyrzut+8,h2)
	var odcinek: int = floori(zjazd)
	var wodorost: Vector2 = sznur[odcinek].lerp(sznur[odcinek+1],zjazd-odcinek)
	wodorost += Vector2(-32*luzny, 351*luzny*luzny)
	var ruch: float = -0.39 - 0.29*sin(f*0.15) - 0.47*napor
	olej(9,sznur[5],Vector2(-64,-115+32*sciska),ruch,linka*.74,Vector2(.63,.86),Color(.79,.81,.62))
	olej(9,wodorost,Vector2(42,-46),-0.83*ruch+2.7*luzny,linka*.71*(1-luzny),Vector2(.27,.79),Color(.67,.74,.58))
	_bryzg(sznur[5],wyrzut+9,-3.7,1.3,611,8,.45)
	_bryzg(sznur[17],h2-4,-1.7,1.8,616,9,.29)
	blask(A("druga"),127,124,ton("b5b170",zbiera*.48))
	blask(reka,133,98,ton("a9c581",0.52*zbiera + 0.43*napor))
	# Pod ciężarem kamienie zatrzymują liny na różnych wysokościach.
	for j in range(3):
		var x: float = j*0.5
		var kiedy: float = h1 if j == 0 else (h2 if j == 1 else h3)
		var p: Vector2 = _okno_sieci(x,1.0,zrodlo,podstawa,nadgarstek)
		var kw: float = e(wyrzut-7,wyrzut+13)
		var wys: float = (32 + 47*kw) * (0.88+0.22*r(113+j))
		var obrot: float = 0.16*sin(f*0.12+j) + 0.33*puls(kiedy,4) - 0.6*sin(PI*e(wyrzut,kiedy))
		olej(4,p,Vector2(wys*.83,wys),obrot,naciag,Vector2(.49,.71))
		_bryzg(p,kiedy-2,2.3-j*3,11+j,148+j,17,0.36)
		_rozchodzenie(p,kiedy,129+28*j,821+j)
		blask(p,118,92,ton("fbd173",puls(kiedy,5)*0.79*moc))
	# Uwięzione stawy nadają kierunek roślinom. Przeciwległy koniec przylega do sieci.
	var petle := PackedVector2Array([nadgarstek,noga,B("brzuch")+Vector2(-51,33)])
	for j in range(3):
		var kiedy: float = h1 if j == 0 else (h2 if j == 1 else h3)
		var chwila: float = w(kiedy-9,kiedy+6,234-j*5,269)
		var staw: Vector2 = petle[j]
		var wez: Vector2 = _okno_sieci(0.94-j*.19,0.09 if j == 0 else (0.89 if j == 1 else .61),zrodlo,podstawa,nadgarstek)
		var chwytac: Vector2 = staw.lerp(wez,.24)
		olej(9,chwytac,Vector2((126+31*j)*(1 if j == 1 else -1),96+j*27),0.51*sin(j*4.1)-0.25*napor,chwila,Vector2(.48,.69),Color(.79,.83,.62))
		blask(staw,122,93,ton("c5be68",chwila*(0.36+0.4*napor)*moc))

# Oddech topielca. Na stronie zwróconej do oka woda staje się przezroczysta.
# Praca powierzchni ma własne opóźnienie względem zwrotu głowy.
func _blona(srodek: Vector2, wys: float, twarz: Vector2, doplyw: float, pekniecie: float, jasnosc: float, sila: float) -> void:
	if sila < 0.006 or not _wycinki.has(65):
		return
	var obraz: Texture2D = _paleta[6]
	var wycinek: Rect2 = _wycinki[65]
	var roz: Vector2 = obraz.get_size()
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var barwy := PackedColorArray()
	var n: int = 21
	for i in range(n+1):
		var x: float = float(i)/n
		for j in range(n+1):
			var y: float = float(j)/n
			var a: Vector2 = Vector2(x-.5,y-.5)
			var kat: float = a.angle()
			var fala: float = sin(kat*5-f*.126) * 0.077 + 0.054*cos(kat*3+f*.23) + 0.027*sin(kat*9-f*.14)
			var waga: float = a.length() * 2.0
			var skala: float = 1.0 + fala*waga
			var p: Vector2 = srodek + a * Vector2(1.09-.13*doplyw,0.89+.19*doplyw) * wys * skala
			p.y += 14*x*sin(f*0.18 + y*4) + 196*pekniecie*pekniecie*(y+.17)
			p.x += pekniecie * (x-.52)*136 + 39 * sin(PI*y)*doplyw*(1.-doplyw)
			var odslon: float = smoothstep(25.0,126.0,p.distance_to(twarz))
			var polysk: float = 0.64 + waga*.27 + jasnosc*x*0.35
			var swit: float = 0.74 + 0.38*smoothstep(.35,.91,y)
			var pigment: Color = Color(swit*polysk,0.87*polysk,0.79*polysk,sila)
			if przod:
				pigment.a *= lerpf(0.13+0.71*odslon,0.69,1.0-doplyw)
			else:
				pigment *= Color(.71,.74,.72,1.0)
			siatka.append(p)
			uv.append((wycinek.position+Vector2(x,y)*wycinek.size)/roz)
			barwy.append(pigment)
	_trasa(siatka,uv,barwy,n+1,n+1,obraz)


func _oddech() -> void:
	var reka: Vector2 = A("dlon")
	var skrzela: Vector2 = A("glowa")+Vector2(43,12)
	var usta: Vector2 = B("oko")+Vector2(19,34)
	var szyja: Vector2 = B("glowa")+Vector2(8,28)
	var poczatek: Vector2 = S+Vector2(-168,-2)
	var zew: float = w(g1-20,g2,wyrzut,wyrzut+28)
	var rana: float = w(g1-8,chwyt,h3-4,h3+13)
	var rosnie: float = e(h1-21,h1+3)
	var szarp: float = puls(h1,5)+0.86*puls(h2+1,5)+puls(h3,6)
	var pekniecie: float = e(h3-5,h3+16)
	var droga: float = u(wyrzut-2,h1)
	var srodek: Vector2 = tor(0,droga,reka+Vector2(-19,-34),szyja)
	srodek += Vector2(-14*szarp, -14*rosnie + 11*szarp)
	var wys: float = 49 + 66*e(g1,chwyt) + 159*rosnie + 27*szarp
	var wydech: float = w(h1-6,h1+6,h3+6,h3+21)
	var powrot: float = puls(h2+2,8)+puls(h3+2,9)
	if not przod:
		_osad(poczatek,341,zew,923,0.66,0.62)
		_osad(T+Vector2(51,4),464,w(h3+4,h3+23,258,286),221,.68,.83)
		blask(srodek,wys*1.41,wys*1.14,ton("807842",rana*0.63))
		blask(usta,228,162,ton("eeb15a",0.58*szarp))
		# Podniesiony muł zwisa do chwili, w której wypuszczona zostaje pierwsza kropla.
		_prad(poczatek, poczatek+Vector2(-182,-71),reka+Vector2(77,106),reka,87,zew,158,0.74,0.84,e(g1-20,g2))
		var lot: float = w(wyrzut-11,wyrzut+6,h1,h2+2)
		var os := PackedVector2Array()
		for i in range(24):
			var q: float = lerpf(maxf(0.0,droga-.552),droga,i/23.0)
			os.append(tor(0,q,reka+Vector2(-19,-34),szyja))
		_strumien(os,63+47*lot,lot,273,0.64,0.98)
		olej(1, szyja + Vector2(-26,12),Vector2(-347,292),-0.91,rosnie*rana*.94,Vector2(.44,.48),Color(.71,.66,.48))
		# Oddech zawraca wyżej niż szła woda, jego światło przechodzi przez błonę skrzelową.
		var od: Vector2 = usta+Vector2(39,9)
		var wznos: Vector2 = od + Vector2(174,-143)
		var zejscie: Vector2 = skrzela + Vector2(-156,181)
		_prad(od,wznos,zejscie,skrzela,103,wydech*0.87,547,0.28,0.78,e(h1-6,h2+3))
		olej(2,od.lerp(skrzela,.43),Vector2(-466,198),0.17,wydech*.69,Vector2(.43,.64),Color(.57,.74,.69),2)
		blask(skrzela,205,177,ton("98d1b3",powrot*0.68))
	_blona(srodek,wys,usta - Vector2(15,18),rosnie,pekniecie,szarp,rana)
	if not przod:
		return
	blask(reka,138,109,ton("ecaf67",0.57*zew))
	blask(B("piers"),162,159,ton("7a6143",rosnie*rana*0.51))
	# Podbródek i brzeg kapelusza zatrzymują strugi cięższej wody.
	var opada: float = w(h1-5,h2,h3+11,h3+42)
	var podbrodek: Vector2 = szyja + Vector2(31,35)
	var bark: Vector2 = B("piers") + Vector2(-77,-41)
	var rekaw: Vector2 = B("dlon")+Vector2(8,19)
	_prad(bark-Vector2(0,83),bark+Vector2(-73,35),bark+Vector2(-51,76),bark+Vector2(-24,187),48,opada,512,.83,.94,e(h1-6,h3+16))
	_prad(podbrodek,podbrodek+Vector2(-31,46),rekaw+Vector2(-40,11),rekaw,39,opada,94,.66,.91,e(h1+9,h3))
	for i in range(13):
		var t: float = fposmod(r(601+i) + f*(.013+r(36+i)*.012),1.0)
		var x: float = r(102+i)-.5
		var pos: Vector2 = srodek + Vector2(x*.85,(.38-.81*t)*sqrt(1-3.1*x*x))*wys
		var dl: float = 6+15*r(i+249)
		olej(5,pos,Vector2(dl,dl*1.13),.42*sin(i+t*7),sin(t*PI)*rana*.84,Vector2(.5,.53),Color(.81,.87,.91))
	for i in range(19):
		var kiedy: float = h1-2+29*r(181+i)
		var czas: float = 16+15*r(i+15)
		if i<2:
			kiedy = h1 if i==0 else h2
			czas = 18
		var q: float = u(kiedy,kiedy+czas)
		if q <= 0 or q >= 1:
			continue
		var p: Vector2 = usta.bezier_interpolate(usta+Vector2(198,-141),skrzela+Vector2(-157,173),skrzela,q)
		p.y += (26*sin(7*q+i) + 66*(r(i+131)-.57))*sin(PI*q)
		var podmuch: float = sin(PI*q)
		var dl: float = (66 if i<2 else 11 + 31*r(i+3))*(.54+.46*podmuch)
		var kat: float = -0.07+0.32*cos(i+4*q)
		blask(p,dl*1.48,dl*1.03,ton("cbdaa7",0.42*podmuch))
		olej(5,p,Vector2(dl*(1.34-.36*podmuch),dl),kat,smoothstep(.0,.32,podmuch),Vector2(.5,.46),Color(1.0,1.09,.92))
	blask(skrzela,117,91,ton("d0ecac",powrot*.67))
	blask(A("piers"),196,187,ton("87b198",puls(h3+12,12)*.61*moc))
	var skrzel: Vector2 = A("piers")+Vector2(11,-72)
	_prad(skrzela+Vector2(-12,0),skrzela+Vector2(32,-41),skrzel+Vector2(57,-38),skrzel,26,wydech,715,.13,.47)
	# Po rozdarciu woda wytryskuje między palcami. Część spada z barku z opóźnieniem.
	_bryzg(usta+Vector2(13,38),h3-4,2.1,8.1,138,57,.73)
	_bryzg(rekaw,h3+5,4.7,4.3,17,19,.47)
	_bryzg(T+Vector2(16,6), h3+25, 1.7,7.8,142,24,.81)
	_rozchodzenie(T+Vector2(21,3),h3+23,219,75)


# Łuska za łuskę. Głowa prowadzi lot. Od końca skrzeli odchylenie grzbietu
# narasta do ogona, ruch płetwy ma inny rytm niż skręt ryby przy powierzchni.
func _ryba(p: Vector2, kat: float, dl: float, sila: float, k: int, obraca: float, cieplo: float) -> void:
	if sila <= 0.006:
		return
	var os := PackedVector2Array([p])
	var fala: float = k * 1.137 + f*(0.29 + r(k+89)*.13)
	var bok: float = -1.0 if k < 567 and cos(kat) < 0.0 else 1.0
	var szer: float = (0.86 + .15*cos(fala*.73))*dl
	for i in range(1,17):
		var q: float = i/16.0
		var zwrot: float = smoothstep(.19,.97,q)
		var rot: float = kat + zwrot*(.66*sin(fala-6.73*q) + .71*obraca*q)
		os.append(os[i-1]+Vector2.RIGHT.rotated(rot)*(dl/16.0))
	var polysk: float = 0.08*sin(fala+2.6)+0.4*cieplo
	var barwa: Color = Color(.76+polysk,.93+polysk*.61,1.05+polysk*.33)
	_powloka(6,os,szer*bok,sila,true,barwa)
	blask(os[4],dl*.35,dl*.21,ton("fce6b8",sila*cieplo*.69),kat)


func _lawica() -> void:
	var reka: Vector2 = A("dlon")
	var zrodlo: Vector2 = B("rekwizyt")
	var przelom: float = puls(h1,5)+puls(h2,5)+puls(h3,6)
	var rzeka: float = w(g1-20,g2+11,h3+20,284)
	var ruch: float = w(g1-10,chwyt,h3+14,265)
	var slady: float = w(wyrzut-18,wyrzut+8,h2,h3+7)
	if not przod:
		_osad(S + Vector2(-81,9),807,rzeka,531,.81+przelom)
		blask(S-Vector2(12,191), 459,366,ton("59919a",0.48*rzeka))
		blask(reka,176,154,ton("98bdab",.61*ruch))
		blask(zrodlo,162,140,ton("ecaf49",slady*.72))
		# Można dostrzec jak wzdłuż pleców Wodnika obraca się ciemniejsza część ławicy.
		var wir: Vector2 = S + Vector2(157,-36)
		var lewo: Vector2 = S - Vector2(253,13)
		_prad(wir,wir+Vector2(248,-408),reka+Vector2(112,-184),lewo,183,ruch,612,.17,.85)
		olej(1,wir,Vector2(311,279+84*przelom),-.19,rzeka,Vector2(.44,.84),Color(.66,.8,.86))
		for j in range(3):
			var t: float = u(g1-19+j*27,h2+21+j*17)
			var p: Vector2 = wir.bezier_interpolate(wir+Vector2(213,-374),reka+Vector2(112,-188),lewo,t)
			var wys: float = 116+47*r(181+j)
			olej(7,p,Vector2(wys*(-1 if j==1 else 1), wys),-0.77+3.46*t,sin(PI*t)*.81,Vector2(.35,.52),Color(.77,.83,.94))
	# Podwójny obrót o różnych promieniach. Na zakręcie grzbiet zachodzi przed twarz tylko od dołu.
	for i in range(12):
		var wysokosc: float = 79 + 117*r(i+341)
		var faza: float = i*2.39 - (f-g1)*(.041+.027*r(i+21))
		var z: float = cos(faza)
		if przod != (z>0.0):
			continue
		var fala: float = w(g1-19+i*4,g2+8+i*3,h3+3+18*r(101+i),275+8*r(i+74))
		if fala < .01:
			continue
		var x: float = (236+74*r(i+66))*sin(faza)
		var y: float = -(wysokosc+64*sin(faza+.16)+39*sin(faza*2+i))*fala
		var p: Vector2 = S+Vector2(x,y)
		var roz: float = 74+72*r(i+101)
		var nachyl: float = -0.22+0.12*cos(faza*2)
		if absf(z) < 0.42:
			olej(7,p,Vector2(roz*signf(x),roz),1.2*z,fala*(1.-smoothstep(.2,.42,absf(z))),Vector2(.33,.56),Color(.71,.81,.82))
		if absf(z) > 0.21:
			var widoczne: float = smoothstep(.21,.42,absf(z))*fala*(0.92 if przod else 0.61)
			_ryba(p,nachyl+(PI if z<0.0 else 0.0),roz*(0.44+0.66*absf(z)),widoczne,i,0.8*sin(faza),przelom*.49)
	if not przod:
		return
	blask(A("piers"),201,171,ton("dbcfa7",przelom*.51))
	# Trzy odrębne skoki. Pierwsza ryba zdejmuje pęd przy ziemi, druga wysoko na tle
	# płaszcza, ostatnia zawraca pod ręką i znosi strąconą roślinę aż pod nogi Szeptuchy.
	var zdarzenia := PackedVector2Array([Vector2(783,498),Vector2(936,317),Vector2(749,393)])
	var powroty := PackedVector2Array([Vector2(714,734),Vector2(958,724),Vector2(513,737)])
	var starty := PackedVector2Array([Vector2(966,729),Vector2(1127,742),Vector2(1096,731)])
	for j in range(3):
		var kiedy: float = h1 if j == 0 else (h2 if j == 1 else h3)
		var nisko: Vector2 = powroty[j]
		var cel: Vector2 = zdarzenia[j]
		var start: Vector2 = starty[j]
		var czas: float = f-kiedy
		if czas < -36 or czas > 74:
			continue
		var plask: float = kiedy+18+2*j
		var szczyt: float = e(kiedy-24,kiedy)
		var zjazd: float = u(kiedy,plask)
		var presja: float = puls(kiedy,4.6)
		var odbija: float = w(kiedy-29,kiedy-14,kiedy+6,plask+8)
		var rybka: Vector2 = start.lerp(cel,szczyt)
		rybka += Vector2(-16,-101-27*j)*sin(PI*szczyt)
		rybka = rybka.lerp(nisko,zjazd*zjazd)
		rybka -= Vector2(28,66)*sin(PI*zjazd)
		var locik: float = 1.24*(1-szczyt)-1.43*zjazd-0.2*presja
		var dysza: float = w(kiedy-31,kiedy-17,kiedy-3,kiedy+9)
		var piana: Vector2 = start.lerp(cel,szczyt*.81)
		_prad(start,start+Vector2(-72,-127)*szczyt,piana+Vector2(39,94)*szczyt,piana,68+21*j,dysza,412+j,.17,.93)
		_bryzg(start,kiedy-23,-4,12,329+j,13)
		var wystrzal: float = w(kiedy-31,kiedy-20,kiedy-1,kiedy+6)
		var os := PackedVector2Array()
		for i in range(15):
			var czolo: float = clampf((czas+29.0)/29.0,0.0,1.0)
			var q: float = lerpf(maxf(0.0,czolo-.57),czolo,i/14.0)
			os.append(tor(j,q,zrodlo,cel))
		impasto(os,39+7*j,ton("443024",wystrzal),ton("987135",wystrzal),ton("ffcf68",wystrzal),608+j,1.5)
		_powloka(1,os,83,wystrzal,true,Color(1.0,0.88,0.69),1)
		olej(2 if j == 2 else 6,os[14],Vector2(87,79),0.21-0.27*j,wystrzal,Vector2(.7,.57),Color(1.13,.91,.68),1)
		blask(os[14],113,76,ton("ffbd51",wystrzal*.61))
		_ryba(rybka,locik,227+j*32,odbija,j+567,0.99*presja-0.67*zjazd,0.27+presja)
		blask(cel,181,137,ton("e6f4ce",0.85*presja*moc))
		var smuga: float = w(kiedy-1,kiedy+4,plask-3,plask+5)
		var dol: Vector2 = cel.lerp(nisko,zjazd)
		_prad(cel,cel+Vector2(-83,61)*zjazd,dol+Vector2(86,-69)*zjazd,dol,47+32*presja,smuga,210+j,.04,.94)
		for i in range(7):
			var pr: float = u(kiedy-1+i*.7, plask+4+i)
			var p: Vector2 = cel.lerp(nisko,pr*pr)
			p += Vector2((r(189+i)-.41)*282, -187*r(i+14))*sin(pr*PI)
			var dl: float = 18+51*r(i+44)
			olej(6,p,Vector2(dl*.71,dl),i+5*pr,sin(pr*PI),Vector2(.52,.56),Color(.93,.88,.57),1)
		_bryzg(nisko,plask-3,-4.9,14.2,98+j,26)
		_rozchodzenie(nisko,plask-4,212+43*j,14+j,-.21)
		var obrys: float = w(plask-7,plask+2,plask+9,plask+34)
		olej(2,nisko,Vector2(312+54*j,187),.04,obrys,Vector2(.6,.65))
		blask(nisko,182,67,ton("bdd6ca",obrys*.64))
	blask(B("dlon"),161,99,ton("a1be99",puls(h3+2,7)*.61))

# Rozmycie brzegu. Znika najpierw jasna glina, potem podmyta darń.
# Pionowy rzut z dna tnie spływającą warstwę wody na dwa nierówne ramiona.
func _rozmycie() -> void:
	var reka: Vector2 = A("dlon")
	var zrodlo: Vector2 = S+Vector2(-194,4)
	var poczatek: Vector2 = T+Vector2(-47,8)
	var stopy: Vector2 = B("stopa").lerp(B("tyl"),0.54)
	var wstega: float = w(g1-20,g2+4,h1+9,h3+28)
	var podmywa: float = e(g1+4,wyrzut-3)
	var rozlewa: float = w(g1-12,chwyt,249,286)
	var wyskok: float = w(h1-13,h2-3,h2+2,h3+19)
	var wybija: float = puls(h1,6)
	var laduje: float = puls(h3,6)
	var uderza: float = wybija+laduje*0.83
	var przelom: float = w(wyrzut-18,wyrzut+8,h2+1,h3+14)
	var dol: Vector2 = zrodlo.lerp(poczatek,podmywa)
	if not przod:
		_osad(dol+Vector2(7,4), 357+339*podmywa,rozlewa,77,uderza,.39)
		blask(poczatek-Vector2(0,164),439,397,ton("609c9e",wyskok*.84))
		blask(poczatek+Vector2(83,-15),339,145,ton("866343",0.57*rozlewa))
		# Nacisk otwartej dłoni zagina cały pas malatury ku ziemi.
		var klin: Vector2 = reka + Vector2(-188,61)
		_prad(reka,klin,dol+Vector2(138,-6),dol,137,wstega,67,.37,.91,e(g1-20,g2+4))
		_prad(zrodlo,zrodlo+Vector2(-195,-166),dol+Vector2(206,77),dol,109,wstega,173,.76,.84)
		var prog: float = w(g1+8,g2+23,wyrzut,h1+17)
		olej(1,dol,Vector2(281,131 + 81*podmywa),.18,prog,Vector2(.23,.89),Color(.66,.77,.71))
		# Podniesiona krawędź skarpy odrywa się płatami. Daleki płat wraca do wody najpóźniej.
		for i in range(7):
			var k: int = 117+i
			var od: Vector2 = Vector2(929-134*i,721+19*sin(i))
			var kiedy: float = g2-14+8*i
			var plynie: float = e(kiedy, h1+4*i)
			var pos: Vector2 = od.lerp(poczatek,.56*plynie)
			pos.y += (-66-67*r(k))*sin(PI*plynie)
			var widoczne: float = w(kiedy-14,kiedy+8,h2+i, h3+29+i)
			var obrot: float = -0.07 - .49 * sin(PI*plynie) + .21*sin(i)
			var wys: float = 112+101*r(k+11)
			var szer: float = wys*(1.12+.79*r(k+21)) * (1 if i%2==0 else -1)
			olej(9,pos,Vector2(szer, wys*.91),obrot,widoczne,Vector2(.56,.44),Color(.68,.75,.73),1)
			if i == 1 or i == 6:
				olej(9,pos,Vector2(-174,136),.51+obrot,widoczne,Vector2(.32,.93),Color(.76,.79,.64))
		for i in range(18):
			var q: float = u(chwyt-9+r(444+i)*28,h1+14*r(i+102))
			if q <= 0.0 or q >= 1.0:
				continue
			var p: Vector2 = tor(2,q,zrodlo,poczatek)
			p.y = T.y + (p.y-T.y)*.17 - 34*q + 34*sin(i)
			var dl: float = 57+92*r(899+i)
			olej(6,p,Vector2(-dl,dl*.49),-0.42+0.69*sin(i+6.9*q),sin(PI*q),Vector2(.51,.43),Color(.71,.64,.56),5)
	# Fala zrywa się za lewym biodrem, przednia grzywa dochodzi tylko do kostki.
	for j in range(4):
		if przod != (j == 3):
			continue
		var bok: float = -1 if j == 0 else 1
		var wiek: float = f-h1 + 10 - j*2
		if wiek <= 0 or wiek > 64:
			continue
		var aktywny: float = smoothstep(0.0,9.0,wiek)*(1-smoothstep(29.,53.,wiek))
		var lot: float = minf(wiek,23.0)
		var srednia: float = 1 - smoothstep(25.0,47.0,wiek)
		var wys: float = lot*(41.2-.895*lot)*srednia*(.92+.08*moc)
		var nacisk: float = wys * (0.32 if przod else (.71 if j == 2 else 1.0))
		var predkosc: float = -0.37 if j == 0 else (0.27 if j == 1 else .94)
		var korzen: Vector2 = poczatek + Vector2(-6+47*j,0)
		var czubek: Vector2 = korzen+Vector2(predkosc*nacisk,-nacisk)
		var a: Vector2 = korzen+Vector2(-112*bok,-nacisk*.29)
		var b: Vector2 = czubek+Vector2(117*bok,nacisk*.37)
		var os := PackedVector2Array()
		for i in range(19):
			var q: float = i/18.
			var p: Vector2 = korzen.bezier_interpolate(a,b,czubek,q)
			p.x += sin(q*PI)*23*sin(q*9.36+j+f*.08)
			os.append(p)
		var gr: float = 219 if j == 1 else (179 if przod else 285)
		_powloka(8,os,bok*gr,aktywny*(.85 if przod else .99),false,Color(.81,.94,.98))
		_strumien(os,41+j*7,aktywny*.7,91+j,.56 if j == 2 else .13,.89)
		if j == 0 or j == 2:
			var grzywa: float = w(h1,h2-4,h2+4,h3+9)
			olej(1,czubek+Vector2(47*bok,29),Vector2(-227*bok,196),.33*bok,grzywa*.88,Vector2(.47,.37),Color(.77,.85,.82))
		if j < 3:
			_bryzg(korzen,h1-6+j*2,4.2*bok,25+j,79+j,29,.28)
			_bryzg(czubek,h2-6+j,-2.5*bok,7,23+j,19,.49)
	# Porywana glina wyprzedza pianę. Uderza na zewnątrz stawów i pozostaje na brzegu.
	for i in range(14):
		if przod != (i % 3 == 2):
			continue
		var bok: float = -1 if i % 2 == 0 else 1
		var q: float = u(h1-9+i*.6,h3+9+12*r(413+i))
		var rozrzut: float = 114 + 328*r(90+i)
		var wys: float = 193+291*r(77+i)
		var p: Vector2 = poczatek + Vector2(bok*(47 + rozrzut*q),-4.0*wys*q*(1-q))
		var dl: float = 39 + 76*r(i+287)
		var zycie: float = smoothstep(.01,.12,q) * e(281,243)
		olej(6,p,Vector2(dl*bok,dl*.62),q*(3.52+i*.23)+i,zycie,Vector2(.57,.48),Color(.66,.65,.59),5)
		if i == 4 or i == 9:
			olej(9,p,Vector2(-dl,dl),.23+q*7,zycie,Vector2(.51,.79),Color(.72,.76,.64))
	if not przod:
		return
	blask(reka,141,132,ton("9cb5b4",wstega*.51+.33*przelom))
	blask(stopy,174,131,ton("c8dcca",.71*uderza+.49*wyskok))
	blask(B("brzuch"),228,197,ton("648f99",moc*.54*wyskok))
	# Lądowanie rozgina ściany wody. Pełny bryzg wraca w kierunku Wodnika.
	var rozbryzg: float = w(h3-5,h3+4,h3+11,h3+37)
	for j in range(2):
		var bok: float = 1 if j == 1 else -1
		var q: float = e(h3-4,h3+28+j*8)
		var wys: float = 57 + 191*sin(PI*sqrt(q))
		var pod: Vector2 = T+Vector2(bok*(63+137*q),7)
		var brzeg: Vector2 = pod+Vector2(bok*(67+129*q),-wys)
		_prad(pod,pod+Vector2(57*bok,-18),brzeg-Vector2(47*bok,33),brzeg,81,rozbryzg,227+j,.34,.92)
		olej(1,pod,Vector2(-bok*(223+137*q),wys),.21*bok,rozbryzg,Vector2(.47,.91),Color(.92,.93,.87))
		_bryzg(pod,h3-3+j*3,11*bok,17,99+j,34)
		_rozchodzenie(pod,h3+4+j*9,217+47*j,79+j,.23)
	_rozchodzenie(T,h3+26,267,37,.19)
	olej(2,T+Vector2(82,9),Vector2(-622,116),0.02,w(h3-1,h3+9,h3+33,282)*.86)
