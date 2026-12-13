extends "res://teatr/efekty/pedzel.gd"
## Bartnik • złota farba ma ciężar. Cienkie włókna kleju ciągną się wolniej od dłoni.
const C="311d24"
const O="b06328"
const J="ffdc90"
const M="71472e"

func maluj() -> void:
	if f<g1-26.:return
	match nr:
		1: wywiad()
		2: zasklep()
		3: spadz()
		4: dymnica()
		5: dlug()

# Barwa zależy od płaszczyzny cięcia wosku.
func kora(i:int) -> Color:
	var a:=.68+.31*r(i+415)
	return Color(a,a*(.85+.14*r(i+8)),a*(.73+.26*r(i+915)))

func sachar(p:Vector2,v:Vector2,radius:float,al:float,zi:int) -> void:
	if al<.001 or radius<.2:return
	var dlu:=v.length()*.065+radius
	var ang:=v.angle()
	plama(p,dlu,radius,ton(C,al*.8),ang)
	plama(p+v.normalized()*.06*dlu,dlu*.96,radius*.81,ton("d78c37",al),ang)
	plama(p+Vector2(-.26,-.37)*radius,dlu*.57,radius*.25,ton("ffde89",al*.87),ang+.21)
	if zi%6==0 and radius>4.0:
		olej(4,p,Vector2(3.2*radius,3.8*dlu),ang-PI*.5,al,Vector2(.5,.71))

func rozprysk(p:Vector2,kiedy:float,n:int,zasieg:float,kier:float=1.) -> void:
	if f<kiedy or f>kiedy+68.:return
	for i in range(n):
		var q:=u(kiedy+5.*r(i+32),kiedy+21.+42.*r(i+161))
		var v:=Vector2((r(i+54)-.39)*1.48*kier,-.36-r(i+98)*.88)*zasieg
		var m:=p+v*q+Vector2(0,zasieg*1.35*q*q)
		m.y=minf(m.y,740.+25*r(i+57))
		var vel:=v+Vector2(0,zasieg*2.7*q)
		sachar(m,vel,.6+3.76*r(i+174),sin(PI*q),i)

func pszczola(p:Vector2,vel:Vector2,s:float,i:int,a:float) -> void:
	if a<.002:return
	var k:=vel.angle()
	var bok:=1.
	if vel.x<0:
		bok=-1.
		k+=PI
	var lot:=sin(f*1.43+i*7.)
	if s>6.:
		var dl:=Vector2(2.6*bok,2.1+.4*lot)*s
		olej(1,p,dl,k+.26*bok,a,Vector2(.5,.55),Color(.89,.84,.83))
		var punkt:=p+(Vector2(.07*bok,-.12)*s).rotated(k)
		var kat:=k+bok*(.71+.45*lot)
		var koncowka:=punkt-Vector2.from_angle(kat)*bok*s*(1.07+.19*lot)
		var grzbiet:=(koncowka-punkt).orthogonal()*.13*bok
		var skrzydlo:=PackedVector2Array([punkt,punkt.lerp(koncowka,.28)+grzbiet*.4,punkt.lerp(koncowka,.66)+grzbiet,koncowka])
		impasto(skrzydlo,s*.35,ton("8c7977",a*.23),ton("dcc6b1",a*.48),ton("fff2cb",a*.77),i,.84)
		slad(punkt+grzbiet*.26,koncowka,.055*s,ton("fff3cc",a*.66),i)
		var odblysk:=p+Vector2(.545*bok,-.13).rotated(k)*s
		plama(odblysk,s*.104,s*.09,ton("e5d7af",a*(.74+.21*lot)),k)
		if s>13.:
			slad(punkt,koncowka+grzbiet*1.6,s*.11,ton("f4dbae",a*.36*(1.-absf(lot))),i+2)
			var pytek:=p+Vector2(-.19*bok,.41).rotated(k)*s
			plama(pytek,.16*s,.091*s,ton("f7ad43",.73*a),k-.69*bok)
	else:
		plama(p,s,s*.49,ton("271b19",a),k)
		plama(p-vel.normalized()*.17*s,s*.28,s*.47,ton("df9a41",a),k)
		slad(p,p+Vector2(-bok*(.3+lot),-1.42)*s,s*.41,ton("ead4a6",a*.86),i)

