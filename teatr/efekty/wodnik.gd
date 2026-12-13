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


# Lekki poślizg pędzla z prześwitem podmalówki. Na zakrętach przekroje
# są równoległe, by nie zawinąć koniuszków włosia do środka.
func _mokry(p: Vector2, a: Vector2, b: Vector2, kon: Vector2, szer: float, cien: Color, blysk: Color, k: int) -> void:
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


# Współrzędne na zdeformowanej ilustracji. Te same dwie połówki
# przekroju co w _trasa, również podczas wygięcia siatki.
func _przylega(ws: PackedVector2Array, n: int, m: int, x: float, y: float) -> Vector2:
	var tx: float = clampf(x,0.,1.)*(n-1)
	var ty: float = clampf(y,0.,1.)*(m-1)
	var i: int = mini(n-2,floori(tx))
	var j: int = mini(m-2,floori(ty))
	var k: int = i*m+j
	var u1: float = tx-i
	var v1: float = ty-j
	if u1+v1<1.0:
		return ws[k]*(1.-u1-v1)+ws[k+1]*v1+ws[k+m]*u1
	return ws[k+m+1]*(u1+v1-1.)+ws[k+1]*(1.-u1)+ws[k+m]*(1.-v1)


func _skra(ws: PackedVector2Array, n: int, m: int, a: Vector2, b: Vector2, c: Vector2, kon: Vector2, gr: float, cien: Color, blysk: Color, k: int) -> void:
	var p0: Vector2 = _przylega(ws,n,m,a.x,a.y)
	var p1: Vector2 = _przylega(ws,n,m,b.x,b.y)
	var p2: Vector2 = _przylega(ws,n,m,c.x,c.y)
	var p3: Vector2 = _przylega(ws,n,m,kon.x,kon.y)
	_mokry(p0,p1,p2,p3,gr,cien,blysk,k)


