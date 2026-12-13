extends "res://teatr/efekty/pedzel.gd"
## Strażniczka • siedlisko ognia, popiół z paleniska i żywa tarnina.
const SLIWKA="3d2030"
const MOSIADZ="af4931"
const MIOD="ffd68a"

func maluj() -> void:
	if f<g1-26.:return
	match nr:
		1: piec()
		2: ciernie()
		3: swiatla()
		4: plyty()
		5: skora()

func wypal(i:int) -> Color:
	var wartosc:=.63+.36*r(129+i)
	return Color(wartosc,wartosc*(.86+.14*r(685+i)),wartosc*(.85+.11*r(i*3+17)))

func popiol(p:Vector2,at:float,count:int,dl:float,kier:float=1.) -> void:
	if f<at-4. or f>at+72:return
	for i in range(count):
		var q:=u(at-4+r(i+300)*11,at+23+46*r(450+i))
		if q<.001 or q>.999:continue
		var vel:=Vector2((r(434+i)-.39)*dl*1.46*kier,-dl*(.27+r(i+27)))
		var po:=p+vel*q+Vector2(0,dl*q*q*1.47)
		var v:=vel+Vector2(0,dl*q*2.94)
		var a:=sin(q*PI)
		var rr:=1.+r(53+i)*4
		if po.y>746:
			po.y=746.+(po.y-746.)*.017
			v.y=0.
		if i%6==0:
			olej(7,po,Vector2(rr*4.7,rr*2.5),v.angle()+6*q,a)
			slad(po,po+v.normalized()*rr*1.4,1.31,ton("ffa149",a),i)
		else:
			slad(po,po-v*(.012+rr*.004),rr,ton("f1723a" if i%2 else MIOD,a),i)
			if i%5==1:blask(po,12,12,ton("ffb74c",a*.72))

func knot(p:Vector2,kat:float,roz:float,al:float) -> void:
	var skos:=kat+.71+.12*sin(.22*f)
	_materia(2,p,Vector2(roz*(.94+.08*cos(f*.27)),roz),skos,al,Vector2(.23,.74),Color.WHITE,0,al)
	blask(p,roz*1.42,roz,ton("d35428",.68*al),kat)
	slad(p,p+Vector2.from_angle(kat)*roz*.34,5.,ton("ffc96a",.8*al))

func piec() -> void:
	var dlon:=A("dlon")
	var cel:=B("piers").lerp(B("dlon"),.43)+Vector2(-38,72)
	var sygnal:=w(g1-17,chwyt,wyrzut-4,h1+7)
	if not przod:
		blask(cel,328,346,ton("df5228",.55*w(wyrzut,h1,h3,267)))
		blask(T,358,67,ton("ffa15e",.46*w(h1,h2,h3+25,286)))
		# Kłosy rozsuwają się za miedzianą łuską. Później iskry z ukrytej szczeliny podpalają plewy.
		for i in range(13):
			var a:float=(i-6)*.31
			var q:=u(h2+14*r(i),h3+25+26*r(93+i))
			var p:=cel+Vector2(-122*cos(a),164*sin(a))+Vector2(-91.+194*r(82+i),-72.+301*q)*q
			olej(1,p,Vector2(62+35*r(i),103+78*r(i+140)),a-1.42+q*5.,w(g1+i*3,chwyt+i,h3,h3+45)*.54,Vector2(.2,.8),wypal(i),7)
		return
	knot(dlon,-1.13,94.+22*sin(f*.18),sygnal)
	# Najpierw nakładają się trzy pasy puklerza osłony. Szew pęka po skosie, potem przez grubość.
	for j in range(3):
		var at:=h1+j*18.
		var cel_j:=cel+Vector2(23.*cos(PI*j),-77.+j*84.)
		for i in range(2):
			var k:=j*3+i
			var roz:=e(g1+4*k,chwyt+2*k)
			var q:=u(h3-3+r(k)*6,h3+41+r(k+81)*30)
			var off:=Vector2(-47.+64*i+15.*r(k),37.*sin(i*1.4+j))
			var p:=cel_j+off+Vector2(11.*puls(at+4,6),-121.*(1.-roz))
			p+=q*Vector2((r(k+122)-.64)*481,-r(k+44)*221+493*q)
			p.y=minf(p.y,737.+r(k+417)*19.)
			var alpha:=roz*(1.-e(h3+16,h3+62))
			var skos:float=-.53+.66*sin(7*k)+q*8.6+.53*(j-1)
			var plate:=Vector2(146.,181.) if i==1 else Vector2(-85,113)
			var zer:=w(at-2,at+11,h3,h3+20)
			var kawalek:=plate*(.72+.35*r(765+k))
			_materia(1,p,kawalek,skos,alpha,Vector2(.5,.5),wypal(k),k,zer)
			_szew(p,kawalek,skos,alpha*zer,k)
			blask(p,124,91,ton("f6752b",zer*.67))
			knot(p,-1.11-r(k),92*zer,zer*.69)
		var droga:=PackedVector2Array()
		for i in range(46):
			var v:=i/45.
			var q:=e(wyrzut+5*j,at)*lerpf(.14,1.,v)
			var pp:=tor(j,q,dlon,cel_j)
			pp+=Vector2(21*sin(11*q+j),42*sin(q*9+j*2.3-.085*f))*sin(PI*q)
			droga.append(pp)
		var waga:=w(wyrzut-9+j*6,wyrzut+8+j*6,at-2,at+9)
		impasto(droga,57+9*j,ton(SLIWKA,waga*.73),ton(MOSIADZ,waga*.84),ton(MIOD,waga),j,1.78)
		for i in range(4):
			var x:=22+i*6
			knot(droga[x],(droga[x-3]-droga[x]).angle(),77+17*i,waga*.83)
		blask(cel_j,198,148,ton("f9a446",.87*puls(at+2,7)))
		for l in range(5):
			var link:=cel_j
			for i in range(10):
				var dest:=link+Vector2(22*r(j*70+l*21+i)-5,(l-2)*3.+24*r(i*4+21*l)-12.)
				var lum:=w(at-2+1.14*i,at+6+1.14*i,h3+2,h3+17)
				slad(link,dest,8,ton("dc5a21",lum),i)
				slad(link,dest,2.2,ton("fff3bc",lum),i+4)
				link=dest
		popiol(cel_j,at,53,176.+j*71.)
		for i in range(14):
			var q:=u(at,at+27.+35*r(i+433))
			var p:=cel_j+Vector2((r(609+i)-.39)*420.,-344*r(i+84)+463*q)*q
			olej(3,p,Vector2(91+43*r(313+i),68),q*6.+i,.72*sin(PI*q),Vector2(.5,.5),Color(.96,.75,.68),7)
	blask(cel,316,269,ton("ffcb73",puls(h3,6)*.73))