func wywiad() -> void:
	var reka:=A("dlon")
	var barc:=A("piers")+Vector2(-84,-27)
	var start:=w(g1-16,g2,wyrzut-3,h1+9)
	if not przod:
		blask(barc,201,218,ton("d2862d",.46*start))
		var cien:=T+Vector2(-56,0)
		blask(cien,279,52,ton("eda95b",.48*w(wyrzut,h1,h3,266)))
		# Trop roju po skosie zagina źdźbła i pył w kierunku natarcia.
		for i in range(13):
			var q:float=i/12.
			var at:=wyrzut-30+52.*q
			var xi:=S.lerp(T,q)+Vector2(34.,-1.-13*r(i+92))
			var ruch:=w(at-16,at+16,h3+1,258)
			var si:=67+69*r(i+18)
			olej(7,xi,Vector2(si*1.4,si*.82),.83*ruch,ruch*.7,Vector2(.21,.93),Color(.67,.54,.36),1)
	else:
		blask(reka,113,102,ton("e2ad4d",.58*start))
		olej(4,reka+Vector2(2,-1),Vector2(32.,43.+13.*sin(f*.097))*start,-.16,start,Vector2(.51,.21))
	for i in range(56):
		if (i%2==0)!=przod:continue
		var q:=u(g1-22+41*r(47+i),chwyt+51*r(i+177))
		var a:=TAU*r(i+88)+q*8.
		var p:=barc.lerp(reka,q)+Vector2(57*cos(a),49*sin(a)-sin(q*PI)*(148.+96*r(80+i)))
		pszczola(p,Vector2(.72-.9*sin(a),.77*cos(a)),3.6+7.82*r(i+234),i,sin(PI*q))
	var cele:=[B("dlon"),B("piers")+Vector2(-29,0),B("glowa")]
	for j in range(3):
		var koniec:Vector2=cele[j]
		var at:=h1+j*18.
		var start_f:=wyrzut-19.+j*9.
		var kr:=u(start_f,at-8.)
		var lot:=tor(j,kr,reka,koniec)+Vector2(19*sin(kr*9.),-85*j*sin(PI*kr))
		if przod:
			var widok:=w(start_f-17,start_f+2,at-8,at+3)
			blask(lot,83,56,ton(J,.48*widok))
			pszczola(lot,Vector2(.86,kr*2-1.2),18.+7.*sin(kr*PI),j,widok)
			var slad_miodu:=w(at-11,at,h3+18,273)
			olej(4,koniec,Vector2(38.,32.+53.*e(at,h3+16)),.13*sin(j+f*.08),slad_miodu,Vector2(.5,.18))
			blask(koniec,98,122,ton("ffc763",.76*puls(at,8)))
			rozprysk(koniec,at,19,114+j*36)
		# Zakręt całego stada w trzech płaszczyznach. Strumień zmienia przekrój.
		for i in range(84):
			if (i%4!=0)!=przod:continue
			var k:=j*101+i
			var szer:=r(k+59)
			var lag:=26.*r(k+100)-5.
			var q:=u(start_f+9.+lag,at+.41*lag)
			var odwrot:=e(at+7.+lag*.42,at+62.)
			var al:=w(start_f+lag-8,start_f+lag+8,at+26,at+65)
			if al<.003:continue
			var center:=tor(j,q,reka,koniec)
			var kat:=r(k)*TAU+.125*f+q*7.
			var dr:=sin(PI*q)
			center.y+=dr*(-46.*j+37.*sin(q*6.+1.9*j))
			center.y=maxf(center.y,127.+22.*j)
			var R:float=(.36+szer)*(45.+73*dr+odwrot*139.)
			var p:=center+Vector2(cos(kat),sin(kat)*.77)*R+Vector2(66,-183)*odwrot
			var vel:=Vector2(1.,.52*cos(5.*q+j)).lerp(Vector2(-sin(kat),cos(kat)),q*.92)
			var roz:=2.5+pow(r(590+k),3.)*9.+sin(PI*q)*2.65
			pszczola(p,vel,roz,k,al)
			if k%3==0:
				slad(p-vel*14,p-vel*(17.+35.*dr),r(k)*2.8+.51,ton("e9b564",.42*al),i)
		# Utrata trzech różnych łusek ochronnych, każda spada do wody po własnym torze.
		if przod:
			var q:=u(at,at+48)
			var p:=koniec+Vector2(60.*q+136.*q*r(j),-94.*q+(831.-koniec.y)*q*q)
			var wiel:=w(g2+j*13,wyrzut+j*4,at+25,at+62)
			olej(5,p,Vector2(111,116)*(1.-.6*q),q*6.+j,wiel*.67,Vector2(.5,.5),Color(.87,.86,.72),6)
			for i in range(14):
				var t1:=u(at+38,at+53+24*r(i))
				var py:=p+Vector2(-113+233*r(i+91),-77-84*r(i))*t1
				plama(py,3.,1.4,ton("a7c7cb",sin(PI*t1)),i)

func zasklep() -> void:
	var bar:=S+Vector2(238,-217)
	var dlon:=A("dlon")
	var sila:=w(g1-8,g2,wyrzut,h1)
	if not przod:
		blask(bar,340,397,ton("b77b35",.56*w(g2,h1,h3,270)))
		blask(bar+Vector2(0,216),305,84,ton("fbb14a",.64*w(chwyt,h1,h3,277)))
		for i in range(7):
			var roz:=105.+59.*r(i+18)
			var p:=bar+Vector2(-108+42*i,226.+13*sin(i))
			olej(5,p,Vector2(roz,roz*.68),0,w(chwyt+2*i,wyrzut+8,h3+29,286)*.78,Vector2(.5,.83),kora(i))
		return
	olej(2,dlon,Vector2(129,134)*sila,-.15,sila)
	for i in range(43):
		var cel:=bar+Vector2(166.*r(i)-83.,196-365*r(i+66))
		var q:=u(g2+r(i)*17,wyrzut+12*r(i))
		var p:=tor(i%3,q,dlon,cel)
		sachar(p,Vector2(38.,35.*q),4.+r(i)*7,sin(q*PI),i)
	# Trzy fałdy dopasowane do wysokości ataków, każda niżej obciążona u podstawy.
	for j in range(3):
		var at:=h1+j*18.
		var q:=e(at-23,at)
		var cel:=bar+Vector2(33.+sin(j*3.2)*31.,133.-j*154.)
		var imp:=puls(at+4,6)
		for n in range(6):
			var k:=j*6+n
			var offset:=Vector2(-73.+(n%3)*49.+r(k)*26.,-57.+floor(n/3.)*61.+21.*r(k+97))
			offset.x+=.0013*pow(151.-148.*j+offset.y,2.)
			var rise:=e(chwyt-21+j*13+n*1.8,wyrzut+j*7+n*.74)
			var wykrusz:=u(at+5.*r(k),at+32.+13.*r(k+72))
			var al:=rise*(1.-e(at+12,at+52))
			var p:=cel+offset+Vector2(-imp*41.,(1.-rise)*(73.+29*r(k)))
			p+=Vector2(-150+347*r(k+11),-283*r(k+53))*wykrusz+Vector2(0,413*wykrusz*wykrusz)
			p.y=minf(p.y,737.+14*r(k))
			var promien:float=(91.+33*r(k))*(1.-.62*wykrusz)*rise
			var romb:=Vector2(promien*(1.-imp*.33),promien*(.86+.25*r(k+27)))
			var skos:=-.48+r(k)*.76+wykrusz*8.
			var caly:=n in [2,3]
			if wykrusz>.001:
				var h:=maxf(0.,748.-p.y)
				blask(Vector2(p.x,748.),.47*promien,7.,ton("180f12",al*.77*exp(-.009*h)))
			olej(2 if caly else 3,p,romb,skos,al,Vector2(.5,.5),kora(13+k))
			_scianka(p,romb,skos,caly,k,al,imp)
			if n%3==0:
				var sznur:=w(chwyt+j*13,wyrzut+j*7,at+4,at+17)
				olej(4,p+Vector2(-22,18),Vector2(39.,92+27*sin(f*.117+k)),.13*sin(f*.094),sznur,Vector2(.5,.0))
		var pos:=tor(0,q,B("dlon"),cel)+Vector2(0,-82*sin(q*PI))
		blask(pos,135,81,ton("e5c28c",.7*sin(q*PI)))
		olej(1,pos,Vector2(-156,125),.43-.78*q,w(at-24,at-17,at-1,at+3),Vector2(.5,.5),Color.WHITE,7)
		for i in range(21):
			var pp:=pos+Vector2(85*r(i),101*r(i+57)-49)
			slad(pp,pp+Vector2(115*r(i+86),-47*r(i+176)),1.+4.*r(i+80),ton("efd6ab",.59*sin(PI*q)),i)
		blask(cel,174,227,ton("ffcf78",.91*puls(at,6)))
		rozprysk(cel,at,43,229)
		for i in range(11):
			var lot:=u(at+4*r(i),at+24+11*r(i+89))
			var pkt:=tor(j,lot,cel,B("dlon"))+Vector2(16*cos(i),77*sin(i))*sin(PI*lot)
			olej(3,pkt,Vector2(19+16*r(i+37),16+22*r(i)),lot*7.+i,sin(PI*lot))
		rozprysk(B("dlon"),at+24,12,93)