# Pod błyszczącym grzbietem łuski przepuszczają kolor starego nurtu.
# Skrzela na najbliższych rybach znajdują się tuż za ciemną plamą oka.
func _skrzela(ws: PackedVector2Array, n: int, m: int, dl: float, sila: float, k: int, parcie: float) -> void:
	if dl<69 or sila<.05:
		return
	var wieczko: float = .46+.37*sin(k*2.7+f*.132)
	var oko: Vector2 = _przylega(ws,n,m,.110,.474)
	var l: float = sila*(.46+.38*wieczko+.26*parcie)*smoothstep(69.,131.,dl)
	var paleta: Color = ton("cfddd8",l).lerp(ton("ffe2a6",l),minf(parcie,1.))
	var chlod: Color = ton("628989",l*.78)
	var blik: Vector2 = oko+Vector2(-.008,-.009)*dl
	_mokry(blik+Vector2(-.008,.005)*dl,blik,blik+Vector2(.003,-.003)*dl,blik+Vector2(.009,-.005)*dl,dl*.013,chlod,ton("fff4d5",l),k)
	if k<567:
		return
	_skra(ws,n,m,Vector2(.204,.425),Vector2(.248,.44),Vector2(.271,.54),Vector2(.206,.553),dl*.014,ton("35251d",l),paleta,k+11)
	_skra(ws,n,m,Vector2(.263,.54),Vector2(.321,.533),Vector2(.364,.565),Vector2(.398,.611),dl*.011,ton("936242",l),ton("ffd89b",l),k+31)
	_skra(ws,n,m,Vector2(.683,.48),Vector2(.74,.49),Vector2(.813,.445),Vector2(.882,.395),dl*.012,chlod,paleta,k+58)
	# Po skręcie drugie załamanie światła przesuwa się pod linią boczną.
	for i in range(5):
		var x: float = .295+.054*i
		var y: float = .45+.018*sin(2.51*i+k)
		var ruch: float = .49+.46*cos(f*.17-1.6*i+k)
		var farba: Color = Color(paleta,paleta.a*ruch)
		_skra(ws,n,m,Vector2(x-.023,y-.016),Vector2(x-.014,y+.008),Vector2(x,y+.017),Vector2(x+.017,y-.006),dl*(.007+.005*r(i+k)),Color(chlod,chlod.a*.4),farba,k+i)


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
	var warstwy: int = 11 if farbowany else 7
	var mul: Color = ton("101b25").lerp(ton("372222"),cieplo)
	var szklo: Color = ton("265253").lerp(ton("906341"),cieplo)
	var swiatlo: Color = ton("adc4b7").lerp(ton("ffce79"),cieplo)
	var ryba: bool = indeks == 6 and skad == 6
	var cien: float = 1.0 if ryba else smoothstep(0.0,0.87,dlugosc/absf(szer))
	var skala: float = 1.0 if ryba else minf(1.0,0.46+1.27*dlugosc/absf(szer))
	if ryba:
		warstwy = 15 if k>=567 else 9
	# Rozdzielczość pozostaje stała podczas zwężania strumienia.
	var dzieli: bool = ryba or n<=24
	var liczba: int = n*2-1 if dzieli else n
	var przekroje := PackedFloat32Array()
	for i in range(n):
		var punkt: Vector2 = os[i]
		if i>0 and i<n-1 and not ryba:
			punkt = punkt*.52+(os[i-1]+os[i+1])*.24
		przekroje.append((punkt-os[0]).dot(normal))
	for i in range(liczba):
		var q: float = float(i)/(liczba-1)
		var prog: float = maxf(0.0, sin(PI*q))
		var z: Vector2 = os[0].lerp(os[n-1],q)
		var id: int = (i >> 1) if dzieli else i
		var krzywa: float = przekroje[id]
		if dzieli and i%2==1:
			krzywa = cubic_interpolate(krzywa,przekroje[id+1],przekroje[maxi(0,id-1)],przekroje[mini(n-1,id+2)],.5)
		krzywa *= .71+.29*cien
		var s: Vector2 = z + normal*krzywa
		var nacisk: float = 1.0
		if farbowany:
			nacisk = (0.057 + 0.94*sqrt(prog)) * (0.97 + .08*sin(k+11*q))
		elif not ryba:
			nacisk = 0.68 + 0.32*sqrt(prog)
		var ogon: float = smoothstep(0.57,.96,q)
		var blik: float = 0.39 + 0.16*sin(9*q+k+0.041*f)
		var polysk: float = 0.70 + 0.27*cos(12*q-f*0.069+k)
		var faza: float = 8.7*q+.148*f+k
		var lustro: float = .435+.044*sin(faza-.64)
		var luska: float = .48+.43*cos(faza*.94)
		var zwrot: float = sin(.057*f+k+9.1*q)
		for j in range(warstwy):
			var v: float = float(j)/(warstwy-1)
			var col: Color = tint
			if farbowany:
				col = mul.lerp(szklo,1.0-0.73*absf(v-.46)*2)
				var grzbiet: float = exp(-pow((v-blik)*6.7,2.0))
				col = col.lerp(swiatlo,grzbiet*polysk)
			elif ryba:
				var odbicie: float = exp(-pow((v-lustro)*13.,2.))*(.12+.32*luska+.13*cieplo)
				var grzbiet: float = .87+.089*cos(faza)+.061*ogon+.07*smoothstep(.48,.66,v)
				col = tint*Color(grzbiet+odbicie,grzbiet+.85*odbicie,grzbiet+.66*odbicie)
			else:
				var odblask: float = exp(-pow((v-.42-.18*zwrot)*6.8,2.0))*(.13+.16*polysk)
				var glebsza: float = .97-.13*smoothstep(.52,.96,v)
				col = tint*Color(glebsza+odblask,glebsza+.96*odblask,glebsza+.83*odblask)
			col.a = tint.a*widoczne
			var odchylenie: float = 0.0
			if ryba:
				# Dolna płetwa pracuje z opóźnieniem wobec linii grzbietu.
				var pletwa: float = smoothstep(.534,.74,v)*smoothstep(.19,.30,q)*(1.-smoothstep(.54,.71,q))
				odchylenie = pletwa*.039*sin(.266*f-k+q*7.31)
			siatka.append(s + normal*((0.5-v+odchylenie)*nacisk*szer*skala))
			uv.append((wycinek.position+(Vector2(q,v) if poziom else Vector2(v,1.0-q))*wycinek.size)/roz)
			barwy.append(col)
	_trasa(siatka,uv,barwy,liczba,warstwy,papier)
	if ryba:
		_skrzela(siatka,liczba,warstwy,dlugosc,widoczne,k,cieplo)
	elif farbowany and absf(szer)>36. and widoczne>.04 and dlugosc>61:
		# Poprzerywany pas światła przełamuje się dokładnie na załamaniu fali.
		var miejsca: int = 5 if absf(szer)>100 else 3
		for i in range(miejsca):
			var kod: int = k*17+i
			var q: float = .045+.69*r(kod+3)
			var dl: float = .082+.154*r(kod+31)
			var v: float = .39+.16*sin(9*q+k+.041*f)
			var kon: float = .39+.16*sin(9*(q+dl)+k+.041*f)
			var al: float = widoczne*smoothstep(61.,138.,dlugosc)*(.41+.39*cos(12*q-f*.069+k))
			al *= smoothstep(36.,57.,absf(szer)) if i<3 else smoothstep(100.,128.,absf(szer))
			var pod: Color = Color(szklo,al)
			var swit: Color = Color(swiatlo,al)
			var cienka: float = (.033+.034*r(kod+8))*absf(szer)
			_skra(siatka,liczba,warstwy,Vector2(q,v),Vector2(q+.36*dl,v-.064),Vector2(q+.69*dl,kon-.035),Vector2(q+dl,kon),cienka,pod,swit,kod)


