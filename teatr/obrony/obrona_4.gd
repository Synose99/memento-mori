extends "res://teatr/efekty/pedzel.gd"
## Popielna tarcza. Żużel zbiera się z podłoża w dłoni Strażniczki.
## Pęknięcie biegnie wzdłuż krzywizny tarczy, a po udanym przyjęciu
## ciosu mała łuska osiada na ciele. Trzy kontakty mają osobne ślady.
const WEGIEL := "371b28"
const RDZA := "ad4225"
const ZAR := "ffad4b"
const KREM := "ffe1a0"


func maluj() -> void:
	if f<g1-16 or f>=287.0:
		return
	var zaciag := w(g1-16,g2,h3+10,265)
	var ilosc := w(g1+4,wyrzut-3,h3+9,h3+45)
	var zrzut := e(h3+7,h3+45)
	var bok := -1.0 if T.x<S.x else 1.0
	var dlon := A("dlon")
	var zastaw := A("parada")
	if zastaw.distance_to(S)<1.0:
		zastaw = dlon+Vector2(12*bok,-5)
	var schron := dlon+Vector2(13*bok,-3)
	var oparcie := schron.lerp(zastaw,w(h1-8,h1,h3+5,h3+15))
	var czasy: Array[float] = [h1,h2,h3]
	var sila := 0.0
	var wyrwa := 0.0
	var cofniecie := 0.0
	var zysk := 0.0
	var stuk := 0.0
	for i in range(3):
		var at: float = czasy[i]
		var wynik_ciosu := wynik(i)
		var sprzez := _ucieczka(wynik_ciosu)
		var impuls := puls(at+1.0,4.0)
		stuk += impuls
		sila += impuls*(1.0-0.48*sprzez)
		if f<at or wynik_ciosu.is_empty():
			continue
		var ruch := w(at,at+3,at+5,at+15)
		cofniecie += (8.0+21.0*sprzez)*ruch-4.1*puls(at+9,3.8)
		wyrwa += sprzez*w(at,at+4,at+9,at+18)
		if wynik_ciosu in ["perfect","good"]:
			zysk += e(at+5,at+17)
	var zacisk := 1.0-0.31*wyrwa+0.062*zysk
	var srodek := oparcie+Vector2((7.0-cofniecie)*bok,0.17*cofniecie+14*zrzut)
	var doziem := S+Vector2(bok*131,0)
	if not przod:
		blask(A("piers"),242,276,ton("af3b20",0.49*ilosc+0.21*sila))
		blask(srodek,211,291,ton("e96323",ilosc*(0.6+0.26*sila)))
		blask(doziem,237,53,ton("e1782c",0.69*zaciag+0.28*sila))
		_kuznia(doziem,dlon,bok,zaciag,zrzut)
		return
	blask(dlon,98,93,ton("f99a46",0.51*zaciag))
	blask(A("rekwizyt"),84,104,ton("fb8435",0.33*zaciag))
	_pyl(doziem,dlon,srodek,bok,zaciag,zrzut)
	# Najpierw rośnie głębsza skorupa. Na niej układają się nieregularne
	# płaty zduszonego popiołu. Krawędź ruchomego szwu zostaje przy dłoni.
	if ilosc>0.004:
		var os := srodek+Vector2(16*bok,1.3*sin(f*.116))
		var ksztalt := _luk(os+Vector2(-58*bok,158),os+Vector2(112*bok,73),os+Vector2(72*bok,-119),os+Vector2(-64*bok,-165),34)
		impasto(ksztalt,(47+17*zysk)*ilosc,ton(WEGIEL,ilosc),ton(RDZA,ilosc),ton(ZAR,0.69*ilosc),709,1.42)
		for j in [0,2,1]:
			var plyta: int = j
			var at := czasy[plyta]
			var przyjecie := wynik(plyta)
			var cieplo := w(at-9,at+1,at+5,at+17)
			var utrata := _ucieczka(przyjecie)*w(at,at+4,at+11,at+21)
			var t := e(g1+11*plyta,g2+21+plyta*10)
			var ubytek := e(h3+8+4*plyta,h3+43+5*plyta)
			var k := t*(1.0-ubytek)
			if k<0.003:
				continue
			var x := (-22.0 if plyta!=1 else 0.0)-11.0*utrata
			var y := (plyta-1.0)*80.0
			var pocz := doziem+Vector2((36*plyta-47)*bok,13*sin(plyta))
			var s := pocz.lerp(srodek+Vector2(x*bok,y),t)
			s += Vector2(bok*(53*sin(PI*t)+68*sin(7*plyta)*ubytek),244*ubytek*ubytek-37*sin(PI*ubytek))
			var rozmiar := Vector2(189.0 if plyta==1 else 139.0,169.0 if plyta==1 else 161.0)
			rozmiar *= Vector2(bok*zacisk*(0.67+0.33*k),0.66+0.34*k)
			_plytka(plyta,s,rozmiar,0.17*sila+cieplo,utrata,ubytek,k*(1.0-smoothstep(0.65,1.0,zrzut)))
		_jezyki(srodek,bok,ilosc,sila,wyrwa)
		blask(oparcie,82+stuk*62,103+stuk*32,ton("ff8b38",ilosc*(0.35+0.44*sila)))
	for i in range(3):
		var ocena := wynik(i)
		if f<czasy[i]-12:
			continue
		_odpowiedz(i,czasy[i],ocena,srodek,bok)
		if ocena in ["perfect","good"] and f>=czasy[i]:
			_luska(i,czasy[i],srodek,bok,ocena=="perfect")