func spadz() -> void:
	var reka:=A("dlon")
	var lewy:=S+Vector2(146,3)
	var gleba:=T+Vector2(-20,5)
	var tyl:=B("tyl")
	var pieta:=B("stopa")
	var dlon:=B("dlon")
	var lokiec:=B("brzuch").lerp(dlon,.39)
	var bok:=B("brzuch")+Vector2(-11,44)
	var rosnie:=w(g1-8,chwyt,h2,258)
	# Najpierw tafla wciska się pod pięty. Rozlewa się w porządku, w jakim skaczą krople.
	if not przod:
		for i in range(18):
			var q:float=i/17.
			var p:=lewy.lerp(gleba+Vector2(147,0),q)+Vector2(0,22*sin(8*q)+13*r(i+93))
			var at:=chwyt+68.*q
			var al:=w(at-15,at+4,253.,286.)
			var szer:=130.+136.*r(i+22)
			var dl:=.42+.70*r(927+i) if i<14 else 1.21
			olej(5,p,Vector2(szer*(-1 if i%4==0 else 1),dl*al*(49.+47.*r(i+16))),.11*sin(i),al*(.51+.44*r(638+i)),Vector2(.5,.71),kora(i))
			blask(p,135,52,ton("ee9b40",.35*puls(at,8)))
		for j in range(3):
			var szlak:=PackedVector2Array()
			for i in range(38):
				var t:=i/37.*e(chwyt-9+j*12,h1-3+j*5)
				var p:=lewy.lerp(gleba,t)+Vector2(0,22.*sin(8*t)+19.*j+7.*sin(t*19+j))
				szlak.append(p)
			var al:=w(chwyt-8,wyrzut-8,244,286)
			impasto(szlak,16+7*j,ton(C,al),ton(M,al),ton(J,al*.8),j,1.3)
		blask(gleba,305,118,ton("f9a635",w(h1-12,h1+5,245,286)*.53))
		return
	olej(4,reka+Vector2(-4,-7),Vector2(64,84+17*sin(f*.096))*rosnie,.07,rosnie,Vector2(.5,.12))
	for j in range(24):
		var q:=u(g2-6+j*2.7,wyrzut+11+j*1.89)
		var po:=tor(2,q,reka,lewy+Vector2(121*r(j),8))
		sachar(po,Vector2(87*q,115*q*q),4+7*r(j+25),sin(q*PI),j)
	# Gdy Zmora cofa rękę, nabiera lepu z łydki. Najgrubsze fałdy nie nadążają za łokciem.
	var cele:=[pieta+Vector2(-14,-102),tyl+Vector2(14,-83),dlon,lokiec,bok]
	for j in range(5):
		var poczatek:Vector2=tyl if j%2 else pieta
		var cel:Vector2=cele[j]
		var at:=h1-15+j*7.7
		var lep:=w(at-8,at+21,244.-j,284.)
		var napiecie:=e(h1+2,h3+1)
		var splyw:=e(h3+16,282)
		var zwrot:=poczatek.lerp(cel,e(at,at+22)*(1.-splyw*.92))
		if j>2:
			poczatek=dlon.lerp(bok,splyw)
		var l:=PackedVector2Array()
		for i in range(20):
			var x:=i/19.
			var off:=Vector2((55+9*j)*sin(3*x+j*1.73),.15*poczatek.distance_to(cel)+28.)*sin(x*PI)
			l.append(poczatek.lerp(zwrot,x)+off*(1.-.68*napiecie))
		impasto(l,37+11*r(j+29),ton(C,lep),ton(O,lep),ton(J,lep),j+3,1.47)
		olej_po_linii(4,l,-113.,lep*.84,false,Color(1,.93,.8))
		_zyla(l,33.,lep,j+3)
		var pel:=1.+.2*sin(f*.14+j)
		olej(5,zwrot,Vector2(116,73*pel),j*.47,lep*.87)
		for k in range(4):
			var p:=l[3+k*4]+Vector2(19*sin(k),-4)
			var str:=fmod((f+19.*k+4*j),38.)/38.
			olej(4,p,Vector2(18+12*r(42+k),18+67*str),.04,lep*sin(PI*str),Vector2(.5,.05))
	for j in range(3):
		var at:=h1+j*18.
		var cel:Vector2=[pieta,dlon,lokiec][j]
		var al:=w(at-43,at-13,at+21.,at+35)
		var sznur:=PackedVector2Array()
		for i in range(37):
			var q:=i/36.*e(at-43,at-3)
			var p:=reka.lerp(cel,q)
			var naciag:=e(at-14,at+6)
			var rozdarcie:=e(at+1,at+17)
			var skok:=sin(q*PI)*(1.-.68*naciag+.23*rozdarcie)
			p+=Vector2(35*sin(q*8.+j),136.+61*j+48*sin(6*q+j+.07*f))*skok
			p.y=minf(745.+sin(q*13)*12.,p.y)
			sznur.append(p)
		var przerwij:=smoothstep(at+2,at+18,f)
		var wolny:=PackedVector2Array()
		var powrot:=PackedVector2Array()
		for n in range(19):
			var t:=n/18.
			var u1:=(18.-16.*przerwij)*t
			var u2:=36.-(18.-15.*przerwij)*(1.-t)
			var a1:=mini(35,int(u1))
			var a2:=mini(35,int(u2))
			wolny.append(sznur[a1].lerp(sznur[a1+1],u1-a1)+Vector2(0,88.*przerwij*pow(t,3.)))
			powrot.append(sznur[a2].lerp(sznur[a2+1],u2-a2)+Vector2(0,59.*przerwij*pow(1.-t,3.)))
		impasto(wolny,17.1-3.1*j,ton(C,al),ton("ad6223",al),ton(J,al),j*7,.86)
		impasto(powrot,15.2+1.6*j,ton(C,al),ton("d78c37",al),ton(J,al),j+7,.86)
		_zyla(wolny,17.1-3.1*j,al,j+7)
		_zyla(powrot,15.2+1.6*j,al,j+17)
		for gl in [wolny[wolny.size()-1],powrot[0]]:
			olej(4,gl,Vector2(23.,26.+24.*przerwij),0.,al,Vector2(.5,.2))
		for i in range(4):
			var p:=sznur[5+i*8]
			olej(4,p,Vector2(19,31+29*sin(i+f*.08)),0.,al*(1.-przerwij),Vector2(.5,.03))
		rozprysk(cel,at,21,114.,-1.)
		blask(cel,138,117,ton("ffbf59",.58*puls(at+4,7)))
	olej(5,gleba+Vector2(-24,4),Vector2(297,117),0,w(h1-15,h1+1,258,286),Vector2(.5,.77))