func ciernie() -> void:
	var rka:=A("dlon")
	var nad:=rka.lerp(A("piers"),.33)
	var stopy:=S+Vector2(79.,-8.)
	var reka:=B("dlon")
	if not przod:
		# Korona okala plecy od dołu. Nie domyka się nad otwartym barkiem.
		for i in range(9):
			var x:=i/8.
			var al:=w(g1+18.*x,chwyt+11.*x,h3+9,266)
			var p:=stopy+Vector2(-181*sin(PI*x)-73*(1.-x)+62*x*x,-526.*x)*al
			olej(3,p,Vector2(204,186)*al,x*2.67-1.8+puls(h1+38*x,7.)*.18,al,Vector2(.51,.66),wypal(i))
		blask(stopy,263,73,ton("dc733d",.42*w(g1,chwyt,h3,262)))
		return
	for j in range(3):
		var at:=h1+18*j
		var tar:=nad+Vector2(24.-j*17.,-17.-j*2.)
		var end:=S+Vector2(212+sin(j*3.1)*34.,-449+137*j)
		var bud:=tar.lerp(end,e(g2+j*13,at-8))
		var tlak:=puls(at+1,6)
		bud.x-=46*tlak
		var q:=u(at-23,at)
		var kin:=reka.lerp(bud,q)+Vector2(0,-62*sin(q*PI))
		# Ataki Leszego, za każdym razem inną stroną gałęzi.
		var al1:=w(at-25,at-18,at,at+7)
		olej(1 if j!=1 else 3,kin,Vector2(-184,148),sin(1.+j*2.+q),al1,Vector2(.55,.53),Color(.88,.9,.82),5)
		for k in range(6):
			var vec:=kin+Vector2(89*r(k+55),-35+r(k*4)*72)
			olej(4,vec,Vector2(81,50),j+k*.4,.65*sin(q*PI),Vector2(.5,.5),Color(.89,.82,.62),5)
		var galaz:=PackedVector2Array()
		for n in range(43):
			var x:=n/42.
			var p:=tar.lerp(bud,x)+Vector2(39*sin(TAU*x+j*3.),43*cos(x*8+j))*sin(x*PI)
			galaz.append(p)
		var al:=w(g1+4*j,g2,h3+7,258)
		impasto(galaz,26.,ton("2c1722",al),ton("66362a",al),ton("e6ad71",al),j,1.43)
		olej(3,galaz[18],Vector2(163,116)*al,(galaz[33]-galaz[10]).angle()+.76,al)
		var rozmiar:=Vector2(84.,91.)*(al+.41*tlak)
		var rot:=-.41+.44*j
		_materia(4,bud,rozmiar,rot,al,Vector2(.5,.5),Color.WHITE,j,tlak)
		var preciki:=bud+(Vector2(-.063,-.107)*rozmiar).rotated(rot)
		blask(preciki,32.,21.,ton("ffc58c",al*(.16+.63*tlak)),rot)
		for kolec in range(5):
			var t:=.32+.14*kolec
			var idx:=floori(42*t)
			var p:=galaz[idx]
			var kornik:=galaz[idx].direction_to(galaz[idx+1])
			var szpic:=kornik.orthogonal()*(1. if kolec%2 else -1.)
			var koniec:=p+szpic*(14.+9.*r(kolec+22))*al-kornik*11.
			var odl:=p.lerp(koniec,.44)
			var kotwica:=PackedVector2Array([p,odl+kornik*3.,koniec])
			impasto(kotwica,5.9,ton("261622",al),ton("733a31",al),ton("ffbe7a",al),j+kolec,1.48)
		blask(bud,158,143,ton("ff8248",tlak))
		var ring:=e(at-1,at+19)
		var roz:=w(at-3,at+6,at+24,at+54)
		var riposta:=PackedVector2Array()
		for n in range(33):
			var x:=n/32.*ring
			riposta.append(tor(j,x,bud,reka)+Vector2(0,43*sin(6*x+j)*sin(PI*x)))
		impasto(riposta,22,ton("391421",roz),ton("a15239",roz),ton("e9b882",roz),j,.72)
		for n in range(6):
			var pp:=riposta[4+n*5]
			var dir:=(riposta[7+n*5]-riposta[1+n*5]).angle()
			var bok:float=1 if n%2 else -1
			olej(3,pp,Vector2(132,112*bok)*ring,dir+bok*(.71+.28*sin(n)),roz,Vector2(.26,.76),wypal(n+4*j))
		popiol(reka,at+17,21,98)
		for n in range(15):
			var wiek:=u(at+9.,at+35+28*r(n+56))
			var pp:=reka+Vector2(183.*r(n+34)-59.,-141.*r(n)+wiek*264.)*wiek
			olej(4,pp,Vector2(21,24),6*wiek+n,sin(wiek*PI))

func swiatla() -> void:
	var base:=A("rekwizyt")
	var o:=[B("glowa"),B("piers"),B("dlon")]
	for j in range(3):
		var at:=h1+j*18
		var p:Vector2=o[j]
		var ang:=f*.052+j*2.094
		var spirala:=A("dlon")+Vector2(62*cos(ang),87*sin(ang))
		var start:=base.lerp(spirala,e(g1+14*j,chwyt+j*4.))
		var q:=e(wyrzut+5*j,at)
		var rys:=tor(j,q,start,p)+Vector2(0,55*sin(q*6.+j+.076*f))*sin(PI*q)
		var a:=w(g1-8+14*j,g1+12+14*j,at+19,at+44)
		var linia:=PackedVector2Array()
		for i in range(31):
			var k:=i/30.
			var u1:=clampf(q-.43*(1.-k),0,1)
			var cur:=tor(j,u1,start,p)
			cur+=Vector2(-46*(1.-k)*(1.-q),sin(k*9.-f*.21+j)*17*(1.-k)+55*sin(u1*6.+j+.076*f)*sin(PI*u1))
			linia.append(cur)
		if not przod:
			blask(rys,231,173,ton("39a997",.53*a))
			var czara:=S+Vector2(133+111*j+56*j*j,-12.+18*sin(j*4.3))
			var czara_al:=w(g1-13+j*9,chwyt+j*8,h3+18,275)
			var pl:=base.lerp(czara,e(g1-9+j*11,chwyt-3+j*8))
			blask(czara,158,44,ton("d7824c",czara_al*.72))
			var skala:=(1.-.115*j)
			var kat:=-.25+.32*j
			var kotlik:=Vector2(106,111)*skala
			blask(pl+Vector2(0,7.),kotlik.x*.74,13.,ton("110e12",czara_al))
			olej(6,pl,kotlik,kat,czara_al,Vector2(.5,.83))
			var odblask:=w(at+11,at+34,250,278)
			var rant:=PackedVector2Array()
			for i in range(13):
				var t:=i/12.
				var pkt:=Vector2(.188+.56*t,.537-.198*t-.087*pow(2.*t-1.,2.))
				rant.append(pl+((pkt-Vector2(.5,.83))*kotlik).rotated(kat))
			var kolor:=ton("ff8c44").lerp(ton("6fc3b0"),odblask)
			pas(rant,2.2,Color(kolor,czara_al*.75),j)
			blask(rant[6],49.,34.,Color(kolor,czara_al*(.38+.48*odblask)),kat-.29)
			var wydech:=w(at+22,at+37,253,278)
			if wydech>.002:
				olej(5,pl+Vector2(-8,-27),Vector2(93.,61.+21*sin(f*.25)),1.24,wydech,Vector2(.74,.58))
				blask(pl,123,128,ton("4fa899",.75*wydech))
			if f<wyrzut+27:
				var tor1:=PackedVector2Array()
				for i in range(29):
					var x:=i/28.*e(g1+19*j,chwyt+8*j)
					tor1.append(pl.lerp(start,x)+Vector2(91*sin(x*5-j),-15.)*sin(x*PI))
				impasto(tor1,58,ton("192c3b",a*.63),ton("308778",a*.84),ton("efbb64",a*.71),j,1.1)
			continue
		impasto(linia,62.,ton("172739",a*.73),ton("286961",a*.89),ton("d2c588",a),j,.73)
		var skr:=linia[24].direction_to(rys).angle()
		var z:=.54+.39*q+.28*puls(at,8)
		_materia(5,rys,Vector2(184,143)*z,skr*.44+sin(f*.24)*.11,a,Vector2(.73,.61),Color.WHITE,j,puls(at,8))
		blask(rys,91,73,ton("efbc63",a*.59))
		var nxt:Vector2=o[(j+1)%3]
		linia.clear()
		for i in range(22):
			var l:=i/21.*e(at,h3+9)
			linia.append(p.lerp(nxt,l)+Vector2((38.+.27*p.distance_to(nxt))*sin(PI*l)*cos(j*1.31),12*sin(j+9*l)))
		var zamkniecie:=w(at,at+6,248,277)
		impasto(linia,18,ton("08242e",zamkniecie),ton("419586",zamkniecie),ton("ddc586",zamkniecie),j,.74)
		# Oddech przeciwnika zamyka się w pustej miedzi.
		for i in range(12):
			var x:=u(at+r(9+i)*8,at+27+33*r(i+39))
			var po:=tor(j,x,p,S+Vector2(133+111*j+56*j*j,-43.+18*sin(j*4.3)))+Vector2(97*sin(i),156*cos(8*x+i))*sin(PI*x)
			olej(1,po,Vector2(94+23*r(i),65),i,.64*sin(x*PI),Vector2(.51,.51),Color(.79,.8,.82),8)
		blask(p,133,141,ton("87ccab",.63*puls(at,5)))

