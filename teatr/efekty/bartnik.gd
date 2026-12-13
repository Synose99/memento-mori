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
		var punkt:=p+Vector2(.07*bok,-.12)*s
		plama(punkt+Vector2(-.44*bok,-.63)*s,s*.81,s*.20,ton("e9dbc6",.54*a),k+bok*(.71+.45*lot))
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
			olej(2 if n in [2,3] else 3,p,Vector2(promien*(1.-imp*.33),promien*(.86+.25*r(k+27))),-.48+r(k)*.76+wykrusz*8.,al,Vector2(.5,.5),kora(13+k))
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
		var prog:=clampi(18-int(16.*przerwij),2,18)
		var wolny:=sznur.slice(0,prog+1)
		var powrot:=sznur.slice(18+int(15*przerwij),37)
		wolny[wolny.size()-1].y+=przerwij*88.
		powrot[0].y+=przerwij*59.
		impasto(wolny,17.1-3.1*j,ton(C,al),ton("ad6223",al),ton(J,al),j*7,.86)
		impasto(powrot,15.2+1.6*j,ton(C,al),ton("d78c37",al),ton(J,al),j+7,.86)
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
	var bestia:=PackedVector2Array()
	for i in range(24):
		var x:=i/23.
		bestia.append(szczeka+Vector2((x-.5)*509.,(-18.+38*sin(x*5+.05*f))*sin(PI*x))*sila)
	olej_po_linii(6,bestia,(404.+37*cos(f*.142)-92.*skok)*sila,zeby)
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
	olej(8,ch,Vector2(87,96)*a,-.25,a)
	for i in range(29):
		var q:=u(g2+r(i)*30,wyrzut+14*r(i))
		sachar(tor(i,q,ch,drop),Vector2(43.,0),3+4*r(47+i),sin(q*PI),i)
	for j in range(3):
		var tr:=PackedVector2Array()
		var prop:=e(wyrzut-18+j*8,h1+j*8)
		for i in range(25):
			var q:=i/24.*prop
			tr.append(tor(j,q,drop,tip.lerp(bark,.44*j))+Vector2(-41,59*sin(6*q+j*2.6))*sin(q*PI))
		var al:=w(wyrzut-24+j*8,wyrzut+j*7,h1+j*8,h1+19+j*8)
		impasto(tr,15+j*6,ton(C,al),ton(O,al),ton(J,al),j,1.74)
		olej(4,tr[24],Vector2(62,115),tr[22].direction_to(tr[24]).angle()-PI*.5,al)
	for i in range(6):
		var q:=i/5.
		var przyrost:=e(h1-14+22.*q,h2+6.*q)
		var poj:=tip.lerp(bark,q)+Vector2(13*sin(6.7*i),15*sin(i*1.8))
		var al:=przyrost*(1.-e(h3-1+5.*q,h3+14+8*q))
		olej(8 if i%2 else 9,poj,Vector2(maxf(115.,zasieg*.62),93.+99*sin(q*PI))*przyrost,k-.47+.43*r(i),al,Vector2(.5,.5),kora(17+i))
		blask(poj,142,87,ton("ffb64c",al*.28*puls(h2+q*7.,8.)))
	# Pęknięcie wewnątrz złoża wędruje od palców do barku, potem fala wraca do bartnika.
	for j in range(3):
		var last:=tip
		for i in range(1,18):
			var q:=i/17.
			var p:=tip.lerp(bark,q)+Vector2(-31+71*r(i+j),43.*sin(j*3.+q*10))*sin(PI*q)
			var l:=w(h2+q*9,h3-3,h3+8,h3+12)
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
		var side:=15.+36.*r(i)
		olej(8 if i%3==0 else 9,x,Vector2(side*.74,side*1.39),i+q*11.,alpha,Vector2(.5,.5),kora(i))
		if i%6==0:blask(x,103,74,ton("fca742",alpha*.32))
	rozprysk(tip,h3,38,172.)
	blask(tip,194,163,ton("fff0b0",puls(h3,5)*.81))
	blask(A("piers"),162,221,ton("ffe598",w(235,249,258,287)*.71))