func dymnica() -> void:
	var kadzidlo:=A("rekwizyt")
	var reka:=A("dlon")
	var cel:=B("glowa")
	var al:=w(g1-21,g2,h3+11,282.)
	var q:=e(chwyt-15,h2)
	var zrodlo:=kadzidlo.lerp(reka,e(g1,g2))
	var paszcza:=tor(0,q,zrodlo,cel-Vector2(153.,0))+Vector2(131.*(1.-q),-82.*sin(q*PI))
	var skok:=puls(h3-6,9)
	var szczeka:=paszcza+Vector2(-49+88.*skok,-22.+34.*skok)
	var sila:=.19+.81*e(g2,h1)
	if przod:
		blask(kadzidlo,113,129,ton("e07d33",(.74+.14*sin(f*.49))*al))
		olej(2,kadzidlo,Vector2(66,81+21*sin(.23*f)),-.8,al,Vector2(.18,.8),Color(.97,.73,.68),4)
		# Żagwie uwięzione w podkurzaczu układają się w pierwszą spiralę.
		for i in range(43):
			var z:=fmod(f*.021+.1661*i,1.)
			var p:=kadzidlo.lerp(reka,z)+Vector2(-61*sin(i+z*8)*z,-120.*z*z)
			slad(p,p+Vector2(4,9),1.+3*r(79+i),ton(J,al*(1.-z)),i)
	for j in range(7):
		if (j%4==0)!=przod:continue
		var t:=e(g1+j*5,wyrzut+j*4)
		var k:=w(g1+j*5-17,chwyt,h2+6+j,272)
		var sz:=PackedVector2Array()
		for i in range(46):
			var x:=i/45.
			var wzniesienie:=kadzidlo.lerp(reka,x)+Vector2(-83*sin(PI*x*1.45+j*.4),-215*x)
			var po:=wzniesienie.lerp(kadzidlo.lerp(szczeka,x),t)
			po+=Vector2(36*sin(7*x+j*.82-.084*f),51*sin(7*x+f*.07+.6*j)-56*j*.29)*sin(PI*x)
			sz.append(po)
		impasto(sz,46+23*r(j),ton("3a3042",k*.47),ton("79566b",k*.56),ton("daa77b",k*.52),j,1.4)
		if j%2==0:
			for n in range(3):
				var zwoj:=sz[11+n*11]
				var roz:=147.+57*sin(f*.046+n)
				olej(7,zwoj,Vector2(roz*1.1,roz),j+.023*f,k*.49,Vector2(.5,.5),Color(.77,.74,.92))
	for i in range(52):
		if (i%7==3)!=przod:continue
		var lag:=r(i+213)*54.
		var prop:=u(g1-12+lag,h1+lag-12)
		var hang:=e(h1+lag,h3+36+lag)
		var z:=tor(i%2,prop,kadzidlo,paszcza-Vector2(83,0))
		var rad:=23+prop*105+75*hang
		z+=Vector2(cos(prop*13+i)*rad*1.24,sin(prop*11+i)*rad)-Vector2(-164,155)*hang
		var a:=w(g1+lag,chwyt+lag,204+lag*.7,281)*(.22+.23*r(i))
		olej(7,z,Vector2(2.4,1.74)*rad,.23*f*.08+i,a,Vector2(.5,.5),Color(.77,.74,.85))
	if not przod:
		blask(cel,309,246,ton("a77869",.53*q*al))
		blask(T,366,93,ton("d69e68",q*al*.34))
		return
	var zeby:=w(chwyt-12,wyrzut+9,h3+6,258)
	# Potwór odnajduje kształt dzięki podwiniętym pasmom dymu. Podgardle wypuszcza żar.
	_gardziel(szczeka,sila,skok,zeby)
	blask(szczeka,226,164,ton("d46d38",zeby*.61))
	for j in range(3):
		var at:=h1+j*18.
		for i in range(26):
			var prop:=u(at-14,at+21+26*r(i+37))
			var angle:=.94*r(37+i)-.54
			var loc:=szczeka+Vector2(93,29)+Vector2.from_angle(angle)*prop*(286+104*r(42+i))
			var v:=sin(prop*PI)
			slad(loc,loc+Vector2.from_angle(angle)*64*r(i+33),2+7*r(i),ton("e7bea0" if i%4 else "f5b455",.49*v),i)
		var ow:=u(at,at+42)
		olej(4,cel+Vector2(97*ow,-111*ow),Vector2(152,115),ow*3.,.78*sin(ow*PI),Vector2(.5,.5),Color(.66,.62,.49),5)
	blask(cel,198,161,ton("edc598",.63*puls(h3,11)))