func plyty() -> void:
	var reka:=A("dlon")
	var zrodlo:=S+Vector2(185,0)
	var ziemia:=T+Vector2(-16,0)
	var sygnal:=w(g1-9,chwyt,wyrzut,h1)
	var grzanie:=w(wyrzut-18,h1,h3,266)
	if not przod:
		blask(ziemia,406,228,ton("ed6231",.75*grzanie))
		# Kolejne podmuchy wychylają się ku najbliższej wolnej krawędzi pęknięcia.
		for i in range(9):
			var ang:float=TAU*(i+r(i+85)*.44)/9.
			var at:=h1-9+7.*r(i+60)
			var q:=e(at,h2-2+6*r(i))
			var p:=ziemia+Vector2(152*cos(ang),47*sin(ang))
			var h:float=(211+246*r(122+i))*q
			var pts:=PackedVector2Array()
			for j in range(29):
				var t:=j/28.
				pts.append(p+Vector2(cos(ang)*t*(39+73*q)+47*sin(t*7.+i-f*.156)*t,-h*t))
			var weight:=w(at,h1+7,h2-4,h3+13)
			impasto(pts,111.*q,ton("482333",weight*.73),ton("ac4428",weight*.73),ton("ef943b",weight*.83),i,2.1)
			olej(8,p,Vector2((147.+153.*r(i))*(-1. if i%2 else 1.),h*1.31),.72*cos(ang)+cos(i+f*.08)*.43,w(at,h2,h3+7,270)*.61,Vector2(.51,.89),Color(.88,.76,.74))
			knot(p,-1.44+.56*cos(ang),h*.74,weight*.92)
		return
	knot(reka,.94,87.,sygnal)
	for i in range(23):
		var q:=e(chwyt+i*1.55,wyrzut+i*.64)
		var p:=tor(2,q,reka,zrodlo+Vector2(r(i)*55,13*r(i+6)))
		slad(p,p+Vector2(-8,-32),4.,ton("ffc15b",sin(q*PI)),i)
	for j in range(11):
		var q:=j/10.
		var off:=zrodlo.lerp(ziemia,q)
		var a:=w(wyrzut-27+q*34,h1-12+q*15,253.,286.)
		off.y+=11.*sin(j)+r(j+34)*15.-17.*puls(wyrzut+29*q,6.)
		var pech:=puls(wyrzut+29*q,8.)
		blask(off+Vector2(0,18),101.,12.,ton("140e14",a*.69),-.08)
		_materia(7,off,Vector2((143.+89*r(j))*(1. if j%3 else -1.),64.+42*r(j+2)),.13*sin(j),a,Vector2(.5,.45),wypal(j),j,pech)
	for j in range(3):
		var bruzda:=PackedVector2Array()
		for i in range(48):
			var q:=i/47.*e(wyrzut-18,h1-3)
			var p:=zrodlo.lerp(ziemia,q)+Vector2(0,22*sin(q*8+j)+r(69+i*j)*16)
			bruzda.append(p)
		impasto(bruzda,13-3*j,ton(SLIWKA,grzanie),ton(MOSIADZ,grzanie),ton(MIOD,grzanie),j,1.3)
		var dziura:=bruzda[47]
		knot(dziura,-1.3,61+44*r(j),grzanie*(1.-e(h1-9,h1+7)))
	# Podniesienie gruntu i pęknięcie w locie. Kawałki lądują bokiem po upadku ofiary.
	for i in range(17):
		var t:=u(h1+r(i)*9-6,h3+18*r(67+i))
		var pos:=ziemia+Vector2((r(i)-.49)*(193+357*t),(-142.-186*r(259+i))*4.*t*(1.-t)+23*r(i+16))
		var size_p:float=35+113*pow(r(i+200),1.62)
		var al:=w(h1-18,h1,241.,286.)
		var ang:=t*4.5*sin(5*i)+i*.32
		var lot:=sin(t*PI)
		var ladowanie:=(1.-lot)*(1.-lot)
		blask(Vector2(pos.x,741.+23*r(i+16)),.61*size_p,.098*size_p,ton("170e13",ladowanie*al*.86))
		_materia(7,pos,Vector2(1.11,.86)*size_p,ang,al,Vector2(.5,.51),wypal(i+32),i,lot)
		if i%2:olej(8,pos,Vector2(96,133),ang,al*.6*sin(t*PI))
		blask(pos,68,41,ton("fe9842",.56*sin(t*PI)))
	for j in range(11):
		var p:=ziemia+Vector2(-77+15*j,2.1*j)
		var q:=u(h3-5,h3+34+r(j)*24)
		var ov:=p+Vector2((j-5)*52,-113-166*r(j+81))*q+Vector2(0,211*q*q)
		var rj:=Vector2(104+82*r(j+13),125+129*r(j+20))
		olej(8,ov,rj,j+q*1.9,sin(q*PI)*.71)
		olej(2,ov,rj*.71,j+q*1.9,sin(q*PI)*.28)
	popiol(ziemia,h1,127,344)
	popiol(ziemia,h3,96,189.)
	blask(ziemia,319,173,ton("ffb55e",.82*puls(h3,8)))
	