# Piana przetacza się nad nieporuszoną stopą fali. Małe zagięcia
# na ostrzu grzywy jadą razem z farbą, także przy ujemnej skali.
func _grzywa(p: Vector2, wymiar: Vector2, kat: float, sila: float, pivot: Vector2, tonacja: Color, k: int, parcie: float) -> void:
	if sila<.004 or not _wycinki.has(61):
		return
	var papier: Texture2D = _paleta[6]
	var fragment: Rect2 = _wycinki[61]
	var roz: Vector2 = papier.get_size()
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var pigment := PackedColorArray()
	var n: int = 21
	var obrot: float = k+f*(.078+.024*r(k))
	var odbicie: float = sin(obrot-.72)
	var nacisk: float = .61+.33*parcie
	for i in range(n):
		var x: float = i/float(n-1)
		var ruch: float = sin(obrot+4.9*x)
		var grzbiet: float = .14+.23*pow(absf(x-.55)*1.95,2.)
		for j in range(n):
			var y: float = j/float(n-1)
			var t: Vector2 = Vector2(x,y)
			var os: Vector2 = t-pivot
			var waga: float = (1.-smoothstep(.26,.87,y))*nacisk
			os.x += waga*(.048*sin(obrot+3.77*y+1.6*x)-.033*parcie)
			os.y += waga*(.033*ruch+.016*cos(8.13*x-obrot-.83)-.017*parcie)
			var swit: float = exp(-pow((grzbiet-y+.054*ruch)*9.4,2.))
			var dol: float = exp(-pow((y-.67+.15*sin(x*3.7+.3*odbicie))*8.6,2.))
			var odblysk: float = (.19+.14*cos(obrot+6.6*x)+.12*parcie)*swit
			var przydym: float = .935+.041*ruch-.11*smoothstep(.71,.95,y)
			var glebia: float = dol*(.13+.09*parcie)
			var farba: Color = Color(przydym+odblysk+glebia*.81,przydym+odblysk*.95+glebia,przydym+odblysk*.8+glebia*1.03,sila)
			siatka.append(p+(os*wymiar).rotated(kat))
			uv.append((fragment.position+t*fragment.size)/roz)
			pigment.append(tonacja*farba)
	_trasa(siatka,uv,pigment,n,n,papier)
	var al: float = sila*(.41+.19*odbicie+.23*parcie)
	var zimny: Color = ton("729b9d",al*.71)
	var cieply: Color = ton("ffe2aa",al)
	var szer: float = minf(absf(wymiar.x),absf(wymiar.y))
	_skra(siatka,n,n,Vector2(.137,.449),Vector2(.176,.277),Vector2(.214,.262),Vector2(.307,.228),szer*.021,zimny,cieply,k)
	_skra(siatka,n,n,Vector2(.285,.271),Vector2(.392,.089),Vector2(.471,.149),Vector2(.542,.144),szer*.012,zimny,ton("f4f3d9",sila*.56),k+2)
	_skra(siatka,n,n,Vector2(.56,.257),Vector2(.624,.205),Vector2(.753,.239),Vector2(.812,.286),szer*.018,zimny,cieply,k+5)
	_skra(siatka,n,n,Vector2(.31,.718),Vector2(.463,.676),Vector2(.603,.679),Vector2(.711,.528),szer*.012,zimny,ton("d8e6d9",.82*sila-al*.66),k+7)


