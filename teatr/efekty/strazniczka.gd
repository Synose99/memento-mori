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
	olej(2,p,Vector2(roz*(.94+.08*cos(f*.27)),roz),skos,al,Vector2(.23,.74))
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
			olej(1,p,plate*(.72+.35*r(765+k)),skos,alpha,Vector2(.5,.5),wypal(k))
			var zer:=w(at-2,at+11,h3,h3+20)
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
		olej(4,bud,Vector2(84.,91.)*(al+.41*tlak),-.41+.44*j,al)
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
			olej(6,pl,Vector2(106,111)*(1.-.115*j),-.25+.32*j,czara_al,Vector2(.5,.83))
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
		olej(5,rys,Vector2(184,143)*z,skr*.44+sin(f*.24)*.11,a,Vector2(.73,.61))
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
		olej(7,off,Vector2((143.+89*r(j))*(1. if j%3 else -1.),64.+42*r(j+2)),.13*sin(j),a,Vector2(.5,.45),wypal(j))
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
		olej(7,pos,Vector2(1.11,.86)*size_p,ang,al,Vector2(.5,.51),wypal(i+32))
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
			olej(9,p,Vector2(.86,1.31)*size_p,ang,a,Vector2(.54,.51),wypal(idx))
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