func skora() -> void:
	var c:=A("piers")
	var power:=w(g1+4,chwyt,h3,275)
	if not przod:
		blask(c,306,416,ton("d06930",power*.49))
		blask(S,313,76,ton("f98332",.67*power))
		for i in range(44):
			var lag:=r(i+247)*117
			var q:=u(g1+lag,wyrzut+82+lag*.45)
			var p:=S+Vector2(-77+156*cos(i*3+q*1.9)-71*q,-(481+104*r(26+i))*q)
			slad(p,p+Vector2(-5+20*sin(i),36*r(i)),1.+4*r(i),ton("ffb85b",sin(PI*q)),i)
		var p0:=c+Vector2(-77,46)
		for j in range(4):
			var pts:=PackedVector2Array()
			for i in range(29):
				var q:=i/28.*e(g1+j*8,chwyt+j*11)
				var p:=p0.lerp(S+Vector2(138,-406+j*82),q)+Vector2(-117*sin(PI*q*2),243*sin(PI*q))
				pts.append(p)
			olej_po_linii(9,pts,119.,w(g1+4,g2,h1-7,h2+3)*.84,true,wypal(j))
		return
	for j in range(3):
		var hit:=h1+18*j
		var tar:=S+Vector2(177,-414.+134*j)
		var q:=e(hit-22,hit)
		var from:=B("dlon")
		for i in range(12):
			var x:=maxf(0,q-r(i)*.07)
			var p:=tor(0,x,from,tar)+Vector2(0,31*sin(i))
			var dl:float=64.+74.*r(89+i)
			olej(3,p,Vector2(-dl,72),.21*sin(i+q),sin(PI*q)*.76,Vector2(.55,.48),Color(1.,.92,.76),7)
		var prop:=tor(0,q,from,tar)
		olej(2,prop,Vector2(-161,114),-1.11+.28*sin(q*3.),w(hit-22,hit-14,hit,hit+5),Vector2(.5,.4),Color(.91,.83,.72),7)
		blask(tar,204,120,ton("ff9237",.86*puls(hit,6)))
		popiol(tar,hit,36,184,-1)
	# Po zdjęciu skóry zostaje pusta przestrzeń. Dolne płaty opóźnia ciężar.
	for row in range(9):
		for col in range(2):
			var idx:=row*2+col
			var y:=row/8.
			var x:=float(col)
			var raised:=e(g1+row*6+col*1.8,chwyt+row*2+col)
			var hit:=h1+18.*floorf(y*2.9)
			var tear:=u(hit,hit+29+r(572+idx)*6.)
			var heal:=e(hit+13,hit+59)
			var folded:=Vector2(-32.+23*x+73.*sin(y*4.39-.3),-54.+y*286.+sin(y*PI*2.)*25.)
			var target:=S+Vector2(76+53*x+134*sin(PI*y)+33*cos(y*8.+f*.066),-491+413*y-22*x+9*sin(idx))
			var p:Vector2=(c+folded).lerp(target,e(chwyt-9+4*y,wyrzut+7*y))
			var end:Vector2=A("dlon").lerp(c,x*.65)
			p=p.lerp(end,heal)+Vector2(-86+121*r(idx),145*y-69)*sin(tear*PI)
			p.y+=9*sin(.12*f+4*y)
			p.x-=41.*puls(hit+4,8)
			var a:=raised*(1.-heal)
			var size_p:float=raised*(74.+29.*x+18.*r(idx+77))*(1.-heal*.52)*(.59+.67*sin(y*PI))
			var ang:float=.22-.67*x+1.6*tear-.99*cos(y*PI)+.27*sin(f*.076+y*5)
			if a<=.006:continue
			var nacisk:=puls(hit+4,8.)
			var rozmiar:=Vector2(.86,1.31)*size_p
			if row>0:blask(p+Vector2(-6.,-16.),.71*size_p,.32*size_p,ton("261321",a*.43),ang)
			_materia(9,p,rozmiar,ang,a,Vector2(.54,.51),wypal(idx),idx,nacisk)
			for j in range(3):
				var pocz:=Vector2(.475-.076*j,.19+.119*j)
				var szczyt:=PackedVector2Array()
				var bl:=puls(hit+1.65*j+2.3*col,7)
				for k in range(7):
					var t:=k/6.
					var od:=pocz+Vector2(.18*t,-.074*t+.03*sin(t*PI))
					szczyt.append(p+((od-Vector2(.54,.51))*rozmiar).rotated(ang))
				pas(szczyt,1.7+.021*size_p,ton("ffd698",a*(.27+.54*bl)),idx+j)
			if not col and idx%4==0:knot(p,-.77,72.,a*.64)
			blask(p,79,67,ton("f58828",.68*puls(hit,8)))
			var q:=u(hit+7,hit+39+16*r(63+idx))
			var obieg:=p.lerp(c,q)+Vector2(79.,-128.+258.*y)*sin(q*PI)
			knot(obieg,(p-c).angle(),64.,sin(PI*q)*.66)
	var last:=w(h2+8,h3+22,256,282)
	blask(c,167,196,ton("ffbd72",.61*last))
	for i in range(29):
		var q:=u(h3+i,h3+44+r(i)*26)
		var dest:=A("dlon")
		var p:=tor(1,q,c+Vector2(15,100),dest)
		plama(p+Vector2.from_angle(i)*30*sin(q*PI),5.,2.,ton("ffec94",sin(q*PI)),q*6.)

# Przemieszczenia wprost w lokalnej powierzchni poszczególnych materiałów.
# Wspólny jest tylko sposób próbkowania. Nity trzymają, płatek się odgina,
# rdzeń płomienia skręca w głąb, a łuski przenoszą nacisk na sąsiadki.
func _materia(motyw:int,p:Vector2,roz:Vector2,kat:float,al:float,pivot:Vector2,tint:Color,zi:int,napor:float) -> void:
	if al<.003 or minf(absf(roz.x),absf(roz.y))<1.:return
	var poziom:=22 if motyw in [2,5] else (14 if motyw==4 else 11)
	var pion:=poziom
	var wierz:=PackedVector2Array()
	var barwy:=PackedColorArray()
	var uv:=PackedVector2Array()
	var wycinek:Rect2=_wycinki[40+motyw]
	var atlas:Texture2D=_paleta[4]
	var pix:=atlas.get_size()
	var impuls:=clampf(napor,0.,1.4)
	var faza:=f*.116+zi*1.061
	var front:=Vector2.from_angle(kat)
	var bok:=Vector2(-front.y,front.x)
	for i in range(poziom+1):
		var x:=float(i)/poziom
		for j in range(pion+1):
			var y:=float(j)/pion
			var orig:=Vector2(x,y)
			var m:=orig
			var jas:=0.
			var cieplo:=0.
			match motyw:
				1:
					var brzuch:=sin(PI*x)*sin(PI*y)
					m.y+=brzuch*.031*impuls
					var wypukle:=x+.57*y-.67-.19*sin(kat*2.+f*.054)
					jas=.22*exp(-82.*wypukle*wypukle)-.085
					cieplo=impuls*brzuch*.37
				2:
					var ruch:=x*(1.-y)
					m.y+=ruch*.092*sin(8.*x+5.*y-f*.19+zi)
					m.x+=ruch*.083*cos(6.*y+3.*x-f*.153)
					var bruzda:=y+.58*x-.78+.045*sin(x*12.+f*.17)
					jas=.16*exp(-91.*bruzda*bruzda)*(.62+.38*sin(faza+x*7.))
					cieplo=impuls*(.13+.14*sin(x*9.+faza))
				4:
					var szypulka:=Vector2(.44,.401)
					var delta:=orig-szypulka
					var plat:=1.-smoothstep(.21,.335,delta.length())
					var strona:=sin(5.*delta.angle()+.8)
					var przyrost:=plat*(.13*sin(faza)+.29*impuls)
					m-=delta*przyrost
					m.y+=plat*.026*strona*impuls
					var dzien:=maxf(0.,cos(delta.angle()+faza*.32))
					jas=plat*(.08*dzien+.13*impuls*strona-.04)
					cieplo=plat*.24*impuls
				5:
					var os:=orig-Vector2(.755,.55)
					var dist:=os.length()
					var wirowanie:=1.-smoothstep(.04,.31,dist)
					m+=os.rotated((.41*sin(faza+dist*18.)+.31*impuls)*wirowanie)-os
					m.y+=sin(12.*x+7.*y+faza)*pow(1.-x,2.)*.069
					m.x+=.053*(1.-x)*cos(8.*y+2.*x+faza)
					jas=.18*cos(dist*23.+faza)*wirowanie
					cieplo=.19*impuls*wirowanie
				7:
					var brzeg:=y-.714+.494*x
					var mokry:=exp(-clampf(brzeg*brzeg*93.,0.,12.))
					var l:=signf(brzeg)*smoothstep(.0,.13,absf(brzeg))
					m.y+=l*impuls*.027
					m.x+=l*impuls*.013
					cieplo=mokry*(.23+impuls*.73)
					jas=clampf(-brzeg*.38,-.16,.11)
				9:
					var smuga:=x+.65*y-.85-.13*sin(faza*.67)
					var bliski:=1.-smoothstep(.03,.16,absf(smuga))
					var fald:=sin(x*14.+y*8.-f*.107+zi)
					m.x+=sin(PI*y)*(.027*fald+.045*impuls)
					m.y-=.036*y*fald*impuls
					jas=bliski*(.24+.17*impuls)-.067+fald*.024
					cieplo=impuls*(.08+.36*bliski)
			var waga:=1.+jas
			var laka:=Color(waga+cieplo,waga+.52*cieplo,waga+.18*cieplo,clampf(al,0.,1.))
			var odcinek:=(m-pivot)*roz
			wierz.append(p+front*odcinek.x+bok*odcinek.y)
			uv.append((wycinek.position+orig*wycinek.size)/pix)
			barwy.append(laka*tint)
	_trasa(wierz,uv,barwy,poziom+1,pion+1,atlas)