# Rozdział ciepłego odbicia nieba i śniedzi płynącej pod powierzchnią.
func _strumien(os: PackedVector2Array, szer: float, sila: float, k: int, zar: float = 0.0, piana: float = 0.0) -> void:
	if sila <= 0.007 or szer < 0.8 or os.size() < 3:
		return
	var wez: float = -1.0 if os[0].x > os[os.size()-1].x else 1.0
	_powloka(0,os,szer*wez,sila,true,Color.WHITE,6,k,zar)
	if piana > 0.012:
		_powloka(2,os,szer*2.08*wez,sila*piana,true,Color(0.74 + 0.33*zar, 0.92, 0.98-0.26*zar),6,k,zar)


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
		if kropla.y > brzeg+7.:
			continue
		var kier: Vector2 = Vector2(vx*opor*opor,vy+2*g*t)
		var wys: float = 2.5 + 10.4*masa
		var nacisk: float = smoothstep(0.0,2.4,t) * (1.0-smoothstep(42.0,68.0,t))
		nacisk *= 1.-smoothstep(brzeg-9.,brzeg+7.,kropla.y)
		var lin: Color = Color(0.86 + 0.19*mul,0.96 - 0.18*mul,1.08 - 0.45*mul)
		if masa > 0.67:
			olej(8, kropla, Vector2(wys*0.69,wys+0.38*kier.length()),kier.angle()-1.53,nacisk*0.89,Vector2(.44,.67),lin,1)
		else:
			var kolor: String = "bfd5cc" if i % 3 == 0 else ("cbaa78" if mul > 0.45 else "809d9e")
			var pas: Vector2 = kier.normalized()*(wys*.61+.11*kier.length())
			var kroj: Vector2 = kropla+pas.orthogonal()*.19
			var chlod: Color = ton("285354" if mul<.4 else "644634",nacisk*.56)
			_mokry(kropla-pas,kroj-pas*.23,kroj+pas*.43,kropla+pas,wys*.74,chlod,ton(kolor,nacisk*.88),j)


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
		_grzywa(fala,Vector2(238,127+71*podcina),-0.18,leci,Vector2(0.38,0.86),Color(0.7,0.83,0.86),63,podcina)
		# Wyrwana od tyłu woda unosi resztki trzcin, wyżej od kolan.
		var kolano: Vector2 = tyl + Vector2(-91,20)
		var narasta: float = w(wyrzut-18,h1+2,h2+2,h3+26)
		var ramie: Vector2 = kolano + Vector2(26 + 161*e(h1,h3),-292*narasta)
		_prad(kolano,kolano+Vector2(-127,-142),ramie-Vector2(32,7),ramie+Vector2(117,71),127,narasta,36,0.32,0.84)
		_grzywa(kolano,Vector2(-311,361)*(.58+.42*narasta),0.19,narasta,Vector2(.58,.93),Color(.81,.94,.98),324,kotla)
		olej(9,kolano+Vector2(-54,-4),Vector2(-169,167),0.26+0.69*zrywa,narasta,Vector2(.55,.87),Color(.71,.81,.76))
		blask(tyl-Vector2(12,82),204,201,ton("83bda1",0.67*narasta))
		# Woda nieświadomie naśladuje wygięcie grzbietu przewoźnika.
		var a: Vector2 = brzeg + Vector2(183,-167*impet)
		var b: Vector2 = reka + Vector2(-191,317-142*kotla)
		_prad(brzeg, a, b, reka, 164+34*kotla,impet,302,0.08,0.57)
		var podloze: Vector2 = brzeg+Vector2(33,81)
		_prad(podloze, lom + Vector2(-171,134), lom + Vector2(67,207), reka + Vector2(11,14),114,impet,893,0.46,0.74)
		_grzywa(lom+Vector2(21,51),Vector2(-317,263+46*kotla), -0.07-0.29*kotla,impet,Vector2(.57,.53),Color(.84,.9,.91),138,kotla)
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
	blask(lina+Vector2(-17,9),119,32,ton("151c22",impet*.69),-.06)
	blask(lina-Vector2(12,46),83,79,ton("b4d8c6",impet*(.25+.43*kotla)))
	_grzywa(lina+Vector2(24,12),Vector2(-197,146+83*kotla),-0.33+falowanie,impet,Vector2(.37,.84),Color(.78,.93,.91),532,kotla)
	var bruzda: Vector2 = lina+Vector2(11,14)
	_mokry(bruzda-Vector2(79,7),bruzda-Vector2(36,5),bruzda+Vector2(4,17),bruzda+Vector2(67,7),9.2,ton("223b3b",impet*.83),ton("dae4ca",impet*(.31+.35*kotla)),375)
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


# Jasny brzeg leży na skręcie powrozu. Cień zagłębia się w rozluźnionych
# splotach, na naprężonym odcinku zostają drobne, mokre włókna.
func _konopie(sznur: PackedVector2Array, naciag: float, napor: float, sciska: float) -> void:
	if naciag<.02:
		return
	for i in range(1,25):
		var os: Vector2 = sznur[i-1].direction_to(sznur[i+1])
		var grubosc: float = (5.+2.*napor)*(.81+.34*r(55+i))
		var prog: float = sin(PI*i/26.)*.91+.09
		var bok: Vector2 = os.orthogonal()*grubosc*sqrt(prog)
		var lewo: Vector2 = sznur[i].lerp(sznur[i-1],.41+.34*r(113+i))
		var prawo: Vector2 = sznur[i].lerp(sznur[i+1],.48+.38*r(24+i))
		var s: Vector2 = sznur[i]
		var cien: Color = ton("261918",naciag*.77)
		var jas: Color = ton("f4d493",naciag*(.53+.25*sin(2.81*i+f*.08)))
		_mokry(lewo-bok*.68,s-bok*.61,lewo+bok*.94,prawo+bok*.87,grubosc*.74,cien,jas,128+i)
		if i%4==1:
			var odbicie: float = (.53+.41*sin(f*.148+i))*naciag
			var od: Vector2 = sznur[i]+bok
			var kon: Vector2 = sznur[i+1]+bok*.83
			_mokry(od,od-bok*.29,kon+bok*.39,kon,grubosc*.31,ton("87643b",odbicie),ton("fff1bf",odbicie),49+i)
		if i==6 or i==11 or i==17:
			var waga: float = .46+.37*sin(.19*f-i*.91)
			var al: float = waga*naciag*(1.-.6*sciska)
			var od: Vector2 = sznur[i]-bok*.77
			var kon: Vector2 = od+Vector2(-3,6+12*waga)
			_mokry(od,od+Vector2(-2,4),kon-Vector2(1,3),kon,5.,ton("33504b",al),ton("d5e0bb",al),311+i)


