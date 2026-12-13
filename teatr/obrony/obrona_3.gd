extends "res://teatr/efekty/bartnik.gd"
## Rój wartowników. Stado owija się wokół barykady po elipsach. Fala
## odkształcenia biegnie od środka do skraju grupy po każdym kontakcie.
func maluj() -> void:
	if f<h1-59. or f>h3+67.:return
	var ul:=A("piers")+Vector2(-118,-35)
	var reka:=A("dlon")
	var przed:=reka+Vector2(98,35)
	var srodek:=przed.lerp(A("parada")+Vector2(22,16),e(h1-23,h1-3))
	var wzlot:=w(h1-57,h1-8,h3+1,h3+52)
	var skurcz:=0.
	var przerwa:=0.
	var grom:=0.
	for j in range(3):
		var at:=float(czar.t[4+j])
		var blad:=wynik(j) in ["bad","miss"]
		skurcz+=puls(at+4,4.0)*(.74 if blad else .38)
		grom+=puls(at,3.8)*(.27 if blad else .86)
		if blad:przerwa+=w(at,at+5,at+9,at+17)
	srodek.x+=23.-58.*skurcz
	if not przod:
		blask(ul,134,115,ton("ed9b3b",.48*w(h1-49,h1-28,h1-20,h1)))
		blask(srodek,164,258,ton("4a271b",wzlot*.84))
		blask(srodek+Vector2(24,7),107,246,ton("ef9f32",wzlot*.75))
		blask(Vector2(srodek.x,S.y-3),189,47,ton("d78629",wzlot*(.35+.48*grom)))
	# Przekrój elipsy zwęża się u góry i na dole. Skrzydła pozostają w ruchu.
	for i in range(176):
		var u0:=r(305+i)
		var y:float=2.*(i+.5)/176.-1.
		var faza:=TAU*r(810+i)+f*(.109+.035*r(i+1401))+.91*sin(y*5.+f*.087)
		var blisko:=sin(faza)
		# Rozdział na plany jest przypisany do osobnika przez cały lot.
		if (i%4!=3)!=przod:continue
		var sil:=u(h1-51.+u0*17.,h1-13.+u0*14.)
		var powrot:=e(h3+2.+17.*u0,h3+37.+24.*u0)
		var al:=w(h1-57.+u0*18.,h1-42.+u0*17.,h3+22+13*u0,h3+39.+22*u0)
		if al<.001:continue
		var zgniot:=0.
		for j in range(3):
			var at:=float(czar.t[j+4])
			zgniot+=(puls(at+2+9.*absf(y),3.7)-.38*puls(at+7.+8.*absf(y),4.3))
		var krzywa:=sqrt(maxf(.01,1.-y*y))
		var p:=srodek+Vector2(65.*cos(faza)*krzywa-66.*y*y-34.*zgniot,183.*y+15.*blisko)
		p+=Vector2(9.*sin(.23*f+i*4.),12.*cos(.18*f+i*6.))
		p+=Vector2(-32.*cos(i),signf(y)*121.)*przerwa*exp(-absf(y)*2.1)
		var z:=ul.lerp(p,sil)
		z.y-=sin(sil*PI)*(81.+55.*r(i+152))
		z+=Vector2(21.*cos(faza),44.*blisko)*(1.-sil)
		z.y=maxf(z.y,82.+25.*r(i+727))
		var cel:=ul.lerp(reka,r(i+481))
		z=z.lerp(cel,powrot)+Vector2(154.*sin(4.7*i),141.*y-44.)*sin(powrot*PI)
		z.y=maxf(z.y,63.+24.*r(i+727))
		var v:=Vector2(1.,-.91*(1.-2.*sil)).lerp(Vector2(-sin(faza)+.29,.43*cos(faza)),sil)
		v=v.lerp(Vector2(-1.,1.-powrot),powrot)
		var roz:=3.7+6.*r(i+130)+pow(r(i+291),4.)*6.+1.2*blisko
		if i%12==1:
			var skrzydlo:=v.normalized().orthogonal().rotated(.37*sin(f*.531+i))
			var pioro:=z+skrzydlo*roz
			plama(pioro,roz*.89,roz*.25,ton("ecc484",al*.76),skrzydlo.angle())
		if i%4==0:
			blask(z,roz*3.1,roz*2.0,ton("fbb536",al*(.49+.32*grom)),v.angle())
		pszczola(z,v,roz,i,al)
	if not przod:return
	# Światło łamie się na samych brzegach skrzydeł.
	for j in range(7):
		var lin:=PackedVector2Array()
		for i in range(18):
			var q:float=i/17.
			var y:float=(q-.5)*.8-.67+.22*j
			var kat:=j*1.05+q*3.+f*.123
			lin.append(srodek+Vector2(-60.*y*y+cos(kat)*61.,173.*y+sin(kat)*18.))
		var a:=wzlot*(.24+.32*grom)*(1.-.81*przerwa)
		impasto(lin,5.+r(j)*8.,ton("5c311e",a),ton("ca7528",a),ton("ffe499",a),j,.82)
	blask(srodek,145,129,ton("ffd566",grom*.74))
	for j in range(3):
		var at:=float(czar.t[4+j])
		if wynik(j)=="" or f>at+47.:continue
		if wynik(j) in ["perfect","good"]:_kontra(j,at,wynik(j)=="perfect",srodek)
		else:_rozprosz(j,at,srodek)