func dlug() -> void:
	var wzrost:=1.+.39*_brak()
	var ch:=A("druga")
	var drop:=A("dlon")
	var tip:=B("dlon")
	var bark:=B("piers")+Vector2(-43,-32)
	var a:=w(g1,chwyt,h1,h2)
	var zasieg:float=tip.distance_to(bark)
	var k:float=(bark-tip).angle()
	if not przod:
		blask(tip,226,190,ton("ff9f20",.72*w(h1-18,h1+11,h3,h3+12)))
		blask(ch,174,151,ton("ecd494",.45*w(h3,h3+14,252,282)))
		for i in range(6):
			var q:=u(wyrzut+i*4,h2+i*4)
			var p:=T+Vector2(-115+48*i,15+17*sin(i))
			olej(9,p,Vector2(71+54*r(i),152*q),-.97+1.6*r(i+31),w(wyrzut+i*4,h2,h3+6,262)*.7,Vector2(.41,.89),kora(i))
			blask(p,157,31,ton("df9a43",.62*puls(h3,7)))
		return
	olej(8,ch,Vector2(87,96)*a*wzrost,-.25,a)
	for i in range(29):
		var q:=u(g2+r(i)*30,wyrzut+14*r(i))
		sachar(tor(i,q,ch,drop),Vector2(43.,0),3+4*r(47+i),sin(q*PI),i)
	for j in range(3):
		var tr:=PackedVector2Array()
		var prop:=e(wyrzut-18+j*8,h1+j*8)
		for i in range(65):
			var q:=i/64.*prop
			tr.append(tor(j,q,drop,tip.lerp(bark,.44*j))+Vector2(-41,59*sin(6*q+j*2.6))*sin(q*PI))
		var al:=w(wyrzut-24+j*8,wyrzut+j*7,h1+j*8,h1+19+j*8)
		impasto(tr,15+j*6,ton(C,al),ton(O,al),ton(J,al),j,1.74)
		_zyla(tr,15+j*6,al,j)
		olej(4,tr[64],Vector2(62,115),tr[59].direction_to(tr[64]).angle()-PI*.5,al)
	for i in range(6):
		var q:=i/5.
		var przyrost:=e(h1-14+22.*q,h2+6.*q)
		var poj:=tip.lerp(bark,q)+Vector2(13*sin(6.7*i),15*sin(i*1.8))
		var al:=przyrost*(1.-e(h3-1+5.*q,h3+14+8*q))
		olej(8 if i%2 else 9,poj,Vector2(maxf(115.,zasieg*.62),93.+99*sin(q*PI))*przyrost*wzrost,k-.47+.43*r(i),al,Vector2(.5,.5),kora(17+i))
		var rozmiar:=Vector2(maxf(115.,zasieg*.62),93.+99*sin(q*PI))*przyrost*wzrost
		var kat:=k-.47+.43*r(i)
		var kafel:=w(h1-14+22.*q,h2+6.*q,h3-1+5.*q,h3+14+8*q)
		for g in range(3):
			var kr:=(.5+.5*sin(f*.14+i*4.+g))
			var fr:=Vector2(-.28+.17*g,-.18+.25*g+.07*kr)
			var wylot:=poj+(fr*rozmiar).rotated(kat)
			var zarys:=Vector2(.13,-.17)*rozmiar
			slad(wylot,wylot+zarys.rotated(kat),1.25+3.1*kr,ton("ffe693",kafel*kr*.85),g+i)
		blask(poj,142,87,ton("ffb64c",al*.28*puls(h2+q*7.,8.)))
	# Pęknięcie wewnątrz złoża wędruje od palców do barku, potem fala wraca do bartnika.
	for j in range(3):
		var last:=tip
		for i in range(1,18):
			var q:=i/17.
			var p:=tip.lerp(bark,q)+Vector2(-31+71*r(i+j),43.*sin(j*3.+q*10))*sin(PI*q)
			var l:=w(h2+q*9,h3-3,h3+8,h3+12)
			blask(last,13.+14.*r(i+31),7.,ton("ff981c",.62*l),last.direction_to(p).angle())
			slad(last,p,5.,ton("642e16",l),i)
			slad(last,p,2.,ton(J,l),i)
			last=p
	for i in range(48):
		var j:=r(i+25)
		var q:=e(h3+5*j,247+31*r(i))
		var start:=tip.lerp(bark,r(i+517))
		var cel:=ch.lerp(drop,.28*q)
		var x:=tor(i%3,q,start,cel)+Vector2.from_angle(i*.98)*sin(PI*q)*(88+150*j)
		var alpha:=w(h3-3,h3+3,243,281)*(1.-e(244+25*j,285))
		var side:=(15.+36.*r(i))*wzrost
		olej(8 if i%3==0 else 9,x,Vector2(side*.74,side*1.39),i+q*11.,alpha,Vector2(.5,.5),kora(i))
		if i%6==0:blask(x,103,74,ton("fca742",alpha*.32))
	rozprysk(tip,h3,38,172.)
	blask(tip,194,163,ton("fff0b0",puls(h3,5)*.81))
	blask(A("piers"),162,221,ton("ffe598",w(235,249,258,287)*.71))

# Osobne fałdy górnego i dolnego dymu. Obie wyrastają z jednego gardła.
# Punkt środkowy i czas zwarcia są sterowane tą samą krzywą co wcześniej.
func _gardziel(p:Vector2,sila:float,skok:float,al:float) -> void:
	if al<.001:return
	var wierz:=PackedVector2Array()
	var barwy:=PackedColorArray()
	var uv:=PackedVector2Array()
	var wycinek:Rect2=_wycinki[36]
	var atlas:Texture2D=_paleta[3]
	var px:=atlas.get_size()
	var zar:=.68*puls(h1+1,7)+.77*puls(h2+1,7)+puls(h3,8)
	var wysokosc:=(404.+37*cos(f*.142)-92.*skok)*sila
	for i in range(65):
		var x:=i/64.
		var grzbiet:=(-18.+38*sin(x*5+.05*f))*sin(PI*x)
		var kark:=1.-smoothstep(.15,.83,x)
		var pysk:=smoothstep(.42,.99,x)
		for j in range(37):
			var y:=j/36.
			var dy:=y-.5
			var podniebienie:=smoothstep(.38,.6,y)-.5
			var zwiniecie:=(13.+5.*cos(.062*f))*kark
			var pasmo:=sin(13.*y+x*4.-f*.066)*zwiniecie
			var oddech:=sin(x*8.6+y*11.2-.061*f)*sin(x*PI)*7.
			var dol:=(.36*skok+.13*zar)*pysk
			var punkt:=Vector2((x-.5)*509.+pasmo+dy*(14.+16.*sin(.048*f+x*4.2)),grzbiet+oddech)
			punkt.y-=podniebienie*93.*dol
			punkt.x+=pysk*(17.*skok-8.*zar)*sin(PI*y)
			wierz.append(p+punkt*sila+Vector2(0,dy*wysokosc))
			var glebiej:=exp(-13.*(x-.63)*(x-.63)-18.*dy*dy)
			var cieplo:=glebiej*(.18+.41*zar)
			var cien:=.92+.094*sin(x*8.4+y*7.9+f*.045)
			barwy.append(Color(cien+cieplo,cien+.61*cieplo,.98+.11*cieplo,al*(.96+.04*x)))
			uv.append((wycinek.position+Vector2(x,y)*wycinek.size)/px)
	_trasa(wierz,uv,barwy,65,37,atlas)
	# Nitki gorącego powietrza urywają się jeszcze w gardle.
	for i in range(9):
		var z:=fposmod(.017*f+r(i+1003),1.)
		var t:=p+Vector2(32.+103.*z,10.+sin(z*4.+i*2.7)*23.-z*23.)*sila
		var ruch:=Vector2(7.+16.*r(i+619),-10.+6.*sin(i+z))*sila
		slad(t,t+ruch,.7+1.6*r(i+325),ton("ffe2a1",al*zar*sin(PI*z)*.68),i)