func _uwiaz(p: Vector2, wys: float, kat: float, wiez: Vector2, doplyw: float, napor: float, j: int) -> void:
	var zaczep: Vector2 = p+Vector2(.031,-.512).rotated(kat)*wys
	var od: Vector2 = wiez
	var kier: Vector2 = od.direction_to(zaczep)
	var dl: float = zaczep.distance_to(wiez)
	var bok: Vector2 = kier.orthogonal()*minf(8.,dl*.11)
	var luz: Vector2 = Vector2((j-1)*.067,.14)*dl*(1.-.76*napor)
	var nacisk: float = smoothstep(4.,24.,dl)*doplyw
	var cien: Color = ton("241719",nacisk)
	var swiatlo: Color = ton("dbb879",nacisk*.86)
	for i in range(2):
		var przes: Vector2 = bok*(-.64 if i==0 else .78)
		var s: Vector2 = od + przes*.76
		var c: Vector2 = zaczep - przes*.55
		var a: Vector2 = s.lerp(c,.35)+luz+przes
		var b: Vector2 = s.lerp(c,.71)+luz*.81+przes*.62
		_mokry(s,a,b,c,6.9-2.7*i,cien,swiatlo,21+j*36+i)
		_mokry(s+przes*.39,a+przes*.31,b,c,2.,ton("8b613d",nacisk),ton("e6c691",nacisk*.76),11+j+i)
	var skos: Vector2 = Vector2(.16,.069).rotated(kat)*wys
	_mokry(zaczep-skos,zaczep-skos*.37,zaczep+skos*.61,zaczep+skos,6.,cien,swiatlo,88+j)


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
	var oczka: int = 26
	var zapina: float = puls(h2, 11)
	var odrywa: float = puls(h3, 8)
	for i in range(oczka+1):
		var x: float = float(i)/oczka
		for j in range(oczka+1):
			var y: float = float(j)/oczka
			var p: Vector2 = _okno_sieci(x,y,zrodlo,podstawa,nadgarstek)
			var zwrot: float = 0.84 + 0.12 * sin(x*9 + y*5 + f*0.08)
			zwrot += 0.29 * zapina * x * (1-y) + 0.34*odrywa*y*y
			var grzbiet: float = .29+.24*sin(x*5.91+.061*f)
			var mokre: float = exp(-pow((grzbiet-y)*8.57,2.0))*(.17+.12*napor)
			zwrot += mokre-.095*smoothstep(.71,.95,y)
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
	var zaczep: Vector2 = _przylega(siatka,oczka+1,oczka+1,.92,.09)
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
	_konopie(sznur,linka,napor,sciska)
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
		var p: Vector2 = _przylega(siatka,oczka+1,oczka+1,x,1.)
		var kw: float = e(wyrzut-7,wyrzut+13)
		var wys: float = (32 + 47*kw) * (0.88+0.22*r(113+j))
		var obrot: float = 0.16*sin(f*0.12+j) + 0.33*puls(kiedy,4) - 0.6*sin(PI*e(wyrzut,kiedy))
		var napina: float = puls(kiedy,5)
		var splot: Vector2 = Vector2(.22,.71) if j==0 else (Vector2(.62,.67) if j==1 else Vector2(.84,.59))
		var wiez: Vector2 = _przylega(siatka,oczka+1,oczka+1,splot.x,splot.y)
		_uwiaz(p,wys,obrot,wiez,naciag,napina,j)
		var cien: float = naciag*smoothstep(T.y-95,T.y-8,p.y)
		blask(Vector2(p.x+8,T.y+6),wys*.67,wys*.19,ton("130f16",cien*.81),-.09)
		var odblysk: float = .13*napina+.051*sin(f*.094+j)
		olej(4,p,Vector2(wys*.83,wys),obrot,naciag,Vector2(.49,.71),Color(1.+odblysk,.96+odblysk*.92,.94+odblysk*.72))
		var otoczak: Vector2 = p+Vector2(.166,-.209).rotated(obrot)*wys
		var jas: Vector2 = Vector2(.116,.052).rotated(obrot)*wys
		_mokry(otoczak,otoczak+jas*.39,otoczak+jas*1.6,otoczak+jas*1.71,wys*.035,ton("ae8057",naciag*.66),ton("ffde9e",naciag*(.48+.42*napina)),199+j)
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

