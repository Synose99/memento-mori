extends "res://teatr/efekty/pedzel.gd"
## Płomień przestrogi. Szkło zostaje w ręce Guślarza. Od środka lampy
## wychodzi płomień z dwiema fałdami. Skraj zewnętrzny przejmuje nacisk.
## Po czystym kontakcie żar wraca wzdłuż nadgarstka do serca.


# Wypukła strona płomienia odmalowana z oryginalnej świecy. Oś płynie
# wzdłuż uderzenia, końce pasm zawracają z opóźnieniem.
func _zagiew(p: Vector2, c1: Vector2, c2: Vector2, kon: Vector2, gr: float, al: float, goraco: float, sadza: float, k: int, dym: bool = false) -> void:
	var dl: float = kon.distance_to(p)
	if gr<1. or al<.004 or dl<2.:
		return
	var obraz: Texture2D = _paleta[2]
	var motyw: Rect2 = _wycinki[22 if dym else 29]
	var roz: Vector2 = obraz.get_size()
	var bok: Vector2 = p.direction_to(kon).orthogonal()
	var widac: float = al*smoothstep(2.,gr*.37+3.,dl)
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var kol := PackedColorArray()
	var rdzen := PackedVector2Array()
	var skos: float = k*.87-f*(.116+.069*r(k))
	var wyrwa: float = clampf(sadza,0.,1.)
	var luk: float = minf(1.,dl/(.79*gr))
	var blik: float = clampf(goraco,0.,1.24)
	for i in range(28):
		var q: float = i/27.
		var pod: Vector2 = p.lerp(kon,q)
		var prog: float = sin(q*PI)
		var ugiecie: float = (p.bezier_interpolate(c1,c2,kon,q)-pod).dot(bok)
		var fala: float = .123*sin(skos+8.41*q)+.058*cos(.74*skos+13.28*q)
		var s: Vector2 = pod+bok*(ugiecie+gr*prog*fala)*luk
		var os: float = .329+.561*pow(q,1.34)
		var szer: float = gr*(1.97+.16*sin(skos+8.*q))
		var blask_szkla: float = .53+.29*sin(skos+5.33*q)
		if i<23:
			rdzen.append(s+bok*gr*prog*.091*cos(skos+3.41*q))
		for j in range(14):
			var t: float = j/13.
			var x: float = .23+.753*t
			var szczyt: float = exp(-pow((x-os+.021)*7.4,2.0))
			var odcien: Color = Color(1.11,.76,.55).lerp(Color(.38,.29,.45),wyrwa)
			var podmalowka: Color = odcien.lerp(Color(1.18,1.02,1.14),szczyt*.54)
			var farba: Color = podmalowka*(.86+.25*blask_szkla+.14*blik)
			var przezroczystosc: float = smoothstep(.0,.13,q+.047)*(1.-.54*wyrwa)
			var punkt: Vector2 = s+bok*(os-x)*szer
			var st: Vector2 = Vector2(x,.463*(1.-q))
			if dym:
				punkt = s+bok*(.5-t)*gr*(.73+.26*prog)
				st = Vector2(q,t)
				przezroczystosc = .76+.24*prog
				var odblask: float = exp(-pow((t-.47-.18*fala)*5.1,2.0))
				var chlod: Color = Color(.39,.33,.51).lerp(Color(.19,.15,.23),wyrwa)
				farba = chlod.lerp(Color(.97,.78,.62),odblask*(.29+.26*blik+.16*blask_szkla))
			else:
				farba += Color(.16,.27,.54)*szczyt*blik
			xy.append(punkt)
			uv.append((motyw.position+motyw.size*st)/roz)
			kol.append(Color(farba,widac*przezroczystosc))
	_trasa(xy,uv,kol,28,14,obraz)
	if dym:
		return
	var sila: float = widac*(1.-.72*wyrwa)
	var jas: Color = ton("ffdd91",sila).lerp(ton("fff8df",sila),minf(1.,blik))
	var cien: Color = ton("74323b",sila*.41)
	var zolc: Color = ton("f8933c",sila*.62)
	impasto(rdzen,minf(dl*.17,gr*.28),cien,zolc,jas,k,2.36)
	blask(rdzen[6],gr*.68,gr*.47,Color(jas,.41*sila),p.angle_to_point(kon))


