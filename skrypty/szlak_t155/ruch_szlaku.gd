extends Node2D
## Drobne sylwety na planie pomiędzy obrazem a polem walki.
## Wszystkie fazy wynikają z czasu pogody. Nie tworzymy węzłów per drobina.
## Układ w pikselach oryginalnego kadru 1600 × 900.

const CZERN := Color("#020409")
const ZAR := Color("#ff983c")
const PIOLUN := Color("#96aba5")
const MIOD := Color("#fad391")
const LOD := Color("#84a5c9")
const KOTWICE := [Vector2(1053,291), Vector2(1027,351), Vector2(989,391)]
var _model := MeshInstance2D.new()
var _siatka := ImmediateMesh.new()
var _otwarta := false


func _ready() -> void:
	_model.name = "Sylwety"
	_model.mesh = _siatka
	add_child(_model)


func _punkt(a: Vector2, c: Color) -> void:
	_siatka.surface_set_color(c)
	_siatka.surface_add_vertex_2d(a)


func _plamka(a: Vector2,b: Vector2,c: Vector2,farba: Color,koniec := 1.0) -> void:
	if not _otwarta:
		_siatka.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		_otwarta = true
	_punkt(a,farba)
	_punkt(b,farba)
	_punkt(c,Color(farba,farba.a*koniec))


func _kreska(p: Vector2,v: Vector2,w: float,farba: Color) -> void:
	var n := v.orthogonal().normalized()*w
	_plamka(p+n,p-n,p+v,farba,0.06)
	_plamka(p+n,p-n,p-v*.46,farba,0.35)


func _obwiednia(x: float, wejscie: float, odlot: float) -> float:
	return smoothstep(0.0,wejscie,x)*(1.0-smoothstep(odlot,1.0,x))


# Tułów, klin ogona, dwa ramiona, ruchomy nadgarstek i wysunięte lotki.
# Sylweta skraca skrzydło w dół, po czym rozpościera je do szybowania.
func _kruk(p: Vector2,k: Vector2,r: float,t: float,faza: float,alfa: float,skret: float) -> void:
	if alfa < .02:
		return
	var normalna := k.orthogonal()
	var cien := Color(CZERN,alfa)
	var brzeg := Color(Color("#78939a"),.39*alfa)
	var rytm := t*(13.9+1.3*sin(faza))+faza*11.3
	var lot := smoothstep(-.72,.07,sin(t*2.35+faza)+.25*sin(t*3.1+faza))
	var ugiecie := sin(rytm)*lot
	var dlugosc := k*r
	var bok := normalna*r
	var przod := p+.61*dlugosc+bok*.06
	var ogon := p-.72*dlugosc
	_plamka(p+bok*.135,p-bok*.136,przod,cien)
	_plamka(p+bok*.135,p-bok*.136,ogon,cien)
	_plamka(ogon+bok*.112,ogon-bok*.106,p-.17*dlugosc,cien)
	_plamka(przod,przod-bok*.115-dlugosc*.19,przod+dlugosc*.16-bok*.048,cien)
	# Przy skręcie widać grzbiet. W profilu oba skrzydła wznoszą
	# się razem, lotki po drugiej stronie ukazują się przed dziobem.
	for strona: int in [-1,1]:
		var flanka := float(strona)
		var zasieg := .28+.24*absf(skret)
		var os := bok*flanka*zasieg
		var skos := dlugosc*flanka*(.49-.12*skret)
		var lokiec := p+os*.28+bok*(ugiecie*.32+.09)-skos*.39
		var dlon := lokiec+os*.29+bok*(sin(rytm-.76)*.35*lot+.14)-skos*.48+dlugosc*.12
		var splot := sin(rytm-1.42)*lot
		var szczyt := dlon+os*.42+bok*(splot*.39-.14)-skos*.87-dlugosc*(.21-.11*splot)
		var nasada := p-dlugosc*.31
		var tyl := dlon-dlugosc*.34
		_plamka(p+dlugosc*.18,nasada,lokiec,cien)
		_plamka(nasada,lokiec,tyl,cien)
		_plamka(lokiec,tyl,dlon,cien)
		_plamka(tyl,dlon,szczyt,cien)
		_plamka(tyl,dlon-dlugosc*.19,szczyt-dlugosc*.17-os*.14,cien,.86)
		if flanka > 0.0:
			_plamka(dlon,dlon-dlugosc*.065,szczyt,brzeg,.1)