func _ucieczka(ocena: String) -> float:
	match ocena:
		"perfect": return 0.0
		"good": return 0.22
		"bad": return 0.48
		"miss": return 0.8
	return 0.0


func _luk(a: Vector2, c1: Vector2, c2: Vector2, b: Vector2, n: int, od: float=0.0, kres: float=1.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n):
		pts.append(a.bezier_interpolate(c1,c2,b,lerpf(od,kres,float(i)/(n-1))))
	return pts


## Ciemny wylot przy załamaniu posadzki. Płaty gruntu stygną w różnym
## tempie. Przy opadaniu płaszcza ciepło na chwilę zostaje przy pięcie.
func _kuznia(dol: Vector2, reka: Vector2, bok: float, al: float, opad: float) -> void:
	if al<0.004:
		return
	var zycie := .73+.09*sin(f*0.18)+.21*puls(g2,6)
	for i in range(5):
		var kod := 117+37*i
		var poziom := (i-2)*42.0
		var p := dol+Vector2(poziom,27.0*(r(kod)-0.58))
		var grzanie := w(g1-14+i*4,g1+12+i*4,h3+17,h3+55)
		var kat := -0.18+0.34*sin(i*1.83)
		var wymiar := Vector2(93+94*r(kod+8),68+29*r(51+kod))
		if i%2:
			wymiar.x *= -1
		olej(7,p,wymiar,kat,grzanie*.86,Vector2(.5,.46),ton("ce8b77"),4)
		blask(p,87,26,ton("ed6128",grzanie*zycie),kat)
		var refleks := p+Vector2(77.0*r(kod+3),21.0)
		var skos := _luk(refleks-Vector2(60,0),refleks+Vector2(-25,-6),refleks+Vector2(36,5),refleks+Vector2(114,0),16)
		impasto(skos,9+8*r(kod+2),ton("401c26",grzanie*.54),ton("ad4431",grzanie*.63),ton("ffad63",grzanie*.77),kod,.8)
	for i in range(3):
		var q := e(g1-12+i*11,g2+i*14)
		var a := dol+Vector2((i*57-32)*bok,-11)
		var b := reka+Vector2(41*bok,-48*i)
		var l := a+Vector2(bok*(123+i*28),-154)
		var k := b+Vector2(bok*(31*sin(f*.065+i)-32),99)
		var pts := _luk(a,l,k,b,28,opad,q)
		if q-opad>0.04:
			olej_po_linii(8,pts,(122+33*i)*bok,al*0.72,false,ton("de947d"),4)
			var czubek := pts[27]
			blask(czubek,108,124,ton("ce4b20",al*0.69))