# Połysk szkła dochodzi do dłoni i do kałuży po przeciwnej stronie buta.
func _przeswit(p: Vector2, chwila: float, nacisk: float, szarzeje: float, al: float) -> void:
	var m: float = al*(.53+.47*chwila)*(1.-.63*szarzeje)
	var ogien: Color = ton("ee9246").lerp(ton("ffe7ba"),nacisk)
	var iskra: float = sin(f*.319)
	if not przod:
		blask(p,235+89*nacisk,196+37*chwila,Color(ogien,m*.67))
		var grunt: Vector2 = Vector2(p.x-21*d,S.y-6)
		blask(grunt,208,64,Color(ogien,m*.66))
		for i in range(5):
			var z: float = r(112+i)
			var s: Vector2 = grunt+Vector2((z-.53)*192.,-16.+r(23+i)*28.)
			var kon: Vector2 = s+Vector2(45+72*z,6.*sin(i))
			var a: Vector2 = s+Vector2(17,9.*sin(i+f*.115))
			var b: Vector2 = kon-Vector2(32,13.*cos(i+f*.079))
			_zagiew(s,a,b,kon,16.+19.*z,m*.57,nacisk,szarzeje,73+i,true)
		return
	blask(A("dlon"),75,56,Color(ogien,m*.71))
	blask(A("oko")+Vector2(0,29),81,38,Color(ogien,m*.47),d*.32)
	blask(p,101,96,Color(ogien,m*.71))
	var blask_knota: Vector2 = p+Vector2(d*(16.*chwila+6.*iskra),-27.-11.*nacisk)
	_zagiew(p,p+Vector2(4,-17),blask_knota-Vector2(7,-9),blask_knota,21.+9.*nacisk,al,chwila,szarzeje,26)
	for i in range(2):
		var bok: float = -1. if i==0 else 1.
		var skos: Vector2 = Vector2(17*bok,1.9*iskra)
		var smuga := PackedVector2Array()
		for j in range(12):
			var q: float = j/11.
			smuga.append(p+skos+Vector2(bok*1.6*sin(3.84*q),-24.+39.*q))
		impasto(smuga,4.+1.2*chwila,ton("67322d",m),Color(ogien,m*.71),ton("fff4b1",m*.86),52+i,1.71)


# Jedna maleńka porcja ognia wraca za każdy Perfect. Rozjaśnia od spodu
# palce, schodzi po rękawie i zostaje w fałdzie płaszcza na piersi.
func _skupienie(at: float, i: int, punkt: Vector2, knot: Vector2, al: float) -> void:
	var aktywne: float = w(at,at+3,at+18,at+26)
	if aktywne<.006:
		return
	var piers: Vector2 = A("piers")+Vector2(-13*d,19.-14*i)
	var q: float = e(at,at+15)
	var odzysk: float = puls(at+15,4.7)
	var a: Vector2 = punkt.lerp(knot,.83)+Vector2(32*d,-91.+29.*i)
	var b: Vector2 = piers+Vector2(112*d,57.-27.*i)
	var pos: Vector2 = punkt.bezier_interpolate(a,b,piers,q)
	var ogon: Vector2 = punkt.bezier_interpolate(a,b,piers,maxf(0.,q-.34))
	var roz: float = sin(PI*q)
	if not przod:
		blask(piers,138,121,ton("efa344",odzysk*.71))
		return
	var widok: float = aktywne*al
	_zagiew(pos,pos+Vector2(37*d,11),ogon-Vector2(47*d,53),ogon,33.+24.*roz,widok,1.,0.,42+i)
	blask(pos,57+22*roz,48+13*roz,ton("ffecaf",widok*.84))
	blask(piers,83,74,ton("ffd085",odzysk*.73))
	var kres: Vector2 = piers+Vector2(-12*d,-58.-15*i)
	_zagiew(piers,piers-Vector2(16*d,37),kres+Vector2(11*d,15),kres,31.,odzysk,.67,.0,135+i)


# Kierunek rozprysku zależy od tego, ile ognia przeszło przez zasłonę.
# Wygaszony podmuch rozsypuje popiół po stronie broniącego się.
func _knoty(at: float, i: int, styk: Vector2, sila: float, slabo: float, ogien: float) -> void:
	if f<=at or f>at+47:
		return
	var wiek: float = f-at
	var bok: float = d*(1.-2.*slabo)
	for j in range(17):
		var k: int = 297*i+j
		var zar: bool = j%5==1
		if przod!=(zar or j%3==2):
			continue
		var q: float = wiek-r(36+k)*3.47
		var czas: float = 19.+21.*r(712+k)
		if q<0. or q>czas:
			continue
		var t: float = q/czas
		var ciezar: float = r(383+k)
		var nacisk: float = sin(t*PI)*sila
		var kat: float = sin(k+.17*q)
		var x: float = (42.+135.*ciezar)*bok*t+kat*31.*sin(PI*t)
		var y: float = (175.+51.*slabo)*t*t-(69.+161.*r(812+k))*t
		var pos: Vector2 = styk+Vector2(x,y)
		var wiatr: Vector2 = Vector2((14.+29.*ciezar)*bok,(41.*t-19.-13.*r(k))*1.21)
		var s: Vector2 = pos+wiatr
		var gr: float = 7.+19.*r(522+k)
		if zar:
			_zagiew(pos,pos+Vector2(12*d,-16),s-Vector2(11*d,-12),s,gr,nacisk,ogien,slabo,k)
		else:
			var skos: Vector2 = wiatr*.63
			var os := PackedVector2Array([pos-skos*.54,pos,pos+skos*.43+Vector2(4,2),pos+skos])
			var jas: Color = ton("ffdf94",nacisk).lerp(ton("826175",nacisk),slabo)
			impasto(os,gr*.39,ton("4a242c",nacisk*.49),ton("ac603f",nacisk*.73),jas,k,1.31)