func _szew(p:Vector2,roz:Vector2,kat:float,al:float,id:int) -> void:
	if al<=.004:return
	# Ślad od dołu pęknięcia przez lewą odnogę do krawędzi miedzi.
	var uskok:=PackedVector2Array([Vector2(.435,.689),Vector2(.479,.543),Vector2(.517,.508),Vector2(.573,.487),Vector2(.607,.531),Vector2(.655,.409),Vector2(.639,.36),Vector2(.687,.252)])
	for j in range(uskok.size()-1):
		var od:=p+((uskok[j]-Vector2(.5,.5))*roz).rotated(kat)
		var do_p:=p+((uskok[j+1]-Vector2(.5,.5))*roz).rotated(kat)
		var wsp:=al*(.73+.26*cos(f*.24-j*.86+id))
		var rozmiar:=1.+absf(roz.x)*.019
		slad(od,do_p,2.4*rozmiar,ton("f16a23",wsp*.69),id+j)
		slad(od,do_p,rozmiar,ton("ffe393",wsp),id+j)
		if j in [1,3,5]:blask(od,absf(roz.x)*.22,absf(roz.y)*.14,ton("ff872f",wsp*.84),kat)
	for nit in [Vector2(.31,.329),Vector2(.205,.806),Vector2(.162,.576)]:
		var s:Vector2=p+((nit-Vector2(.5,.5))*roz).rotated(kat)
		plama(s,.022*absf(roz.x),1.41,ton("ffd69a",al),kat-.38)

func domaluj() -> void:
	if f < g1-19.0 or f >= 288.0:
		return
	var trafia := int(wariant.get("trafienia",3))>0
	if nr == 1 and trafia and ma_augment("rozzarzone_pekniecie"):
		_rozsypka()
	if nr == 3 and ma_augment("naczynia_na_cudzy_zar"):
		_przelew(clampf(float(wariant.get("oslona_celu",40)),0.0,40.0))
	if nr == 4 and trafia and ma_augment("przeprawa_przez_ogien"):
		_zgliszcza()
	if nr == 5 and trafia and ma_augment("ognisko_domowe"):
		_ognisko()
	if ma_augment("serce_pieca"):
		var ladunek := clampf(float(wariant.get("ladunek",40)),0.0,80.0)
		if ladunek >= 20.0:
			_serce((ladunek-20.0)/60.0)