func _stado(n: int,t: float,w: float,s: float) -> void:
	if n == 1:
		# Trzy odległości. Przelot nie jest zsynchronizowany z pętlą chmur.
		for i: int in range(7):
			var f := float(i)
			var u := fposmod(t+.54-f*.34,12.7)/6.36
			if u >= 1.0: continue
			var x := 285.+u*900.+f*13.+w*8.
			var y := 304.-154.*u+36.*sin(4.41*f)-30.*sin(u*3.3+f*.42)+4.*sin(4.*t+f)
			var kier := Vector2(1.,-.14-.11*cos(u*3.3+f*.42)).normalized()
			var skala := 10.2+10.*(.5+.5*sin(f*1.63+.21))
			_kruk(Vector2(x,y),kier,skala,t,f,s*_obwiednia(u,.23,.74)*.97,.52+.29*sin(t+f))
	else:
		# Powrót motywu z pierwszej planszy. Ptaki tracą wysokość
		# w ciasnym skręcie, nikną na czarnej tarczy.
		for i: int in range(12):
			var f := float(i)
			var u := fposmod(t*.129-f*.063-.19*sin(f*3.98),1.0)
			var kat := -1.08+4.9*u+.34*sin(f*2.1)
			var radialna := Vector2.from_angle(kat)
			var promien := lerpf(292.,139.,u)+14.*sin(f*3.8+t*1.28)
			var p := Vector2(804.,201.)+radialna*promien
			var k := (-radialna.orthogonal()-.28*radialna).normalized()
			var r := (11.9+3.3*sin(1.63*f))*(1.47-.66*u)
			_kruk(p,k,r,t,f,clampf(1.17*s,0.,1.)*_obwiednia(u,.09,.91),.81*sin(kat))


func _iskry(n: int,t: float,w: float,s: float) -> void:
	var brama := n == 3
	var zrodlo := Vector2(914.,407.) if brama else Vector2(306.,627.)
	for i: int in range(14 if brama else 32):
		var f := float(i)
		var z := .5+.5*cos(f*53.41)
		var cykl := t/(1.59+z*2.57)+f*.61803
		var u := fposmod(cykl,1.0)
		var grupa := .55+.45*sin(floorf(cykl)*7.2+f*2.14)
		var v := 1.0-pow(1.0-u,1.55)
		var p := zrodlo
		p.x += (9. if brama else 66.)*sin(f*2.43)
		p.x += u*(9.*sin(t*3.57+f)+10.*sin(11.*u+f)+w*33.)+u*u*(36. if brama else 155.)
		p.y -= v*(73.+121.*z)*(.77 if brama else 1.0)
		var brzeg := _obwiednia(u,.049,.46)*(.21+.74*grupa)*s
		var linia := Vector2(-1.-u*3.,1.+3.*z)*(1.+z)
		_kreska(p,linia,2.4,Color(ZAR,brzeg*.17))
		_kreska(p,linia*.73,.72+.66*grupa,Color(ZAR.lerp(MIOD,1.-u),brzeg))
	if brama: return
	# Zwęglone łuski, które poryw odrywa od stożka i niesie przy ziemi.
	for i: int in range(19):
		var f := float(i)
		var u := fposmod(t/(3.8+1.4*sin(f*7.7))+f*.494,1.0)
		var z := sin(f*8.15)
		var p := Vector2(379.+z*67.+u*(466.+124.*z)+32.*u*w,602.+z*45.+98.*u)
		p.y -= (86.+29.*z)*sin(PI*u)+18.*sin(12.*u+f)*u
		var v := Vector2.from_angle(.79*sin(t*5.2+f))*(4.+z*2.)
		var kolor := Color("#b18b78") if i%4 == 0 else Color("#100911")
		_kreska(p,v,.75+1.3*absf(cos(7.*t+f)),Color(kolor,s*_obwiednia(u,.2,.62)*(.57+.23*z)))