# Dopiero domknięcie trzeciego Perfect wysyła odbicie do oczu napastnika.
# Najpierw jest wąskie i ostre. W oku rozpływa się w mleczną, ciężką zasłonę.
func _oslepienie(od: Vector2, al: float) -> void:
	if f<h3:
		return
	var oko: Vector2 = B("oko")
	var skron: Vector2 = B("glowa").lerp(oko,.61)
	var a: Vector2 = od+Vector2(208*d,-227)
	var b: Vector2 = oko+Vector2(-214*d,109)
	var ruch: float = e(h3,h3+16)
	var szczyt: float = puls(h3+16,4.4)
	var powieki: float = w(h3+12,h3+18,h3+39,285)
	var lot: float = w(h3,h3+4,h3+14,h3+24)
	var jas: float = sin(ruch*PI)
	var czub: Vector2 = od.bezier_interpolate(a,b,oko,ruch)
	if not przod:
		blask(czub,247,194,ton("ffe2aa",lot*.62))
		blask(oko,327,244,ton("ffe8bb",szczyt*.91))
		blask(skron,242,179,ton("a0a9ce",powieki*.67))
		blask(Vector2(czub.x,T.y),192,53,ton("e5c285",lot*.57))
		return
	for i in range(3):
		var q: float = e(h3+5+i*3,h3+20+i*3)
		var ogon: Vector2 = od.bezier_interpolate(a,b,oko,q)
		var z: float = (i-1)*jas
		var przegub: Vector2 = a.lerp(b,q)
		var wydech: Vector2 = ogon.lerp(przegub,.73)+Vector2(0,-71*z)
		var zagiecie: Vector2 = b.lerp(czub,.14)+Vector2(0,148*z)
		_zagiew(ogon,wydech,zagiecie,czub,124.+28.*i,.58*lot,.86,.06,345+i,true)
		_zagiew(ogon,wydech,zagiecie,czub,47.+21.*jas,lot*(.92-.18*i),1.,0.,129+i)
	blask(oko,112+73*szczyt,83+52*szczyt,ton("fff2cc",powieki*.64+szczyt*.58))
	blask(skron,87,58,ton("eadce4",powieki*.67))
	var kurcz: float = e(h3+15,h3+25)
	for i in range(2):
		var bok: float = -1. if i==0 else 1.
		var p: Vector2 = oko+Vector2((-29-7*i)*d,3*bok+2)
		var kon: Vector2 = oko+Vector2((41+19*i)*d,4*bok-8)
		var skos: Vector2 = oko+Vector2(-11*d,bok*(17-14*kurcz))
		var druga: Vector2 = oko+Vector2(28*d,bok*(11-8*kurcz)-4)
		_zagiew(p,skos,druga,kon,43.-9.*i,powieki*.76,1.,.04,65+i,true)
		var krawedz := PackedVector2Array()
		for j in range(15):
			var t: float = j/14.
			krawedz.append(p.bezier_interpolate(skos,druga,kon,t))
		impasto(krawedz,6.+8.*szczyt,ton("875e4a",powieki*.53),ton("e6c6a9",powieki*.66),ton("fff2cc",powieki*.89),241+i,1.17)
	var warka: float = sin(.166*f)
	var pod: Vector2 = oko+Vector2(3*d,1)
	var ogon: Vector2 = pod+Vector2((51+24*kurcz)*d,-43-17*warka)
	_zagiew(pod,pod+Vector2(28*d,-37),ogon+Vector2(-13*d,41),ogon,23.,powieki*.63,1.,.04,31)
	blask(oko,47,22,ton("ffedbc",powieki*.76*al))
	_knoty(h3+15,4,oko,powieki,.36,1.)