## Poryw ma pionową składową grawitacji. Pod koniec drobiny tworzą
## obrzeże, później spadają, gdy dłoń puszcza spieczoną skorupę.
func _pyl(dol: Vector2, reka: Vector2, os: Vector2, bok: float, al: float, opad: float) -> void:
	for i in range(37):
		var kod := 1495+29*i
		var poczatek := g1-12+37*r(kod)
		var q := e(poczatek,chwyt+21*r(kod+89))
		var z := u(h3+3+13*r(kod+4),h3+37+21*r(kod+24))
		var zycie := w(poczatek-5,poczatek+11,h3+16,h3+56)
		if zycie<0.003:
			continue
		var v := 2.0*r(kod+8)-1.0
		var para := dol+Vector2((r(kod+1)-0.5)*237,23*r(kod+5))
		var pad := os+Vector2((75-85*v*v)*bok,146*v)
		var p := para.bezier_interpolate(para+Vector2(-bok*85,-119),reka+Vector2(bok*117,110),pad,q)
		p += Vector2(33*cos(i*4.1+f*.08),-34*sin(i+q*7))*sin(q*PI)
		var predkosc := Vector2((r(kod+77)-0.31)*220*bok,-104*r(kod+98))
		p += predkosc*z+Vector2(0,dol.y-pad.y-predkosc.y+9)*z*z
		var roz := 2.0+6.1*r(kod+7)
		var kat := f*.09+q*7.0+opad*8.6+i
		var al_odl := zycie*(0.97-0.65*q+0.42*opad)
		if i%5==1:
			olej(7,p,Vector2(4.5,2.7)*roz,kat,al_odl,Vector2(.5,.5),ton("de895f"),4)
		else:
			plama(p,roz,roz*(.29+.12*sin(kat)),ton("ec893b" if i%2 else KREM,al_odl),kat)
		if i%4==0:
			blask(p,roz*4,roz*2,ton("fd8036",al*0.6),kat)


## Dwie strony szczeliny mają wspólną ciągłą fakturę. Rozdzielamy je
## tylko tam, gdzie wynik kontaktu pozwolił ciosowi wedrzeć się do środka.
func _plytka(j: int, po: Vector2, szer: Vector2, cieplo: float, strata: float, odpad: float, a: float) -> void:
	var atlas: Texture2D = _paleta[4]
	var ramka: Rect2 = _wycinki[41 if j==1 else 47]
	var n := 17
	var tilt := (j-1)*0.43-0.14+odpad*1.47*sin(4.8*j+0.61)
	var ciezar := 1.0 if j==1 else 0.72
	for strona in range(2):
		var xy := PackedVector2Array()
		var uv := PackedVector2Array()
		var kolory := PackedColorArray()
		var pol := -1.0 if strona==0 else 1.0
		for i in range(n):
			var y := i/float(n-1)
			var v := y-0.5
			var szew := 0.52-0.21*v+0.067*sin(18.9*y+j)+0.029*sin(67*y+2.2*j)
			var wypych := 1.0-4.0*v*v
			var wyciecie := 0.12+0.88*wypych
			var nacisk := (0.25*strata+0.074*cieplo)*wypych
			for h in range(9):
				var t := h/8.0
				var x := lerpf(szew,float(strona),t)
				var u1 := x-0.5
				var przesun := 0.16*wypych-0.066*v+pol*strata*wyciecie*0.22
				var p := Vector2(u1+przesun-nacisk*(1.0-t),v+0.11*u1*u1+strata*pol*0.11)
				var postac := po+(p*szer).rotated(tilt*signf(szer.x))
				# Przeciwległe krawędzie ciemnieją, światło od środka
				# śledzi zmienny szew oraz odłupany grzbiet krawędzi.
				var ogien := (0.32+0.78*cieplo)*(1.0-smoothstep(0.0,0.41,t))*wyciecie
				var szczyt := 0.59+0.23*sin(f*0.056+4*y+j*1.75)
				var promien := 1.0-smoothstep(0.0,0.2,absf(x-szczyt))
				var jasnosc := 0.56+0.19*wypych+0.08*t+0.18*promien
				var kolor := Color(jasnosc+0.23+ogien,jasnosc+0.19*ogien,jasnosc*0.91-0.26*ogien)
				var miedzy := 1.0-strata*0.58*(1.0-t)
				xy.append(postac)
				var tex := Vector2(1.0-x,1.0-y) if j==2 else Vector2(x,y)
				uv.append((ramka.position+tex*ramka.size)/atlas.get_size())
				kolory.append(Color(kolor,a*miedzy*ciezar))
		_trasa(xy,uv,kolory,n,9,atlas)


