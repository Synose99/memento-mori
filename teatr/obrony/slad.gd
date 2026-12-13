extends "res://teatr/efekty/bartnik.gd"
## Jeden Node2D na jeden widoczny stan. Wołający podaje pozycje w układzie
## warstwy efektów i czas w sekundach. Puste id lub alfa 0 czyści rysunek.
var _stan := ""
var _skala_sladu := 1.
var _krycie_sladu := 0.
var _gotowy_slad := false

func pokaz(id:String,stopy:Vector2,piers:Vector2,sekundy:float,skala:float=1.,alfa:float=1.) -> void:
	if alfa<=.003 or skala<=0. or id not in ["znamie","pokrzywa","zaduszny","zaduszny_ogien","zar"]:
		if not _stan.is_empty():
			_stan=""
			queue_redraw()
		return
	if not _gotowy_slad:
		# Znamię czyta domyślną paletę Bartnika. Reszta dobiera własną farbę.
		przygotuj({"kto":3,"nr":1,"id":"slad","t":[0,0,0,0,0,0,0]},[],stopy,piers,true)
		_gotowy_slad=true
	_stan=id
	_skala_sladu=skala
	_krycie_sladu=minf(alfa,1.)
	S=stopy
	T=piers
	f=sekundy*48.
	queue_redraw()

# Między turami nie ma końca ujęcia ani aktywnego toru Blendera.
func _draw() -> void:
	if not _stan.is_empty():
		maluj()

func maluj() -> void:
	var sk:=_skala_sladu
	var a:=_krycie_sladu
	match _stan:
		"znamie":
			_znak(T+Vector2(-7,2)*sk,.39*sk,a)
		"pokrzywa":
			_slad_pokrzywy(S.lerp(T,.105)+Vector2(-15,0)*sk,sk,a)
		"zaduszny","zaduszny_ogien":
			_slad_knotu(T+Vector2(23,31)*sk,sk,a)
		"zar":
			_slad_popiolu(S+Vector2(12,0)*sk,sk,a)

# Liście poruszają się na nieruchomym węźle. Rosa płynie ku końcowi łodygi.
func _slad_pokrzywy(p:Vector2,sk:float,a:float) -> void:
	var ruch:=sin(f*.071)+.34*sin(f*.117)
	var sila:=a*(.79+.18*sin(f*.086))
	var l:=p+Vector2(-23,-10)*sk
	var pr:=p+Vector2(49,-8)*sk
	var ped:=PackedVector2Array()
	for i in range(13):
		var q:=i/12.
		ped.append(l.bezier_interpolate(l+Vector2(7,28)*sk,pr+Vector2(-6,13+2*ruch)*sk,pr,q))
	blask(p,57*sk,36*sk,ton("84b931",.68*sila))
	blask(S-Vector2(7,0)*sk,69*sk,12*sk,ton("a0d438",.52*sila))
	impasto(ped,5.1*sk,ton("1e2111",a),ton("547621",a),ton("b5db4c",sila),471,1.71)
	olej(6,ped[10],Vector2(19,22)*sk,.04+.13*ruch,a,Vector2(.035,.91),Color(.84,1.16,.71),1)
	olej(6,ped[3],Vector2(-23,19)*sk,-.31+.084*ruch,a,Vector2(.035,.91),Color(.91,1.23,.86),1)
	olej(5,p,Vector2(31,35)*sk,.78,a,Vector2(.48,.49),Color(.85,1.19,.67),1)
	var t:=fposmod(.013*f,1.)
	var kropla:=ped[6].lerp(ped[8],t)
	plama(kropla,2.4*sk,1.5*sk,ton("ebfba6",a*sin(PI*t)),-.25)
	blask(kropla,14*sk,10*sk,ton("cfff67",.74*a*sin(PI*t)))

# Zimny wosk z dolnej części tej samej świecy co w Zadusznym ogniu.
# Płomyk ma stałą nasadę i dwie różnie wychylające się warstwy.
func _slad_knotu(p:Vector2,sk:float,a:float) -> void:
	var trzepot:=sin(f*.258)+.39*sin(f*.419-1.)
	var ruch:=sin(f*.091)
	var czub:=p+Vector2(4*trzepot+3*ruch,-30-3.1*trzepot-2*ruch)*sk
	var sila:=a*(.79+.09*trzepot+.08*ruch)
	blask(p-Vector2(0,8)*sk,48*sk,55*sk,ton("579cde",.88*sila))
	olej(2,czub,Vector2(-31,19)*sk,.64+.16*ruch,.39*sila,Vector2(.13,.5),Color(.46,.79,1.32),2)
	if _wycinki.has(29):
		var prost:Rect2=_wycinki[29]
		var wosk:=Rect2(prost.position+prost.size*Vector2(.092,.455),prost.size*Vector2(.547,.54))
		draw_texture_rect_region(_paleta[2],Rect2(p-Vector2(10,1.5)*sk,Vector2(21,15)*sk),wosk,Color(.33,.51,1.14,a))
	for j in range(2):
		var ogien:=PackedVector2Array()
		var kon:=czub if j==0 else p.lerp(czub,.66)+Vector2(-4,0)*sk
		var kier:=1. if j==0 else -.54
		var dol:=p+Vector2(-9*kier,-8)*sk
		var gora:=kon+Vector2((9-3*trzepot)*kier,8)*sk
		for i in range(11):
			ogien.append(p.bezier_interpolate(dol,gora,kon,i/10.))
		var kolor:=Color(.39,.87,2.4,a) if j==0 else ton("afdffd",sila)
		impasto(ogien,(13.-6.*j)*sk,ton("19385a",a),kolor,Color(.95,1.43,2.7,a),392+j,1.26)
	blask(p-Vector2(0,5)*sk,14*sk,20*sk,ton("d8f7ff",.85*sila))

# Żar trzyma się gruntu po przeciwnej stronie niż węzeł pokrzyw.
func _slad_popiolu(p:Vector2,sk:float,a:float) -> void:
	var podmuch:=.64*sin(.121*f)+.36*sin(.284*f)
	var sila:=a*(.76+.18*podmuch+.06*cos(.062*f))
	var rysa:=p-Vector2(5,3)*sk
	blask(p,73*sk,18*sk,ton("e44019",.94*sila))
	olej(7,p,Vector2(71,29)*sk,-.035,a,Vector2(.5,.53),Color(1.13,.72,.64),4)
	blask(rysa,39*sk,16*sk,ton("ff3d1f",sila),-.21)
	olej(2,rysa,Vector2(24,22+5*podmuch)*sk,-.29+.12*podmuch,.79*sila,Vector2(.24,.73),Color(1.34,.54,.39),4)
	blask(rysa,14*sk,5*sk,ton("ffbc50",.9*sila),-.32)
	for j in range(3):
		var q:=fposmod(f*(.015+.009*r(j+63))+r(j+351),1.)
		var pos:=rysa+Vector2(13*j-8+4*sin(4*q+2*j),-q*(17+22*r(63+j)))*sk
		var iskra:=a*sin(PI*q)
		plama(pos,2.3*sk,1.1*sk,ton("ffb342",iskra),-1.18+.5*sin(j+q*7))
		blask(pos,7*sk,6*sk,ton("ff4012",iskra))