func maluj() -> void:
	if f<=h1-54 or f>=287.:
		return
	var lampa: Vector2 = A("rekwizyt")+Vector2(0,8)
	var dlon: Vector2 = A("dlon")
	var parada: Vector2 = _a.get("parada",dlon+Vector2(83.*d,-9))
	var rozwin: float = e(h1-42,h1-4)
	var zamknij: float = e(h3+7,minf(279.,h3+36))
	var al: float = w(h1-54,h1-27,h3+31,287)
	var pelnia: float = rozwin*(1.-zamknij)
	var wyprzedza: float = 0.
	var lampka: float = 0.
	var slabo: float = 0.
	var zrywa: float = 0.
	var wybija: float = 0.
	var kierunek: float = 0.
	var czyste: int = 0
	var miejsca := PackedVector2Array()
	for i in range(3):
		var at: float = h1 if i==0 else (h2 if i==1 else h3)
		var ocena: String = wynik(i) if f>=at else ""
		var dobry: bool = ocena=="perfect"
		var przyjal: float = .46 if ocena=="bad" else (.94 if ocena=="miss" else .0)
		var paruje: float = 1. if dobry else (.62 if ocena=="good" else .19)
		var naprezenie: float = puls(at-4,4.4)
		var cios: float = w(at-1,at+2,at+4,at+11)
		wyprzedza += naprezenie
		kierunek += naprezenie*(i-1.)
		lampka += cios*paruje
		slabo += w(at,at+4,at+9,at+17)*przyjal
		zrywa += cios*(.61+.39*przyjal)
		wybija += puls(at+8,4.3)*paruje*e(at,at+4)
		if dobry:
			czyste += 1
		var styk: Vector2 = parada+Vector2(9*d,(i-1.)*47.)
		miejsca.append(styk)
		_knoty(at,i,styk,al,przyjal,paruje)
		if dobry:
			_skupienie(at,i,styk,lampa,al)
	var oddech: float = sin(f*.126)
	var buch: float = .28+.47*wyprzedza+.57*lampka
	var na_zewnatrz: float = 51*wyprzedza-66*zrywa+53*wybija-61*slabo+41*zamknij
	var s: Vector2 = lampa.lerp(parada,pelnia)+Vector2(d*na_zewnatrz,31.*kierunek+32*slabo)*pelnia
	var gr: float = (93.+23*wyprzedza+26*lampka)*(1.-.49*zamknij)
	var wys: float = (132.+51*wyprzedza+27*lampka)*(1.-.44*slabo)
	var brzeg: Vector2 = s+Vector2(d*(16.+17*oddech),-wys)*pelnia
	var dol: Vector2 = s+Vector2(d*(-39.+19*oddech),wys*.86)*pelnia
	_przeswit(lampa,buch,lampka,slabo,al)
	if not przod:
		blask(s,212+57*wyprzedza,239+38*lampka,ton("eb9a49",al*pelnia*(.47+.28*buch)))
		blask(dol,133,156,ton("793434",slabo*pelnia))
		_zagiew(dol,dol+Vector2(134*d,-39),brzeg+Vector2((89-95*zrywa)*d,-37),brzeg,257.,.81*pelnia,buch,slabo,214,true)
	else:
		var sciana: float = al*pelnia
		for i in range(2):
			var bok: float = 1. if i==0 else -1.
			var kon: Vector2 = brzeg if i==0 else dol
			var a: Vector2 = lampa+Vector2(39*d,-114*bok)*pelnia
			var b: Vector2 = s+Vector2((134-57*zrywa)*d,-63*bok)*pelnia
			var pol: Vector2 = s+Vector2(d*(53-38*slabo),-17*bok)*pelnia
			_zagiew(lampa,a,b,kon,gr*(1.61-.37*i),sciana*.81,buch,slabo,131+i,true)
			_zagiew(lampa,a,b,kon,gr*(1.03-.19*i),sciana*.86,buch,slabo,147+i)
			_zagiew(pol,lampa.lerp(pol,.43),b,kon,gr*(.73-.14*i),sciana*.74,lampka,slabo,176+i)
		var ostry: Vector2 = s+Vector2(d*(33+28*buch),17*oddech)
		_zagiew(lampa,lampa+Vector2(-14*d,-49),ostry+Vector2(-49*d,63),ostry,64+43*lampka,al,buch,slabo,356)
		blask(s,103+47*lampka,152,ton("ffc969",sciana*(.38+.51*lampka)))
		blask(dlon,69,57,ton("fa9d45",sciana*(.52+.21*lampka)))
		for i in range(3):
			var at: float = h1 if i==0 else (h2 if i==1 else h3)
			var rozblysk: float = puls(at-1,3.8)*(.74-.51*slabo)
			blask(miejsca[i],86,72,ton("ffedc3",rozblysk*al))
	if czyste==3:
		_oslepienie(miejsca[2],al)