func _zagiecie(p: Vector2, c1: Vector2, c2: Vector2, koniec: Vector2, n: int, od: float=0.0, do_p: float=1.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(n):
		var q := lerpf(od,do_p,float(i)/(n-1))
		pts.append(p.bezier_interpolate(c1,c2,koniec,q))
	return pts


## Farba zawija się na obracającym się okruchu. Spód pozostaje zimny,
## cienka krawędź przepuszcza światło, ziarno powierzchni ma własne UV.
func _skorupa(indeks: int, p: Vector2, wymiar: Vector2, kat: float, zar: float, alfa: float, barwa: Color, kod: int) -> void:
	if alfa < 0.008 or absf(wymiar.x) < 1.0 or absf(wymiar.y) < 1.0:
		return
	var zrodlo: Texture2D = _paleta[4]
	var ramka: Rect2 = _wycinki[40+indeks]
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var kolory := PackedColorArray()
	var n := 12 if absf(wymiar.x)>104.0 else 7
	var faza := 0.13*f+kod
	var k := Vector2.from_angle(kat)
	var m := -k.orthogonal()
	var grzbiet := 0.48+0.18*sin(faza*0.68+0.7)
	for i in range(n):
		var v := float(i)/(n-1)
		var dy := v-0.5
		for j in range(n):
			var x := float(j)/(n-1)
			var dx := x-0.5
			var wypukle := 1.0-4.0*dx*dx
			var odchyl := 0.085*sin(5.3*v+kod)+0.038*sin(faza+7.0*x)
			var zlam := dy+odchyl*wypukle+0.14*dx*dx*sin(faza*0.33)
			var falda := dx*(1.0+0.21*dy*cos(0.7*kod))
			var blik := 1.0-smoothstep(0.0,0.22,absf(x-0.15*sin(4.0*v+kod)-grzbiet))
			var b := 0.74+0.23*(1.0-v)+0.18*wypukle+0.12*blik
			var plomien := (0.32+0.68*blik)*zar
			var c := Color(b+0.78*plomien,b+0.23*plomien,b-0.22*plomien)
			xy.append(p+k*(falda*wymiar.x)+m*(zlam*wymiar.y))
			uv.append((ramka.position+Vector2(x,v)*ramka.size)/zrodlo.get_size())
			kolory.append(Color(barwa*c,alfa))
	_trasa(xy,uv,kolory,n,n,zrodlo)


## Rozżarzone pęknięcie. Trzy szwy pancerza rozrywają się w tych samych
## miejscach, co w piec(). Nawet po uskoku źródła odłamek ma dotrzeć
## do drugiej sylwetki. Strużka, odprysk i dogasanie mają osobne czasy.
func _rozsypka() -> void:
	if f<h1-5.0:
		return
	var obok := sasiedzi(false)
	var szew := B("piers").lerp(B("dlon"),0.43)+Vector2(-38,72)
	for b in range(obok.size()):
		var nogi := obok[b]
		var strona := signf(nogi.x-T.x)
		if is_zero_approx(strona):
			strona = -1.0 if b%2 else 1.0
		for j in range(3):
			var moment := h1 if j==0 else (h2 if j==1 else h3)
			var pek := szew+Vector2(23*cos(PI*j),-77+j*84)
			var ramie := nogi+Vector2(-strona*(21.0+22.0*sin(2.4*j)),-286+59*j)
			var czas := 12.0+minf(6.0,pek.distance_to(ramie)*0.011)
			var przyjecie := moment+czas
			var klucz := 810+137*b+47*j
			if f<moment-5.0 or f>przyjecie+55.0:
				continue
			var nawrot := puls(przyjecie+1.5,5.1)
			if not przod:
				blask(ramie,146,209,ton("f85522",0.75*nawrot),-strona*0.26)
				blask(nogi,160,40,ton("fc6b28",0.61*w(przyjecie-5,przyjecie+8,przyjecie+20,przyjecie+48)))
			else:
				var odlam := w(moment-4,moment+1,moment+3,moment+14)
				blask(pek,72,48,ton("fff0b0",odlam*0.9))
				blask(ramie,78,59,ton("ffbe6e",0.58*nawrot))
				olej(8,ramie,Vector2(127*strona,158),0.42*strona,0.57*w(przyjecie-3,przyjecie+4,przyjecie+9,przyjecie+30),Vector2(.54,.68),ton("da8172"))
				var podpal := w(przyjecie-2,przyjecie+4,przyjecie+9,przyjecie+31)
				if podpal>0.005:
					# Rdzeń przebija ciemną sadzę także na sylwetce za polem celu.
					var p := ramie+Vector2(-7*strona,6)
					var z := p+Vector2(strona*19,-34-podpal*38)
					var jezyk := _zagiecie(p,p+Vector2(strona*52,-20),z-Vector2(strona*32,-24),z,15)
					olej(2,p,Vector2(strona*67,88),-0.64*strona,podpal*0.9,Vector2(.27,.75),ton("ffe2aa"))
					impasto(jezyk,12.0,ton("7b241f",podpal),ton("f86d24",podpal),ton("fff0b2",podpal),klucz,0.48)
			for k in range(11):
				if (k%3!=1)!=przod:
					continue
				var kod := klucz+k*19
				var lot := u(moment+r(kod)*3.1,przyjecie+5.0*r(kod+3))
				if lot<0.001:
					continue
				var spadek := u(przyjecie+5.0*r(kod+3),przyjecie+29+17*r(kod+63))
				if spadek>0.999:
					continue
				var do_kogo := ramie+Vector2(71*(r(kod+5)-0.5),99*(r(kod+12)-0.5))
				var iskra := pek+Vector2(14*strona,18*sin(k+3.1*j))
				var unies := 54+117*r(kod+44)+15*j
				var gora := iskra.lerp(do_kogo,0.23)+Vector2(19*strona,-unies)
				var skos := iskra.lerp(do_kogo,0.79)+Vector2(11*strona,-0.79*unies)
				var po := iskra.bezier_interpolate(gora,skos,do_kogo,lot)
				var odb := Vector2(strona*(r(kod+495)-0.49)*178,-38-65*r(kod+1))
				var dol := nogi.y+17*r(kod+97)
				po += odb*spadek+Vector2(0,(dol-do_kogo.y-odb.y)*spadek*spadek)
				var wielkosc := (48.0 if k==0 else 5.0+23.0*pow(r(kod+4),2.1))*(1.0-0.64*spadek)
				var mocny := smoothstep(0.0,0.14,lot)*(1.0-smoothstep(0.54,1.0,spadek))
				if spadek<0.001 and k%3==0:
					var pts := _zagiecie(iskra,gora,skos,do_kogo,15,maxf(0.0,lot-0.43),lot)
					impasto(pts,wielkosc*0.49,ton("6a1816",mocny*0.82),ton("ec541c",mocny*0.94),ton("ffdc86",mocny),kod,1.32)
				var wirowanie := kod+lot*(2.5+3.4*r(kod+14))+spadek*6.0
				if wielkosc>=13.0:
					_skorupa(7,po,Vector2(1.37,0.99)*wielkosc,wirowanie,1.4-spadek,mocny,ton("ffb580"),kod)
				else:
					plama(po,wielkosc,0.37*wielkosc,ton("ec5321",mocny),wirowanie)
				blask(po,1.44*wielkosc,1.13*wielkosc,ton("fe8c29",mocny*0.47))
				plama(po,wielkosc*0.49,wielkosc*0.14,ton("ffdf8a",mocny),wirowanie)


## Naczynia na cudzy żar. Najpierw pęka szary płat pod dłonią wroga,
## potem ciąg zasysa metal przez trzy wylewy, aż zastygnie na przedramieniu.
func _przelew(ile: float) -> void:
	if ile<=0.0 or f<g2-4 or f>h3+37:
		return
	var cisnienie := 0.26+0.74*sqrt(ile/40.0)
	var styk := B("piers").lerp(B("dlon"),0.61)
	var bark := A("dlon").lerp(A("piers"),0.32)
	var ciecz := ton("d1cec6")
	var ssanie := w(g2-4,chwyt,wyrzut-3,h1-3)
	var zwrot := w(h1-15,h1-1,h2+2,h3+35)
	var lampe := puls(h1-3,6.2)
	if przod:
		for i in range(4):
			var zeslizg := e(chwyt-9+i*4,wyrzut+8+i*3)
			var blacha := styk+Vector2(31*cos(i*2.7),39*i-47)+Vector2(-132,-22+71*sin(i))*zeslizg
			var grubosc := Vector2(114+23*sin(4*i),88)*(1.0-0.83*zeslizg)
			_skorupa(1,blacha,grubosc,-0.84+0.31*i-1.6*zeslizg,0.0,ssanie*(1.0-zeslizg)*0.92,ton("838c97"),105+i)
		blask(styk,145,112,ton("d8d6bf",ssanie*0.69))
		blask(bark,160,99,ton("efc997",0.54*zwrot+lampe*0.51))
		_skorupa(1,bark,Vector2(126,103)*(0.71+0.29*cisnienie),-0.58+0.11*sin(f*0.13),lampe,zwrot*0.95,ton("cbc4b5"),376)
	for j in range(3):
		# Ta sama pozycja i pochylenie wylewu co w swiatla().
		var czara := S+Vector2(133+111*j+56*j*j,-12+18*sin(j*4.3))
		var krag := A("rekwizyt").lerp(czara,e(g1-9+j*11,chwyt-3+j*8))
		var wylew := krag+Vector2(-12,-47).rotated(-0.25+0.32*j)*(1.0-0.115*j)
		var czas := h1-19.0-4.0*j
		var gore := puls(czas+3,8.0)*cisnienie
		if not przod:
			blask(wylew,143,127,ton("dedbd5",gore*0.77))
			blask(krag,176,27,ton("f5ac79",gore*0.89))
			continue
		var z := styk+Vector2(13*sin(j),j*27-19)
		var l := z.lerp(wylew,0.19)+Vector2(-22,114+38*j+14*sin(f*0.12+j))
		var s := z.lerp(wylew,0.78)+Vector2(64,-236+54*j+19*sin(f*0.12+j*4.2))
		var lot := e(chwyt-12+j*4,czas)
		var ogon := e(wyrzut-10+j*3,czas+15)
		var sila := sin((lot-ogon)*PI*0.69)*cisnienie
		if sila>0.002:
			var pts := _zagiecie(z,l,s,wylew,36,ogon,lot)
			_cyna(pts,39+17*j,sila,j+9)
			var ciec := pts[pts.size()-1]
			blask(ciec,86,74,ton("c3d0d6",sila*0.72))
			for k in range(4):
				var t := fmod(k*0.762+f*0.026,1.0)
				var p := z.bezier_interpolate(l,s,wylew,lerpf(ogon,lot,t))
				var kier := p.direction_to(z.bezier_interpolate(l,s,wylew,lerpf(ogon,lot,t+0.018)))
				var odl := 22.0*sin(PI*t)*sin(k*5.1+f*0.13+j)
				var a := sila*sin(PI*t)
				var kropla := p+kier.orthogonal()*odl
				var roz := 7.3+6.6*r(143*j+26*k)
				plama(kropla,roz,roz*0.36,ton("9ba5a9",a),kier.angle())
				plama(kropla-kier*2,roz*0.79,roz*0.17,ton("ffedce",a*0.87),kier.angle())
		var nalew := e(czas-3,h1-3+j)
		var zanik := e(czas+9,h1+8+j*4)
		var odbicie := w(czas-4,czas+2,h1-2,h1+14)*cisnienie
		if odbicie>0.002:
			var wzlot := wylew+Vector2(-65-43*j,-116)
			var zakret := bark+Vector2(-60+j*103,132-34*j)
			var strumien := _zagiecie(wylew,wzlot,zakret,bark,31,zanik,nalew)
			if nalew-zanik>0.005:
				_cyna(strumien,36-6*j,odbicie,j+1)
			olej(8,wylew+Vector2(6,-32*nalew),Vector2(77,82),0.38*j,odbicie*0.78,Vector2(.5,.53),ciecz)
			plama(wylew,29,6,ton("fff3db",odbicie),-0.48+0.32*j)


## Przelew ma ciepły spód od miedzianego naczynia i chłodne sklepienie.
## Grzbiet i zmarszczki kurczą się przy zwijaniu do samego rantu.
func _cyna(pts: PackedVector2Array, szer: float, sila: float, kod: int) -> void:
	var n := pts.size()
	var metal: Texture2D = _pigmenty[kod%4]
	var xy := PackedVector2Array()
	var uv := PackedVector2Array()
	var farby := PackedColorArray()
	var pol := minf(0.5*szer,0.26*pts[0].distance_to(pts[n-1]))
	if pol<0.5:
		return
	for i in range(n):
		var q := float(i)/(n-1)
		var os := pts[maxi(0,i-3)].direction_to(pts[mini(n-1,i+3)]).orthogonal()
		var zywica := 0.6+0.19*sin(q*PI)+0.14*sin(16*q-f*0.19+kod)
		var fala := (0.12+0.88*sin(PI*q))*zywica
		for j in range(8):
			var v := j/7.0
			var pasmo := 0.37+0.13*sin(9.0*q-f*0.09+0.72*kod)
			var garb := 1.0-smoothstep(0,0.25,absf(v-pasmo))
			var brzeg := 1.0-smoothstep(0,0.15,absf(v-0.83))
			var c := ton("353347").lerp(ton("878f94"),v).lerp(ton("e8dac7"),garb)
			xy.append(pts[i]+os*((1.0-2.0*v)*pol*fala))
			uv.append(Vector2(q,v))
			farby.append(Color(c.lerp(ton("ecc19b"),brzeg*0.62),sila*0.9))
	_trasa(xy,uv,farby,n,8,metal)


## Przeprawa przez ogień. Węgiel spod każdej z pięt jest wypychany
## na zewnątrz. Po ciężkim osiadaniu szczeliną dwukrotnie przechodzi żar.
func _zgliszcza() -> void:
	if f<h2-8.0:
		return
	var zgniecenie := puls(h3+2.0,5.2)
	var cieplo := 0.39+0.54*zgniecenie+0.44*puls(h3+23.0,7.8)+0.32*puls(h3+45.0,9.0)
	var ziemia := w(h2-8,h3,266,287)
	if not przod:
		blask(T,421,117,ton("ae2018",ziemia*0.83))
		blask(T-Vector2(7,28),239,156,ton("ec310f",ziemia*cieplo))
		for k in range(5):
			var sygnal := w(h3-7+2*k,h3+9+2*k,252+5*k,286)
			var p := T+Vector2(-198+98*k+14*sin(k),32+7*cos(k*4))
			var cien := _zagiecie(p,p+Vector2(27,4),p+Vector2(84,3),p+Vector2(132,5),13)
			impasto(cien,8+14*r(81+k),ton("401429",sygnal*0.72),ton("a92d18",cieplo*sygnal),ton("dd5e34",sygnal*cieplo),611+k,0.84)
	for k in range(2):
		var bok := -1.0 if k==1 else 1.0
		var but := B("stopa" if k==1 else "tyl")
		var dol := Vector2(lerpf(T.x,but.x,0.86),T.y+7*k)
		var odcisk := w(h3-3+k*2,h3+5+k,268,287)
		if przod:
			var zar := minf(1.0,cieplo*odcisk)
			blask(dol,133,61,ton("ff3d1f",zar))
			blask(but,70,53,ton("fd5625",zar*0.91))
			for j in range(4):
				var z := dol+Vector2((j*23-36)*bok,6+11*r(231+j+22*k))
				var zaplon := h3-1+3*j+6*k
				var powrot := e(zaplon,zaplon+16)
				var p := z+Vector2(23*bok+19*sin(f*0.13+j),-95-69*r(72*j+61*k))*powrot
				var plomien := w(zaplon,zaplon+10,256+4*k+2*j,285)*cieplo
				if plomien<0.003:
					continue
				var pts := _zagiecie(z,z+Vector2(42*bok,-27)*powrot,p+Vector2(-42*bok,48)*powrot,p,16)
				olej_po_linii(8,pts,(38+19*r(61+j*18))*bok,0.62*plomien,false,ton("ee9c86"))
				olej(2,z,Vector2(69*bok,63+34*sin(0.13*f+j)),-bok*0.78,plomien*0.8,Vector2(.23,.74),ton("ffd99c"))
		for j in range(13):
			if (j%3!=0)!=przod:
				continue
			var kod := 881+j*43+k*3
			var miejsce := dol+Vector2((j-4)*15*bok,26*(r(kod+8)-0.25)+(9 if przod else -17))
			var opad := u(h3-2+r(kod)*6,h3+15+r(kod+18)*13)
			var rozbieg := 4*opad*(1-opad)
			var po := miejsce+Vector2(bok*87*opad*r(kod+2),-(16+69*r(31+kod))*rozbieg)
			var rozmiar := 26+55*pow(r(kod+13),1.6)
			var tlen := cieplo*(0.39+0.96*r(67+kod))
			var al := w(h3-7+3*r(kod+44),h3+5,257+15*r(kod+12),286)
			var wychyl := 0.3*sin(6.7*j+k)+bok*rozbieg*1.83
			_skorupa(7,po,Vector2(bok*rozmiar*1.52,rozmiar*(0.63+0.66*rozbieg)),wychyl,tlen,al,ton("eb9d85"),kod)
			var szew := po+Vector2(-2,3).rotated(wychyl)
			blask(szew,rozmiar*0.84,14,ton("e02b0d",al*tlen*0.57),wychyl)
			var strona := Vector2.from_angle(wychyl-0.37)*rozmiar
			var krawedz := _zagiecie(szew-strona*.43,szew+strona.orthogonal()*.11,szew-strona.orthogonal()*.08,szew+strona*.27,9)
			impasto(krawedz,4.7+4.4*tlen,ton("882d24",al),ton("e74911",al*tlen),ton("ffde86",al*tlen*1.36),kod,0.8)
			plama(szew,rozmiar*0.19,1.9+1.6*tlen,ton("ffc267",al*tlen),wychyl-0.44)


## Ognisko domowe. Płat przyjętego ciosu zawraca tuż nad ziemią,
## ociera się o bok sojusznika i miękko dogasa od dołu do ramion.
func _ognisko() -> void:
	if f<h1-9:
		return
	var dom := sasiedzi(true)
	for i in range(dom.size()):
		var pod := dom[i]
		var strona := signf(pod.x-S.x)
		if is_zero_approx(strona):
			strona = -1.0
		var bok := pod+Vector2(-19*strona,-235)
		var odbicie := w(h1+9,h2+15,256,286)
		if not przod:
			blask(pod,181,38,ton("d77034",odbicie*0.61))
			blask(bok,155,232,ton("e68432",odbicie*0.49))
		for j in range(3):
			var chwila := h1 if j==0 else (h2 if j==1 else h3)
			var zmiana := chwila+22+3*i
			var postep := e(chwila-4,zmiana)
			var luk := e(chwila+10,zmiana+17)
			var cel := bok+Vector2(strona*(66+24*sin(4.7*j)),88-47*j)
			var krawedz := A("piers").lerp(A("dlon"),0.54)+Vector2(2,22+26*j)
			var lewy := S+Vector2(114*strona,27+19*j)
			var prawy := pod+Vector2(-137*strona,-68+15*j)
			var dawka := w(chwila-6,chwila+6,zmiana,zmiana+17)
			if not przod:
				if postep-luk>0.005:
					var pts := _zagiecie(krawedz,lewy,prawy,cel,32,luk,postep)
					impasto(pts,48-7*j,ton("642633",dawka*0.79),ton("c3632d",dawka),ton("ffcf76",dawka),91+3*j+i,0.93)
					var koniec := pts[31]
					var kat := pts[23].direction_to(koniec).angle()
					olej(2,koniec,Vector2(136,101),kat+0.65,dawka,Vector2(.72,.36),ton("ffe098"))
					blask(koniec,112,91,ton("ffa249",0.56*dawka))
					for a in range(3):
						var po := pts[7+8*a]+Vector2(11*sin(a+j),22*cos(0.13*f+a+j))
						olej(9,po,Vector2(58*strona,64),kat+0.53*a,0.74*dawka,Vector2(.5,.53),ton("edb589"))
				continue
			var tulenie := w(zmiana-5,zmiana+8,zmiana+19,zmiana+44)
			if tulenie<0.005:
				continue
			var powrot := e(zmiana-4,zmiana+24)
			var zwoj := _zagiecie(cel,cel+Vector2(strona*36,-55),bok+Vector2(42*strona,-87+34*j),bok+Vector2(-strona*(60-j*20),-28+j*24),26,0.0,powrot)
			impasto(zwoj,21+9*j,ton("9b3720",0.43*tulenie),ton("da803d",0.65*tulenie),ton("ffe39f",tulenie),23+j*7+i,0.74)
			var szczyt := zwoj[25]
			blask(szczyt,86,79,ton("ffa04a",0.28*tulenie))
			blask(bok,81,94,ton("ffc57f",0.19*puls(zmiana+12,9.7)))
			_skorupa(9,szczyt,Vector2(89*strona,91),0.8*strona*powrot,tulenie,tulenie*0.82,ton("ffa060"),31+i*4+j)
			for a in range(8):
				var kod := 215+j*17+i*31+a*47
				var q := u(zmiana-5+11*r(kod),zmiana+19+r(kod+1)*25)
				var p := cel.lerp(bok,q)+Vector2((49+71*r(kod+3))*sin(4.2*q+a),-91*q)
				var rot := q*4.1+sin(a)
				plama(p,6+7*r(kod+11),2.6,ton("ffca6a",sin(PI*q)*tulenie),rot)


## Serce pieca. Dwutakt rozżarza żyły w czarnej spieczonej skorupie.
## Gdy minie trzeci kontakt, żar opuszcza nawet obronny czar właścicielki
## i dopala środek celu. Ładunek steruje średnicą, zasięgiem i masą odprysków.
func _serce(sila: float) -> void:
	var start := h3+1.0
	var kres := minf(h3+20.0,244.0)
	var lot := e(start,kres)
	var oddech := puls(g1,5)+puls(g2,6)+puls(chwyt,7)+puls(wyrzut,5)
	var rytm := puls(h1,4.7)+puls(h2,3.8)+puls(h3,4.2)
	var uderzenie := puls(kres+0.5,5.4)
	var zar := w(g1-16,chwyt,kres-2,kres+18)
	var gram := 0.68+0.66*sila
	var tonacja := clampf(0.47+0.29*sila+0.21*oddech+0.32*rytm,0.14,1.0)
	var mostek := A("piers")+Vector2(6*d,9)
	var serce := mostek.lerp(A("dlon"),0.17+0.65*e(h2,h3+3))
	var koniec := B("piers").lerp(B("brzuch"),0.16)
	var l := serce.lerp(koniec,0.24)+Vector2(0,-153-63*sila)
	var s := serce.lerp(koniec,0.72)+Vector2(0,-17+43*nr)
	var zrodlo := serce.bezier_interpolate(l,s,koniec,lot)
	var powieksz := 1.0+0.17*oddech+0.25*rytm+0.79*uderzenie-0.26*puls(kres-4,2.7)
	var rzut := powieksz*gram*(0.47+0.51*e(g1,wyrzut))
	var popal := w(kres-3,kres+3,kres+25,286)
	if not przod:
		blask(S,188*gram,54,ton("d42a0d",zar*(1.0-lot)*0.45))
		blask(zrodlo,214*rzut,167*rzut,ton("de2d18",zar*tonacja*0.63))
		blask(koniec,261*gram,293*gram,ton("ec170b",(0.35*popal+0.31*uderzenie)*gram))
		blask(T,304*gram,69,ton("e33118",popal*0.58))
	elif zar>0.003:
		# Nierówne spięcie dwóch połówek, od żużla po rozpalony rdzeń.
		var skurcz := oddech+rytm+0.22*sin(f*0.22)
		blask(zrodlo,87*rzut,77*rzut,ton("df3212",zar*tonacja*0.41))
		for j in range(2):
			var strona := 1.0 if j==1 else -1.0
			var po := zrodlo+Vector2(strona*(14-4*skurcz),j*6-7)*rzut
			var kat := 0.21+strona*0.89+0.07*skurcz
			var wymiar := Vector2(strona*(74-9*skurcz),97+9*skurcz)*rzut
			_skorupa(7,po,wymiar,kat,tonacja*1.65,zar,ton("ffab72"),81+j)
			var komora := po+Vector2(-strona*4,-5)*rzut
			_skorupa(2,komora,wymiar*Vector2(.73,.81),-strona*0.57,tonacja*1.24,zar*0.87,ton("ffb150"),34+j)
		for i in range(4):
			var os := -1.0 if i%2 else 1.0
			var p := zrodlo+Vector2(0,24)*rzut
			var z := zrodlo+Vector2(12*os,-11)*rzut
			var kanal := _zagiecie(p,p+Vector2(os*12,-21)*rzut,z+Vector2(os*(27+6*i),36)*rzut,z+Vector2(12*sin(i*2.7+f*.13),-23-4*i)*rzut,18)
			impasto(kanal,(6.4+i)*rzut,ton("481222",zar),ton("ec4a19",zar),ton("fff1a7",zar*tonacja),41+i,1.19)
		blask(zrodlo,24*rzut,35*rzut,ton("ffae46",zar*tonacja*0.44))
		var krew := _zagiecie(zrodlo+Vector2(-11,-28)*rzut,zrodlo+Vector2(28,1)*rzut,zrodlo+Vector2(-11,-15)*rzut,zrodlo+Vector2(0,23)*rzut,16)
		impasto(krew,9.4*rzut,ton("7c1212",zar),ton("ff7722",zar),ton("fff9d1",zar),247,1.07)
	if f>start and f<kres+16:
		var ogon := e(start+8,kres+16)
		if lot-ogon>0.01:
			var bieg := _zagiecie(serce,l,s,koniec,37,ogon,lot)
			var a := w(start,start+4,kres,kres+13)
			if przod:
				impasto(bieg,57*gram,ton("7c101d",a),ton("f32b0d",a),ton("ffa833",a),354,1.38)
				olej_po_linii(2,bieg,89*gram,0.89*a,true,ton("ff7137"))
			else:
				olej_po_linii(8,bieg,162*gram,0.83*a,true,ton("cb6865"))
	if f<kres-3 or f>286:
		return
	# Ujścia omijają twarz. Gorąca materia wraca na ziemię po różnych
	# łukach, chłodniejsza sadza zatrzymuje się tuż za ramionami.
	var ile := 11+roundi(10*sila)
	for i in range(ile):
		if (i%3==1)!=przod:
			continue
		var kod := 1628+41*i
		var t := u(kres-3+4*r(kod),kres+24+24*r(kod+37))
		if t<=0.0 or t>=1.0:
			continue
		var strona := 1.0 if i%2 else -1.0
		var skok: float = 1.0-pow(1.0-t,3.2)
		var brzeg := koniec+Vector2(strona*(89+175*r(kod+21)),-218+397*r(kod+15))*skok*gram
		brzeg.y += int(przod)*260.0*t*t
		brzeg.y = minf(brzeg.y,T.y+12.0)
		var wiatr := Vector2(-33*strona,57*cos(5.2*t+3.1*i))
		var krzywa := _zagiecie(koniec,koniec.lerp(brzeg,0.36)-wiatr,koniec.lerp(brzeg,0.68)+wiatr,brzeg,25,smoothstep(0.19,1,t),1.0)
		var a := (1.0-smoothstep(0.31,1.0,t))*smoothstep(0.0,0.18,t)*popal
		var wymiar := (52+57*r(kod+11))*gram
		var kat := (brzeg-koniec).angle()+0.64
		if not przod:
			olej(8,brzeg,Vector2(wymiar*2.1,wymiar*1.72),kat,0.82*a,Vector2(.41,.64),ton("da8687"))
			olej_po_linii(2,krzywa,wymiar*0.89,0.92*a,true,ton("ffbc7d"))
		else:
			impasto(krzywa,wymiar*0.16,ton("701422",a),ton("bf3514",a),ton("ffdf73",a),kod,0.83)
			blask(brzeg,wymiar*0.66,wymiar*0.53,ton("ff4a18",a*0.51))
			_skorupa(7,brzeg,Vector2(wymiar*0.62,wymiar*0.54),kat+t*7,1.2-t,a,ton("ffcd94"),kod)
	if przod:
		blask(koniec,135*gram,112*gram,ton("ff430f",0.19*uderzenie+popal*0.14))
		blask(koniec,47*gram,31*gram,ton("ffc661",0.24*uderzenie))
		popiol(koniec,kres,roundi(26+31*sila),198*gram,d)