## Ogień przyklejony do rantu. Uderzenie wyciska go w górę i w dół,
## pozostawiając widoczny środek płata zamiast zasłaniać fakturę blaskiem.
func _jezyki(os: Vector2, bok: float, al: float, odbicie: float, wyrwa: float) -> void:
	for i in range(6):
		var q := i/5.0
		var y := (q-0.5)*237
		var x := 92-y*y*.0047
		var zwrot := -1.0 if i<3 else 1.0
		var s := os+Vector2(x*bok,y)
		var raz := 0.54+0.26*sin(i*4.47+f*0.144)+0.42*odbicie
		var szer := 62+29*raz+17*r(47*i+174)
		var wys := 73+41*raz+14*sin(i*1.4)
		var kat := (-0.81-0.41*sin(q*PI)+0.29*sin(f*0.163+i))*zwrot*bok
		s += Vector2((6.0+9.0*sin(1.7*i+f*.08))*bok,8.0*cos(i*3.1+f*.11))
		var a := al*(0.77-0.36*wyrwa)
		olej(2,s,Vector2(szer*bok,-wys*zwrot),kat,a,Vector2(.26,.69),ton("ffb482"),4)
		blask(s,62,81,ton("ff761e",a*raz))
		if i%2==0:
			var p := s+Vector2(bok*(24+41*odbicie),zwrot*(52+45*raz))
			var linia := _luk(s,s+Vector2(bok*53,zwrot*14),p-Vector2(bok*38,zwrot*12),p,19)
			impasto(linia,11+14*raz,ton("502031",a),ton("d9531d",a),ton("ffcf61",a),i*31,0.78)