# Odcinek zerwanej liny przy tylnym słupku kładki. Każde ogniwo
# zachowuje długość. Wiatr dociera później do luźnych włókien.
func _lina(t: float,w: float,s: float) -> void:
	var p := Vector2(984.,138.)
	var ostatni := Vector2(4.,0.)
	var wychylenie := s*(w*.43+.28*sin(2.83*t+.19*sin(4.5*t)))
	for i: int in range(19):
		var u := float(i)/18.
		var kat := .11+wychylenie*(.36+u)+.17*s*sin(4.43*t-u*3.1)*u
		var krok := Vector2(sin(kat),cos(kat))*8.32
		var brzeg := krok.orthogonal()*(.416-.184*u)
		var q := p+krok
		_plamka(p-ostatni,p+ostatni,q-brzeg,Color("#06070b"))
		_plamka(q-brzeg,q+brzeg,p+ostatni,Color("#06070b"))
		var z := smoothstep(.08,.47,u)
		var kolor := Color(Color("#71818a"),(.31+.11*cos(i*2.7))*z)
		_plamka(p+ostatni,q+brzeg,p-ostatni*.25,kolor,.11)
		if i >= 17:
			var v := Vector2(11.*sin(18.*u+4.3*t)*s+w*15.,18.+7.*sin(11.*u))
			_kreska(p,v,1.67,Color("#0c0e0e"))
		ostatni = brzeg
		p = q
	for j: int in range(4):
		var q := p
		var luz := .79*float(j)-1.2
		for i: int in range(4+j):
			var a := .37*luz+s*(wychylenie+.20*sin(4.3*t-.47*i+j))
			var v := Vector2(sin(a),cos(a))*5.3
			_kreska(q,v*1.53,1.27-i*.09,Color("#040607"))
			q += v
	# Rozbryzgi w najbliższym planie. W tle większe krople z desek.
	for i: int in range(26):
		var f := float(i)
		var a := fposmod(t*(.67+.14*sin(23.3*f))+f*.613,1.)
		if a>.22: continue
		var u := a/.22
		var x := fposmod(f*691.51+floorf(t*(.67+.14*sin(23.3*f))+f*.613)*217.16,1588.)
		var miejsce := Vector2(x,680.+113.*(.5+.5*sin(f*61.+x)))
		var odbicie := .19+.24*exp(-absf(x-995.)*.004)
		var kolor := Color(LOD,odbicie*_obwiednia(u,.08,.28)*s)
		for strona: int in [-1,1]:
			var kropla := miejsce+Vector2(strona*10.*u+w*u*3.,-34.*u*(1.-u))
			_kreska(kropla,Vector2(strona*1.6,4.*u-2.),1.16,kolor)
		_kreska(miejsce,Vector2(12.,.1),1.6,Color(kolor,kolor.a*.61))


# W świetle lampy każda ćma ma inny tor, przyspieszenie oraz rytm trzepotu.
func _cmy(t: float,w: float,s: float) -> void:
	var lampa := Vector2(440.,458.)
	for i: int in range(4):
		var f := float(i)
		var u := t*(2.33-.27*f)+f*1.38
		var kat := u+.29*sin(2.28*u+f)
		var os := Vector2.from_angle(kat)
		var lot := Vector2(22.+18.*f,21.+f*8.)*os
		lot += Vector2(14.*sin(2.7*u+f)+12.*w,11.*sin(u*2.16)-22.-5.4*f)
		var p := lampa+lot
		var bok := os*(6.7+f*.87)
		var przod := -bok.orthogonal()
		var mach := .52+.48*sin(t*(32.+f*1.96)+f)
		var cieplo := clampf(1.-lot.length()/138.,0.,1.)
		var kolor := Color(PIOLUN.lerp(MIOD,cieplo),s*(.26+.73*cieplo))
		for strona: int in [-1,1]:
			var v := bok*float(strona)*(.17+.85*mach)
			_plamka(p-przod*.36,p+v+przod*.17,p+v*.54+przod*.57,kolor,.59)
			_plamka(p-przod*.62,p+v*.76-przod*.25,p,Color(kolor,kolor.a*.61))
		_kreska(p,przod*.69,.88,Color(CZERN,s*.81))
	for i: int in range(11):
		var f := float(i)
		var u := fposmod(f*.31+.24*t,1.)
		var p := lampa+Vector2(33.*sin(3.21*f+3.*u)+w*u*46.,20.-93.*u)
		_kreska(p,Vector2(.6,2.3),.95,Color(MIOD,.48*s*_obwiednia(u,.32,.6)))


func _osuwisko(t: float,s: float) -> void:
	# Fala z otchlan.gdshaderinc dociera do urwiska po około trzech sekundach.
	for i: int in range(21):
		var f := float(i)
		var grupa := i%3
		var a := fposmod(t-3.18-f*.052,6.8)
		if a > 1.71: continue
		var u := a/(1.27+.25*sin(f*4.8))
		var p: Vector2 = KOTWICE[grupa]
		p += Vector2(-a*(63.+36.*sin(f*2.07)),u*u*295.-12.*a)
		var alfa := s*smoothstep(0.,.11,a)*(1.-smoothstep(532.,620.,p.y))
		var r := 1.8+4.9*pow(.5+.5*sin(5.41*f),3.)
		var v := Vector2.from_angle(1.54*f+a*(3.1+f*.28))*r
		var d := v.orthogonal()*.74
		_plamka(p+v,p-d,p-v*.65,Color(CZERN,alfa))
		_plamka(p+v,p+d,p-v*.65,Color(LOD,alfa*.42),.2)
		_kreska(p,Vector2(4.,-8.-u*19.),r*.75,Color(LOD,alfa*.12))


func rysuj(n: int,t: float,podmuch: float,sila: float) -> void:
	if _otwarta:
		_siatka.clear_surfaces()
		_otwarta = false
	match n:
		1,10: _stado(n,t,podmuch,sila)
		3,4: _iskry(n,t,podmuch,sila)
		5: _lina(t,podmuch,sila)
		7: _cmy(t,podmuch,sila)
		9: _osuwisko(t,sila)
	if _otwarta:
		_siatka.surface_end()