func _kontra(j:int,at:float,pelna:bool,o:Vector2) -> void:
	var cel:Vector2=[B("dlon"),B("piers"),B("glowa")+Vector2(-17,11)][j]
	var kon:=at+13.+j
	var s:=1. if pelna else .73
	var zal:=puls(kon+1.,5.8)*s
	blask(cel,144,106,ton("ffbf52",zal*.88))
	var lin:=PackedVector2Array()
	for i in range(22):
		var x:=lerpf(u(at+5,kon+11),u(at,kon),i/21.)
		lin.append(_skok(o,cel,j,x))
	var al:=w(at,at+5,kon-2,kon+10)*s
	impasto(lin,29.,ton("74401a",al*.42),ton("da8931",al*.84),ton("ffe3a7",al*.91),j,1.3)
	for i in range(11):
		var k:=i+j*62
		var q:=u(at+3.*r(k),kon+5.*r(k+78))
		var cel2:=cel+Vector2(41*r(k+236)-18.,47*r(k+741)-24.)
		var p:=_skok(o,cel2,j,q)+Vector2(7.*sin(k),33.*sin(i*4.3+6.*q))*sin(q*PI)
		var po:=e(kon+3.+4.*r(k+78),kon+22.+9.*r(k+1))
		p+=Vector2(-161.+212.*r(k+71),-196.*r(k+72))*po
		var v:=_skok(o,cel2,j,q+.01)-_skok(o,cel2,j,q)
		v=v.rotated(-2.2*po)
		var widac:=w(at,at+3,kon+5,kon+24)*s
		if i<3:blask(p,59.,38.,ton("edb850",widac*.74),v.angle())
		pszczola(p,v,(23. if i==0 else 6.3+8.*r(k+624)),k,widac)
		slad(p-v*1.4,p-v*6.,1.4,ton("ffd692",widac*.52*(1.-q)),k)
	for i in range(18):
		var k:=j*49+i
		var q:=u(kon,kon+13.+r(187+k)*15.)
		var v:=Vector2.from_angle(2.97+(r(k)-.5)*3.94)*(32.+89*r(k+13))
		var p:=cel+v*q+Vector2(0,79*q*q)
		plama(p,10.*(1.-q),1.+1.9*r(k+312),ton("ffbc50",sin(PI*q)*s),v.angle())
	blask(cel,49,33,ton("ffecb4",zal*.85))

func _skok(o:Vector2,cel:Vector2,j:int,q:float) -> Vector2:
	return o.lerp(cel,q)+Vector2(0,sin(PI*q)*(-79.-32.*j+36.*sin(q*4.3+j*2.)))

func _rozprosz(j:int,at:float,p:Vector2) -> void:
	for i in range(23):
		var k:=j*87+i
		var q:=u(at,at+12.+r(k+9)*12.)
		var v:=Vector2(-157.*r(k),-119.+196.*r(k+16))
		var z:=p+q*v+Vector2(0,155*q*q)
		pszczola(z,v.rotated(q*4.),5.+6.*r(k+839),k,sin(PI*q))