## Przy każdym kontakcie ocena wybiera stronę odrzutu oraz ilość
## przechodzącego popiołu. Zły chwyt pozostawia ciemną dziurę i ślad
## aż do klatki piersiowej. Przy Perfect cała fala uchodzi na zewnątrz.
func _odpowiedz(j: int, at: float, ocena: String, os: Vector2, bok: float) -> void:
	if f>at+57:
		return
	var s := os+Vector2(39*bok,(j-1)*31)
	var ladowanie := w(at-12,at-2,at+1,at+7)
	var dotyk := puls(at+1,3.4)
	var zew := s+Vector2(16*bok,0)
	blask(zew,124,113,ton("ff8b28",ladowanie*0.53))
	blask(zew,64,59,ton(KREM,dotyk*0.96))
	if f<at or ocena.is_empty():
		return
	var strata := _ucieczka(ocena)
	var odbicie := 1.0-strata
	var wydech := w(at,at+4,at+10,at+26)
	if strata>0.0:
		var q := e(at,at+9)
		var cel := A("piers").lerp(A("brzuch"),0.22*j+0.09)
		var p := s.lerp(cel,q)
		var droga := _luk(s,s+Vector2(-35*bok,39),cel+Vector2(42*bok,-45),cel,18,0,q)
		if q>0.01:
			impasto(droga,47*strata,ton("200e19",wydech),ton("622530",wydech),ton("e25225",wydech),j,1.8)
		var oddech := 0.73+0.23*sin(j*3.1)
		olej(8,p,Vector2(-162*bok,214)*oddech,-0.39,wydech*strata,Vector2(.54,.56),ton("b77271"),4)
		blask(p,123,136,ton("ec3613",strata*wydech))
		if strata>0.25:
			olej(7,p,Vector2(66,56)*strata,0.71+j*2,wydech,Vector2(.5,.5),ton("c8705b"),4)
	for k in range(19):
		var kod := 94+137*j+13*k
		var ucieka := r(kod+7)<strata
		var zwrot := -bok if ucieka else bok
		var q := u(at+r(kod+3)*3.1,at+17+31*r(kod+17))
		if q<0.001 or q>=1.0:
			continue
		var skala := (0.63+0.59*odbicie)*(0.57 if ucieka else 1.0)
		var odrzut := Vector2(zwrot*(68+199*r(kod+6)),117-352*r(kod+5))*skala
		var po := zew+odrzut*q+Vector2(0,218*q*q)
		var vel := odrzut+Vector2(0,436*q)
		var a := sin(PI*pow(q,0.71))
		var rozmiar := 2+6*r(kod+9)
		var kat := vel.angle()
		if k%4==0:
			olej(7,po,Vector2(5.8,4.1)*rozmiar,kat+q*6.2,a,Vector2(.5,.5),ton("f6a774"),4)
		else:
			plama(po,rozmiar*2.15,rozmiar*.49,ton("ff7b32",a),kat)
			plama(po+vel.normalized()*rozmiar,rozmiar,rozmiar*.23,ton(KREM,a),kat)
		blask(po,rozmiar*3,rozmiar*2,ton("f8872c",a*0.67),kat)
	if ocena=="perfect":
		var q := e(at,at+18)
		for k in range(2):
			var strona := -1.0 if k==0 else 1.0
			var dym := zew+Vector2(65*bok,119*strona)*q
			olej(8,dym,Vector2(131*bok,164*strona),-strona*0.63,wydech*0.63,Vector2(.45,.46),ton("d19675"),4)
			olej(2,dym,Vector2(126*bok,106*strona),strona*1.16,wydech*.86,Vector2(.24,.63),ton("ffdc91"),4)


## Jedna zachowana łuska odpowiada jednej premii osłony. Widać, z którego
## kontaktu pochodzi i jak zachodzi pod poprzednią na szwie przeszywanicy.
func _luska(j: int, at: float, po: Vector2, bok: float, czysto: bool) -> void:
	var t := e(at+2,at+20)
	var z := po+Vector2(11*bok,(j-1)*56)
	var bark := A("piers").lerp(A("brzuch"),0.36*j)
	var cel := bark+Vector2((-14+9*j)*bok,-18+j*6)
	var p := z.bezier_interpolate(z+Vector2(-24*bok,-76),cel+Vector2(38*bok,-55),cel,t)
	var zycie := w(at,at+6,258+j*4,283)
	var obr := 0.12+sin(PI*t)*1.78-0.16*j
	var rozmiar := Vector2(103*bok,84)*(0.84+0.42*sin(PI*t))
	var cieplo := 0.65*puls(at+20,6.8)+0.33*sin(PI*t)
	var ton_luski := ton("ffe6bb" if czysto else "e5b390")
	blask(cel,69,67,ton("ffdf84",zycie*cieplo*.46))
	olej(9,p,rozmiar,obr*bok,zycie,Vector2(.49,.54),ton_luski,4)
	blask(p,56,42,ton("ffad52",zycie*(0.18+0.41*cieplo)))
	if cieplo>0.01:
		var skos := p+Vector2(17*bok,-4)
		var krzywa := _luk(skos-Vector2(41*bok,-14),skos-Vector2(14*bok,-12),skos+Vector2(-12*bok,-15),skos+Vector2(2*bok,-24),11)
		impasto(krzywa,5.1,ton(RDZA,cieplo),ton(ZAR,cieplo),ton(KREM,cieplo),37+j,1.05)