# Wosk od strony ognia jest półprzezierny. Krótki refleks biegnie po
# wewnętrznym łuku ścianki i odbija się w wiszącej kropli.
func _scianka(p:Vector2,roz:Vector2,kat:float,plastry:bool,k:int,al:float,nacisk:float)->void:
	if al<.01 or roz.x<12.:return
	var n:=3 if plastry else 1
	for j in range(n):
		var sr:=Vector2(.48,.46)
		var prom:=Vector2(.287,.246)
		if plastry:
			sr=[Vector2(.51,.198),Vector2(.301,.477),Vector2(.65,.502)][j]
			prom=Vector2(.154,.123)
		var przejscie:=.5+.5*sin(.082*f+.79*k+j)
		var poziom:=1.57+.39*przejscie-.63*r(k*17+j)
		var l:=PackedVector2Array()
		for h in range(11):
			var q:float=h/10.
			var t:=poziom+(q-.5)*(.76+.98*r(k+800+j))
			l.append(p+((sr+Vector2.from_angle(t)*prom-Vector2(.5,.5))*roz).rotated(kat))
		var gruby:=roz.x*(.025+.015*przejscie)
		var a:=al*(.37+.25*przejscie+.49*nacisk)
		impasto(l,gruby,ton("953818",a*.48),ton("f7a545",a*.72),ton("ffe9ab",a),k+j,1.)
		blask(l[5],roz.x*.28,roz.y*.19,ton("ffac38",.58*a),kat)
		slad(l[3],l[5],gruby*.41,ton("ffefb2",a),k)

# Pojedyncze załamania światła wewnątrz lepkiej nici, przywiązane do jej osi.
func _zyla(l:PackedVector2Array,gr:float,al:float,z:int)->void:
	if al<=.004 or l.size()<3 or l[0].distance_to(l[-1])<4.:return
	var k:=l.size()-1
	var norm:=_kierunki(l,gr)
	for j in range(3):
		var p:=PackedVector2Array()
		for i in range(l.size()):
			var x:=float(i)/k
			var szer:=sin(PI*x)*gr
			var nacisk:=.175*(j-1)+.09*sin(8.*x+.084*f+z)+.061*sin(-.1*f+13.*x+3*j+z)
			p.append(l[i]+szer*norm[i]*nacisk)
		pas(p,gr*(.094 if j!=1 else .141),ton("803321" if j==0 else ("ffeab6" if j==1 else "ffa92f"),al*(.26+.21*r(j*127+z))),j+z)
		var t:=fposmod(f*.013+r(j+z),1.)
		var idx:=clampi(floori(t*k),0,k-1)
		var m:=p[idx].lerp(p[idx+1],fposmod(t*k,1.))
		plama(m,gr*.236,gr*.065,ton("ffdc84",.84*al*sin(PI*t)),p[idx].direction_to(p[idx+1]).angle())

# Dodatkowe ścieżki dostają już rozstrzygnięte miejsca szyku i wyniki.
func domaluj() -> void:
	if f<g1-21.:return
	if ma_augment("krolowa_roju"):_krolowa()
	match nr:
		1:
			if ma_augment("znak_wywiadowczyn") and int(wariant.get("trafienia",1))>0:_taniec()
		2:
			if ma_augment("wosk_na_dwoje"):_sklepienia()
		3:
			if ma_augment("lepki_roj") and str(wariant.get("przytrzymanie","")).to_lower()=="perfect" and wariant.get("wiezy",false):
				_lep()
		4:
			if ma_augment("dym_nad_laka"):_laka()
		5:
			if ma_augment("dlug_z_procentem"):_zywica()

func _brak() -> float:
	if not ma_augment("dlug_z_procentem"):return 0.
	return clampf(1.-float(wariant.get("zdrowie",1.)),0.,.6)/.6

# Jedno okrążenie, rozwarcie wachlarza nad dłonią i osobne wyloty.
# Pszczoła pozostaje tą samą instancją rysunku przez wszystkie fazy tańca.
func _krolowa() -> void:
	var ile:=clampi(int(wariant.get("pszczoly",1)),0,6)
	var cele=wariant.get("cele_roju",[])
	var lotne:=sasiedzi(false)
	lotne.append(T)
	var barc:=A("piers")+Vector2(-115,-54)
	var dlon:=A("dlon")
	for i in range(ile):
		var cel:=miejsce(cele[i],T) if i<cele.size() else lotne[i%lotne.size()]
		var p2:=cel+Vector2(-15+28.*sin(4.5*i),-208.+84*sin(i*1.65))
		if cel.distance_to(T)<24.:p2=B("piers").lerp(B("glowa"),.73*r(i))
		var os:=float(i)-.5*(ile-1)
		var kat:=os*.41
		var szczyt:=Vector2(537,312)+Vector2(185.*sin(kat),-140.*cos(kat))
		szczyt+=Vector2(7.*sin(.17*f+3*i),7.*cos(.19*f+2*i))
		var q:=e(g1-8.+3.7*i,chwyt-8.+2.8*i)
		var p:=barc.lerp(szczyt,q)+Vector2(-51.*cos(kat),-82.-13.*os)*sin(PI*q)
		p=p.lerp(dlon+Vector2(89.+6.*os,-75.+16.*os),e(chwyt+12.,wyrzut+8.+i)*.18)
		# W grze dopiero trzeci kontakt ustala adresy. Do tej pory
		# każda pszczoła pozostaje w wachlarzu przy ręce.
		var czeka:=bool(wariant.get("roj_po_kontakcie",false))
		var at:=h3+18.+3.*i if czeka else h1+7.*i
		var krok:=u(h3+2.*i if czeka else wyrzut-7.+5.*i,at)
		var k:=sin(krok*PI)
		var v:=Vector2(0,-29.-23.*os+44.*sin(4.*krok+i*1.3))
		var poz:=p.lerp(p2,krok)+v*k
		var powrot:=e(at+4,at+37.)
		poz+=Vector2(-119.-42.*sin(i),-152.-82.*cos(i))*powrot
		var lot:=Vector2(1.,.24*cos(f*.17+i)).lerp(Vector2(1.,.22+(p2.y-p.y)*.0015),krok)
		lot=lot.rotated(-2.87*powrot)
		var a:=w(g1-12.+4.*i,g2+2.*i,at+5.,at+35.)
		if a<.004:continue
		if not przod:
			blask(poz,102.,76.,ton("ffc434",.68*a))
			blask(p2,150,145,ton("f8a732",.7*puls(at,5.)))
			continue
		var tr:=PackedVector2Array()
		for j in range(16):
			var x:=maxf(0.,krok-.33*j/15.)
			tr.append(p.lerp(p2,x)+Vector2(0,-29.-23.*os+44.*sin(4.*x+i*1.3))*sin(x*PI))
		impasto(tr,10.,ton("8c511c",k*.47),ton("ce8b24",k*.64),ton("ffe098",k*.8),i,.92)
		var s:=22.8+3.*k+2.*sin(f*.24+i)
		blask(poz,44.,27.,ton("ffe476",a*.51),lot.angle())
		pszczola(poz,lot,s,i,a)
		var skr:=poz+Vector2(-.61,-.58)*s
		slad(poz,skr,s*.18,ton("fff3b7",.86*a),i)
		var odw:=poz-lot.normalized()*.58*s
		plama(odw,s*.25,s*.12,ton("f6ae33",a),lot.angle()+.15)
		for j in range(5):
			var str:=fposmod(.061*f+.21*j+.13*i,1.)
			var pytek:=odw+Vector2(-str*(47.+78.*k),9.*sin(i+5.*j+str*4.)+str*str*26.)
			plama(pytek,2.4,1.3,ton("ffdc7f",a*sin(str*PI)),.6)
		rozprysk(p2,at,11,91.)
		blask(p2,82,61,ton("ffe092",puls(at+1.,3.)*.86))