# Drobniejsze bańki nie odwracają światła razem ze skrętem nurtu.
# Po stronie gruntu cienka błona przepuszcza barwę ściółki.
func _pecherzyk(p: Vector2, wymiar: Vector2, kat: float, sila: float, pivot: Vector2, tint: Color, k: int, napor: float) -> void:
	if sila<.015 or not _wycinki.has(65):
		return
	var papier: Texture2D = _paleta[6]
	var fragment: Rect2 = _wycinki[65]
	var roz: Vector2 = papier.get_size()
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var pigment := PackedColorArray()
	var n: int = 11 if k<2 else 7
	var ugiecie: float = sin(.122*f+k)
	var polnoc: Vector2 = Vector2(.48,-.82).rotated(-kat+.19*ugiecie)
	for i in range(n):
		var x: float = i/float(n-1)
		for j in range(n):
			var y: float = j/float(n-1)
			var st: Vector2 = Vector2(x,y)
			var lokal: Vector2 = st-Vector2(.5,.5)
			var krawedz: float = smoothstep(.19,.46,lokal.length())
			var swit: float = exp(-pow((lokal.dot(polnoc)-.34)*9.3,2.0))
			var szklo: float = .85+.15*krawedz+.039*ugiecie
			var blik: float = swit*(.26+.23*napor)
			var al: float = sila*(.72+.28*krawedz)
			var odbicie: Color = Color(szklo+blik,szklo+.95*blik,szklo+.74*blik,al)
			var pos: Vector2 = (st-pivot)*wymiar
			pos.y += wymiar.y*.031*ugiecie*sin(PI*y)*x
			siatka.append(p+pos.rotated(kat))
			pigment.append(tint*odbicie)
			uv.append((fragment.position+st*fragment.size)/roz)
	_trasa(siatka,uv,pigment,n,n,papier)
	if k<2:
		var biel: Color = ton("eef6d3",sila*(.49+.21*ugiecie))
		var tonacja: Color = ton("356365",sila*.78)
		_skra(siatka,n,n,Vector2(.56,.06),Vector2(.71,.067),Vector2(.78,.162),Vector2(.84,.192),.055*wymiar.y,tonacja,biel,k+94)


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
	var n: int = 34
	var zafalowanie: float = minf(14.,wys*.092)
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
			p.y += zafalowanie*x*sin(f*0.18 + y*4) + 196*pekniecie*pekniecie*(y+.17)
			p.x += pekniecie * (x-.52)*136 + 39 * sin(PI*y)*doplyw*(1.-doplyw)
			var odslon: float = smoothstep(25.0,126.0,p.distance_to(twarz))
			var polysk: float = 0.64 + waga*.27 + jasnosc*x*0.35
			var swit: float = 0.74 + 0.38*smoothstep(.35,.91,y)
			var rysa: float = smoothstep(.66,.93,waga)
			var slizg: float = maxf(0.,cos(kat+1.09-.13*sin(f*.119)))
			var blask_szkla: float = pow(slizg,6.)*(.25+.21*jasnosc)*rysa
			var oddech: float = exp(-pow((p.distance_to(twarz)-53.)/17.,2.))*doplyw*jasnosc
			var dol: float = exp(-pow((y-.61-.049*sin(f*.072+x*7.9))*14.,2.))
			var ciecz: float = .14*dol+.15*oddech
			var pigment: Color = Color(swit*polysk+blask_szkla+.86*ciecz,.87*polysk+.94*blask_szkla+ciecz,.79*polysk+.83*blask_szkla+ciecz,sila)
			if przod:
				pigment.a *= lerpf(0.13+0.71*odslon,0.69,1.0-doplyw)
			else:
				pigment *= Color(.71,.74,.72,1.0)
			siatka.append(p)
			uv.append((wycinek.position+Vector2(x,y)*wycinek.size)/roz)
			barwy.append(pigment)
	_trasa(siatka,uv,barwy,n+1,n+1,obraz)
	if przod:
		# Paski szkła omijają twarz. Dolna krawędź zatrzymuje światło
		# od szyi dopiero przy drugim oddechu.
		var al: float = sila*(.53+.28*jasnosc)
		var chlod: Color = ton("73928b",al*.63)
		var skra: Color = ton("ffdfaa",al)
		_skra(siatka,n+1,n+1,Vector2(.121,.277),Vector2(.173,.186),Vector2(.238,.131),Vector2(.319,.105),wys*.019,chlod,skra,399)
		_skra(siatka,n+1,n+1,Vector2(.262,.212),Vector2(.344,.161),Vector2(.412,.149),Vector2(.489,.136),wys*.008,chlod,skra,408)
		_skra(siatka,n+1,n+1,Vector2(.743,.109),Vector2(.876,.189),Vector2(.891,.31),Vector2(.943,.383),wys*.013,chlod,ton("efead4",al),66)
		_skra(siatka,n+1,n+1,Vector2(.398,.627),Vector2(.546,.64),Vector2(.59,.798),Vector2(.729,.581),wys*.017,chlod,ton("a6cfc3",al*doplyw),465)
		_skra(siatka,n+1,n+1,Vector2(.587,.929),Vector2(.689,.916),Vector2(.741,.894),Vector2(.838,.796),wys*.021,chlod,ton("eed5a9",al*.84*doplyw),664)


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
		_grzywa(szyja + Vector2(-26,12),Vector2(-347,292),-0.91,rosnie*rana*.94,Vector2(.44,.48),Color(.71,.66,.48),832,szarp)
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
		_pecherzyk(pos,Vector2(dl,dl*1.13),.42*sin(i+t*7),sin(t*PI)*rana*.84,Vector2(.5,.53),Color(.81,.87,.91),i+120,szarp)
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
		_pecherzyk(p,Vector2(dl*(1.34-.36*podmuch),dl),kat,smoothstep(.0,.32,podmuch),Vector2(.5,.46),Color(1.0,1.09,.92),i,podmuch)
	var szycie: float = wydech*(.41+.36*szarp)
	_mokry(usta-Vector2(7,3),usta+Vector2(3,3),usta+Vector2(13,1),usta+Vector2(21,-3),4.3,ton("6a5335",szycie),ton("ffe9ab",szycie),129)
	blask(skrzela,117,91,ton("d0ecac",powrot*.67))
	blask(A("piers"),196,187,ton("87b198",puls(h3+12,12)*.61*moc))
	var skrzel: Vector2 = A("piers")+Vector2(11,-72)
	_prad(skrzela+Vector2(-12,0),skrzela+Vector2(32,-41),skrzel+Vector2(57,-38),skrzel,26,wydech,715,.13,.47)
	# Po rozdarciu woda wytryskuje między palcami. Część spada z barku z opóźnieniem.
	_bryzg(usta+Vector2(13,38),h3-4,2.1,8.1,138,57,.73)
	_bryzg(rekaw,h3+5,4.7,4.3,17,19,.47)
	_bryzg(T+Vector2(16,6), h3+25, 1.7,7.8,142,24,.81)
	_rozchodzenie(T+Vector2(21,3),h3+23,219,75)