func _taniec() -> void:
	if not przod:return
	var sr:=B("piers")+Vector2(-17,5)
	var wlasne:=[B("dlon"),B("piers")+Vector2(-29,0),B("glowa")]
	for j in range(3):
		var at:=float(czar.t[j+4])
		var q:=e(at,at+15.)
		var p:Vector2=wlasne[j]
		var cel:=sr+Vector2.from_angle(2.94+j*TAU/3.)*32.
		var lin:=PackedVector2Array()
		var a:=w(at-1,at+6,at+21,at+42)
		for i in range(30):
			var v:=q*i/29.
			var off:=Vector2(sin(TAU*v)*66.,sin(2.*TAU*v)*34.).rotated(-.58+j*1.79)
			lin.append(p.lerp(cel,v)+off)
		impasto(lin,9.,ton("aa6024",a*.58),ton("e19b36",a*.84),ton("ffedac",a),j,.51)
		pszczola(lin[-1],lin[-1]-lin[-2],13.8,j+51,a*(1.-q*.48))
		var wosk:=w(at+5,at+17,265,287)
		var roz:=Vector2(65.,69.)*wosk
		blask(cel,75.,61.,ton("ed971f",wosk*.63))
		olej(3,cel,roz,-.13*j,wosk)
		_scianka(cel,roz,-.13*j,false,j,wosk,puls(at+16,6))
		if j==2:
			_znak(sr,1.,w(h3+1,h3+20,269,287))

func _znak(p:Vector2,sk:float,a:float) -> void:
	if a<.003:return
	blask(p,136.*sk,111.*sk,ton("f2b525",a*.64))
	var roz:=Vector2(117,123)*sk
	olej(2,p,roz,.27,a,Vector2(.5,.53))
	_scianka(p,roz,.27,true,28,a,1.)
	var s:=Vector2(cos(.069*f),sin(.069*f))
	blask(p+s*17.*sk,47.*sk,35.*sk,ton("ffe17a",a*.77))
	for i in range(9):
		var t:=f*.052+i*.698
		var pos:=p+Vector2(sin(t)*69.,sin(2.*t)*29.).rotated(.37)*sk
		plama(pos,3.8*sk,1.7*sk,ton("ffdd7d",a*.91),t-.14)

func _sklepienia() -> void:
	var obok:=sasiedzi(true)
	for j in range(obok.size()):
		var cel:=obok[j]
		var z:=cel+Vector2(71,0)
		var pocz:=A("dlon")
		var lot:=e(chwyt-9.+6.*j,h1-5.+4.*j)
		var a:=w(chwyt-13,wyrzut,h3+4,269.)
		var tr:=PackedVector2Array()
		for i in range(29):
			var q:float=i/28.*lot
			tr.append(pocz.lerp(z,q)+Vector2(-36.*cos(q*4.),-95.-32.*j)*sin(PI*q))
		if not przod:
			blask(z,167,47,ton("f9ba4e",a*lot*.71))
			olej(5,z,Vector2(173.,64.)*lot,0.,a,Vector2(.54,.77))
			continue
		var nitka:=a*(1.-e(h1-2.,h2+9.))
		impasto(tr,14.,ton("854620",nitka),ton("c78339",nitka),ton("fad280",nitka),j,.7)
		_zyla(tr,11.,nitka,7+j)
		for i in range(9):
			var at:=wyrzut+3.1*i+3.*j
			var wosk:=w(at,at+15.,h3+9.+i,267.+j*7.)
			var v:float=i/8.
			var slabnie:=e(h3+9.+i,267.+j*7.)
			var p:=z+Vector2(39.*sin(v*3.2)+17.*sin(i*3.93),(-23.-285.*v)*wosk)
			var roz:=Vector2(75.,86.)*(1.-.26*v)*wosk
			var kat:=.36*sin(4.2*i)-.29*slabnie
			var nacisk:=puls(h1+36.*v,7.)
			p.x-=19.*nacisk
			blask(p,69.,59.,ton("dd9029",wosk*.29))
			olej(2 if i%2==0 else 3,p,roz,kat,.86*wosk)
			_scianka(p,roz,kat,i%2==0,7*i+j,wosk,nacisk)
			if i%2:olej(4,p+Vector2(-6,13),Vector2(15.,56.+34.*slabnie),0.,wosk,Vector2(.5,.14))

# Nici na kostkach. Najpierw lepki łuk, potem przewężenie i przeciągnięcie
# dwóch wolnych końców. Ciemny brzeg pozostaje także na tle jasnej posadzki.
func _lep() -> void:
	var cele:=sasiedzi(false)
	for j in range(cele.size()):
		var cel:=cele[j]
		var strona:=signf(cel.x-T.x)
		if not przod:
			var slad_ziemi:=w(h3+9,h3+25,256,284)
			olej(5,cel,Vector2(184,75)*slad_ziemi,0.,slad_ziemi,Vector2(.5,.71),ton("ba7939"))
			blask(cel,165,48,ton("f2841a",.59*slad_ziemi))
			continue
		for i in range(3):
			var at:=h3+2.*j+5.25*i
			var a:=w(at,at+12,h3+35.,284.)
			if a<.004:continue
			var nap:=e(at+10.,at+24.)
			var cel2:=cel+Vector2(-36.+31.*i,-51.-31.*i)
			var z:Vector2=[B("stopa")+Vector2(0,-89),B("dlon"),B("brzuch")+Vector2(0,40)][i]
			var postep:=e(at-2.,at+16.)
			var l:=PackedVector2Array()
			for k in range(28):
				var t:=k/27.*postep
				var p:=z.lerp(cel2,t)
				var wysokosc:=(-74.+i*17.)*(1.-nap)+(28.+.14*absf(z.x-cel.x))*nap
				p+=Vector2(23.*sin(t*4.4+i),wysokosc+13.*sin(f*.129+t*TAU))*sin(t*PI)
				p.y=minf(p.y,cel.y+20.)
				l.append(p)
			var gr:=14.+6.*i
			impasto(l,gr,ton("35121a",a),ton("85461c",a),ton("ffb24d",a),j*7+i,.56)
			_zyla(l,gr,a,i+17)
			olej(4,l[-1],Vector2(31.,49.),.41*strona,a,Vector2(.5,.29))
			for k in range(3):
				var p:=l[8+7*k]
				var q:=fposmod((f-at)*.026+.33*k,1.)
				olej(4,p,Vector2(12.,18.+38.*q),-.088,a*nap*sin(q*PI),Vector2(.5,.07))
			var obrecz:=PackedVector2Array()
			for k in range(20):
				var t:=k/19.*nap
				obrecz.append(cel2+Vector2(57.*sin(t*TAU)*strona,18.*sin(2.*TAU*t)+58.*t))
			impasto(obrecz,16.,ton("451a13",nap*a),ton("ac5f18",nap*a),ton("ffca6c",nap*a),5+i,.92)
			_zyla(obrecz,15.,nap*a,j+4*i)
			rozprysk(cel2,at+16.,9,77.,strona)

func _laka() -> void:
	# Okopcony wał wędruje po skosie, na skraju zawraca za łydki.
	var zwarcie=wariant.get("zwarcie",null)
	var pola:=PackedVector2Array()
	if zwarcie!=null:
		for po in zwarcie:pola.append(miejsce(po,T))
	else:
		var inne:=sasiedzi(false)
		pola.append(T)
		if not inne.is_empty():pola.append(inne[0])
	if pola.is_empty():return
	var lewe:=pola[0]
	var prawe:=lewe
	for p in pola:
		if p.x<lewe.x:lewe=p
		if p.x>prawe.x:prawe=p
	var start:=A("dlon")
	var koniec:=prawe+Vector2(129,-58)
	for i in range(22):
		if (i%3!=0)!=przod:continue
		var t:=i/21.
		var at:=wyrzut-24.+(h2-wyrzut+11.)*t
		var q:=u(at,at+75.+32.*r(i+611))
		var a:=w(at,at+14.,at+39.,minf(at+94.,286.))
		if a<.003:continue
		var p:=start.lerp(koniec,t)+Vector2(59.*q,102.*sin(t*PI)-96.*q+24.*sin(i*2.7))
		var s:=(84.+89.*r(i+421))*(.62+q)
		var barwa:=Color(.45,.49,.59).lerp(Color(.91,.92,1.),r(i+497))
		var kat:=sin(t*5.7)-.84*q+i*.67
		blask(p,s*1.1,s*.69,ton("393239",a*.65))
		olej(7,p,Vector2(1.46*s,s),kat,.54*a,Vector2(.52,.56),barwa)
	for j in range(pola.size()):
		var p:=pola[j]
		var at:=h1+j*9.
		var a:=w(at-18,at+8,h3+11.,278.)
		if not przod:
			blask(p+Vector2(0,-15),193,54,ton("c5afa1",.29*a))
			continue
		for k in range(4):
			var l:=PackedVector2Array()
			for n in range(32):
				var t:=n/31.*e(at-12.+k*3.,at+19.+k*2.)
				var ang:=t*5.81+1.23*k+f*.039
				l.append(p+Vector2(sin(ang)*(123.-57.*t),-41.-169.*t-39.*sin(ang+1.57)-2.*(f-at)*t))
			olej_po_linii(7,l,83.,a*.46,true,Color(.73,.79,.87))
			impasto(l,7.+9.*r(k),ton("312627",.3*a),ton("807877",.44*a),ton("dcc6af",.56*a),k,.89)
		for k in range(22):
			var q:=u(at+r(63+k)*18.,at+40.+r(k)*38.)
			var z:=p+Vector2(r(k+8)*218.-110.+54.*sin(q*6.),-248.*q-7.)
			slad(z,z+Vector2(3.*sin(k),-11.*r(k)),2.68,ton("d9cdc2",.65*sin(q*PI)),k)

func _zywica() -> void:
	var brak:=_brak()
	if brak==0.:return
	var s:=A("druga")
	var cel:=B("dlon").lerp(B("piers")+Vector2(-43,-32),.58)
	var a:=w(g1-7,chwyt,wyrzut-3,h1)
	var wybuch:=puls(h3+2,8)*brak
	if not przod:
		blask(s,165,139,ton("ff7416",a*.68*brak))
		blask(cel,268,237,ton("ff6418",brak*.62*w(h1-11,h2,h3+5,h3+32)))
		blask(T,224,59,ton("ff6521",wybuch*.79))
		return
	for i in range(8):
		var q:=e(h1-9.+2.8*i,h2+6.+2.*i)
		var odlot:=u(h3-2+r(i)*5,h3+25.+21.*r(i+198))
		var widac:=w(h1-14.+i*2.,h2+4.,h3+6.,h3+38.)*brak
		if widac<=.01:continue
		var kat:=TAU*i/8.+.35*r(i+207)
		var v:=Vector2.from_angle(kat)
		var roz:=Vector2(34.,94.+47.*r(i+7))*(.47+brak*.6)*q*(1.-.6*odlot)
		var p:=cel+v*(25.+32.*q+159.*odlot)+Vector2(0,153.*odlot*odlot)
		blask(p,roz.y*.89,roz.x*1.32,ton("fc671b",widac*.47),kat)
		olej(9,p,roz,kat+PI*.5+odlot*5.42,widac,Vector2(.5,.74),Color(1.,.79,.52))
		var lin:=v.rotated(odlot*5.42)
		slad(p,p+lin*.41*roz.y,2.4,ton("ffe08d",widac*.77),i)
		p+=lin*.32*roz.y
		blask(p,28.,17.,ton("ffd06c",wybuch*.68),kat)
	for i in range(9):
		var t:=u(g1+i*3.,wyrzut+8.+i)
		var p:=s+Vector2.from_angle(i*.698+f*.038)*(.9-t)*(82.+22*r(i))
		olej(9,p,Vector2(12,48)*brak,i*.698+f*.038-PI*.5,a*sin(PI*t))