# Głowa ryby i krawędź darni są niesione przez wodę, sprężyste końce
# pracują z opóźnieniem. Dla każdej materii źródło blasku jest po innej stronie.
func _pod_swiatlo(p: Vector2, wymiar: Vector2, kat: float, sila: float, pivot: Vector2, tint: Color, k: int, napor: float, darn: bool) -> void:
	var skad: int = 1 if darn else 6
	var pole: int = 19 if darn else 67
	if sila<.004 or not _wycinki.has(pole):
		return
	var papier: Texture2D = _paleta[skad]
	var fragment: Rect2 = _wycinki[pole]
	var roz: Vector2 = papier.get_size()
	var siatka := PackedVector2Array()
	var uv := PackedVector2Array()
	var pigment := PackedColorArray()
	var n: int = 13
	var wiek: float = k+f*(.078 if darn else .235)
	var oswietlenie: float = .48+.38*sin(wiek*.64)
	for i in range(n):
		var x: float = i/float(n-1)
		var ruch: float = sin(wiek+2.83*x)
		for j in range(n):
			var y: float = j/float(n-1)
			var st: Vector2 = Vector2(x,y)
			var poz: Vector2 = st-pivot
			var farba: Color
			if darn:
				var dol: float = smoothstep(.34,.95,y)
				poz.x += dol*(.027*ruch+.016*napor)*napor
				poz.y += dol*.017*sin(wiek+5.64*x-3.*y)*napor
				var mokre: float = exp(-pow((y-.17+.05*ruch)*10.4,2.0))*(.11+.17*oswietlenie)
				var swit: float = .94+.061*ruch-.17*dol+.14*napor*dol
				farba = Color(swit+1.06*mokre,swit+mokre,swit+.73*mokre,sila)
			else:
				var ogon: float = (1.-smoothstep(.31,.59,y))*(1.-smoothstep(.23,.72,x))
				poz.x += ogon*.032*ruch
				poz.y += ogon*.067*cos(wiek-3.54*x)
				var mokre: float = exp(-pow((y-.66+.085*ruch)*11.8,2.0))*(.19+.23*napor)
				var swit: float = .95+.061*ruch+.094*ogon
				farba = Color(swit+mokre,swit+.94*mokre,swit+.83*mokre,sila)
			siatka.append(p+(poz*wymiar).rotated(kat))
			pigment.append(farba*tint)
			uv.append((fragment.position+st*fragment.size)/roz)
	_trasa(siatka,uv,pigment,n,n,papier)
	var al: float = sila*(.23+.28*oswietlenie+.31*napor)
	var cieplo: Color = ton("e9be80",al)
	var tonacja: Color = ton("513927",al*.71)
	var gr: float = absf(wymiar.y)
	if darn:
		_skra(siatka,n,n,Vector2(.278,.789),Vector2(.354,.513),Vector2(.602,.619),Vector2(.613,.332),gr*.024,tonacja,cieplo,k)
		_skra(siatka,n,n,Vector2(.314,.244),Vector2(.408,.122),Vector2(.533,.074),Vector2(.597,.159),gr*.014,tonacja,cieplo,k+2)
	else:
		var oko: Vector2 = _przylega(siatka,n,n,.244,.747)
		var kres: Vector2 = oko+Vector2(-.017,-.015)*gr
		var biel: Color = ton("fff0ca",al)
		_mokry(kres+Vector2(-.012,.011)*gr,kres,kres+Vector2(.012,-.013)*gr,kres+Vector2(.022,-.011)*gr,gr*.021,tonacja,biel,k)
		_skra(siatka,n,n,Vector2(.383,.654),Vector2(.493,.572),Vector2(.494,.693),Vector2(.629,.614),gr*.018,ton("568487",al),biel,k+13)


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
	_powloka(6,os,szer*bok,sila,true,barwa,6,k,cieplo)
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
		_grzywa(wir,Vector2(311,279+84*przelom),-.19,rzeka,Vector2(.44,.84),Color(.66,.8,.86),273,przelom)
		for j in range(3):
			var t: float = u(g1-19+j*27,h2+21+j*17)
			var p: Vector2 = wir.bezier_interpolate(wir+Vector2(213,-374),reka+Vector2(112,-188),lewo,t)
			var wys: float = 116+47*r(181+j)
			_pod_swiatlo(p,Vector2(wys*(-1 if j==1 else 1), wys),-0.77+3.46*t,sin(PI*t)*.81,Vector2(.35,.52),Color(.77,.83,.94),55+j,przelom,false)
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
			_pod_swiatlo(p,Vector2(roz*signf(x),roz),1.2*z,fala*(1.-smoothstep(.2,.42,absf(z))),Vector2(.33,.56),Color(.71,.81,.82),i,przelom,false)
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
		_grzywa(dol,Vector2(281,131 + 81*podmywa),.18,prog,Vector2(.23,.89),Color(.66,.77,.71),187,podmywa)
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
			var unosi: float = sin(PI*plynie)
			var grunt: Vector2 = Vector2(pos.x+21*unosi,T.y+12*sin(k))
			blask(grunt,absf(szer)*.63,wys*(.19+.071*unosi),ton("17161a",widoczne*(.62-.25*unosi)),-.04)
			_pod_swiatlo(pos,Vector2(szer, wys*.91),obrot,widoczne,Vector2(.56,.44),Color(.68,.75,.73),k,unosi,true)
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
		_powloka(8,os,bok*gr,aktywny*(.85 if przod else .99),false,Color(.81,.94,.98),6,349+j,uderza)
		_strumien(os,41+j*7,aktywny*.7,91+j,.56 if j == 2 else .13,.89)
		if j == 0 or j == 2:
			var grzywa: float = w(h1,h2-4,h2+4,h3+9)
			_grzywa(czubek+Vector2(47*bok,29),Vector2(-227*bok,196),.33*bok,grzywa*.88,Vector2(.47,.37),Color(.77,.85,.82),361+j,wyskok)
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
		var dolot: float = smoothstep(.81,1.,q)
		var odblask: float = .13*sin(PI*q)*cos(i+q*4.9)
		var barwa: Color = Color(.66+odblask,.65+odblask*.81,.59+odblask*.69)
		var slady: Vector2 = Vector2(p.x+5*bok,poczatek.y-2.+9.*r(i+610))
		blask(slady,dl*.81,dl*.19,ton("14181d",dolot*zycie*.67),-.08*bok)
		olej(6,p,Vector2(dl*bok,dl*.62),q*(3.52+i*.23)+i,zycie,Vector2(.57,.48),barwa,5)
		var dotyk: float = zycie*dolot*(1.-.7*smoothstep(.935,1.,q))
		var skos: Vector2 = Vector2(dl*.78,bok*3)
		_mokry(slady-skos,slady-Vector2(11,7),slady+Vector2(5,9),slady+skos*.68,dl*.063,ton("35261a",dotyk),ton("cdac76",dotyk*.94),175+i)
		if i == 4 or i == 9:
			olej(9,p,Vector2(-dl,dl),.23+q*7,zycie,Vector2(.51,.79),Color(.72,.76,.64))
	if not przod:
		return
	blask(reka,141,132,ton("9cb5b4",wstega*.51+.33*przelom))
	blask(stopy,174,131,ton("c8dcca",.71*uderza+.49*wyskok))
	for j in range(2):
		var but: Vector2 = B("stopa") if j==0 else B("tyl")
		var bok: float = 1. if j==0 else -1.
		var mokry: float = .74*uderza+.21*wyskok
		var kostka: Vector2 = but+Vector2(-4,-9)
		blask(kostka,62,18,ton("253330",mokry*.62),.09*bok)
		_mokry(kostka-Vector2(51,4),kostka-Vector2(39,-7),kostka+Vector2(16,7),kostka+Vector2(35,-7),7.+4*uderza,ton("397373",mokry),ton("e5ecd2",mokry*.83),328+j)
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
		_grzywa(pod,Vector2(-bok*(223+137*q),wys),.21*bok,rozbryzg,Vector2(.47,.91),Color(.92,.93,.87),575+j,laduje)
		_bryzg(pod,h3-3+j*3,11*bok,17,99+j,34)
		_rozchodzenie(pod,h3+4+j*9,217+47*j,79+j,.23)
	_rozchodzenie(T,h3+26,267,37,.19)
	olej(2,T+Vector2(82,9),Vector2(-622,116),0.02,w(h3-1,h3+9,h3+33,282)*.86)
