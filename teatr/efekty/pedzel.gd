extends Node2D
## Pędzle i rzuty torów Blendera. Wszystkie punkty w układzie świata.
var szybko := false
static var _trojkaty := {}

func _mniej(pts:PackedVector2Array) -> PackedVector2Array:
	var n := pts.size()
	if n<10:
		return pts
	var probki := maxi(6,ceili(n*0.36))
	var nowe := PackedVector2Array()
	nowe.resize(probki)
	for j in range(probki):
		nowe[j] = pts[roundi(j*float(n-1)/(probki-1))]
	return nowe

var przod: bool = false
var f: float = 0.0
var moc: float = 1.0
var d: float = 1.0
var S: Vector2
var T: Vector2
var nr: int
var kto: int
var czar: Dictionary
var g1: float
var g2: float
var chwyt: float
var wyrzut: float
var h1: float
var h2: float
var h3: float
var _a: Dictionary
var _b: Dictionary
var _tory: Array
static var _tusze: Dictionary = {}
static var _szum: PackedFloat32Array = PackedFloat32Array()

func przygotuj(wpis: Dictionary, linie: Array, source: Vector2, dest: Vector2, blisko: bool) -> void:
	czar = wpis
	kto = int(wpis.kto)
	nr = int(wpis.nr)
	przod = blisko
	S = source
	T = dest
	d = signf(T.x-S.x)
	_tory = linie
	g1 = wpis.t[0]
	g2 = wpis.t[1]
	chwyt = wpis.t[2]
	wyrzut = wpis.t[3]
	h1 = wpis.t[4]
	h2 = wpis.t[5]
	h3 = wpis.t[6]
	if _szum.is_empty():
		var los := RandomNumberGenerator.new()
		los.seed = 1588967
		for i in range(8192):
			_szum.append(los.randf())
		for j in range(5):
			_przygotuj_pigment(j)
	_grunt()

func czas(klatka: float, sila: float, a: Dictionary, b: Dictionary) -> void:
	f = klatka
	moc = sila
	_a = a
	_b = b
	queue_redraw()

func A(nazwa: String) -> Vector2:
	return _a.get(nazwa,S)
func B(nazwa: String) -> Vector2:
	return _b.get(nazwa,T)
func r(i: int) -> float:
	return _szum[i & 8191]
func u(a: float,b: float) -> float:
	return clampf((f-a)/(b-a),0.0,1.0) if a!=b else float(f>=a)
func e(a: float,b: float) -> float:
	var q:=u(a,b)
	return q*q*(3.0-2.0*q)
func w(a: float,b: float,c: float,z: float) -> float:
	return e(a,b)*e(z,c)
func puls(at: float,width: float) -> float:
	return exp(-pow((f-at)/maxf(0.001,width),2.0))
func ton(hex: String, alfa: float=1.0) -> Color:
	return Color(Color.from_string(hex,Color.WHITE),clampf(alfa,0,1))

func tor(i: int,q: float,start: Vector2,koniec: Vector2) -> Vector2:
	var line: Array=_tory[posmod(i,3)]
	var x:=clampf(q,0,1)*(line.size()-1)
	var j:=mini(int(x),line.size()-2)
	var aa: Array=line[j]
	var bb: Array=line[j+1]
	var k:=x-j
	var proportion:=clampf(start.distance_to(koniec)/720.0,0.12,1.15)
	var side:=lerpf(aa[2],bb[2],k)
	return start.lerp(koniec,lerpf(aa[0],bb[0],k))+Vector2(d*side*0.18,lerpf(aa[1],bb[1],k)-side*0.22)*proportion

func _przygotuj_pigment(j: int) -> void:
	var size_px:=128 if j==0 else 96
	var data:=Image.create(size_px,size_px,false,Image.FORMAT_RGBA8)
	for y in range(size_px):
		var v: float=(y+0.5)*2.0/size_px-1.0
		for x in range(size_px):
			var q: float=(x+0.5)*2.0/size_px-1.0
			var bristle:=v*66.0+1.6*sin(q*2.7+j)+0.4*sin(q*14+v*7)
			var hue:=r(int(bristle*1.1)+590*j)
			var stain:=r(x+57*y+300*j)
			var a: float
			if j==0:
				a=pow(maxf(0.0,1.0-sqrt(q*q+v*v)),2.35)
			elif j==1:
				a=clampf((1.0-q*q-v*v)*3.1,0,1)
			else:
				var flow:=v+0.055*sin(q*3.1+j*2)+0.023*sin(bristle)
				var edge:=1.0-pow(absf(q),1.85+0.18*j)-flow*flow
				a=clampf((edge+0.3*(hue-0.64)+0.1*(stain-0.6))*5.0,0,1)*(0.59+0.3*hue+0.11*stain)
			var l:=1.0 if j<2 else 0.76+hue*0.16+stain*0.08
			data.set_pixel(x,y,Color(l,l,l,a))
	data.generate_mipmaps()
	_tusze[j]=ImageTexture.create_from_image(data)

func _odcisk(j: int,p: Vector2,rx:float,ry:float,kolor: Color,kat: float) -> void:
	if kolor.a<=0.003 or rx<=0.025 or ry<=0.025:
		return
	draw_set_transform(p,kat)
	draw_texture_rect(_tusze[j],Rect2(-rx,-ry,2*rx,2*ry),false,kolor)
	draw_set_transform(Vector2.ZERO)

func plama(p:Vector2, rx:float, ry:float, kolor:Color, kat:float=0.0) -> void:
	_odcisk(2,p,rx,ry,kolor,kat)

func blask(p:Vector2, rx:float, ry:float, kolor:Color, kat:float=0.0) -> void:
	_odcisk(0,p,rx,ry,kolor,kat)

func slad(a:Vector2,b:Vector2,grubosc:float,kolor:Color,ziarno:int=0) -> void:
	if kolor.a<=0.003 or grubosc<=0.02:
		return
	var diff:=b-a
	var norm:=diff.length()
	if grubosc<1.6:
		draw_line(a,b,Color(kolor,kolor.a*minf(1,grubosc*1.4)),maxf(0.65,grubosc),true)
	else:
		_odcisk(2+posmod(ziarno,3),a+diff*0.5,norm*0.59+grubosc*0.14,grubosc*0.61,kolor,diff.angle())

func pas(pts:PackedVector2Array,grubosc:float,kolor:Color,ziarno:int=0) -> void:
	if szybko:
		pts = _mniej(pts)
	if kolor.a<=0.003 or grubosc<0.015 or pts.size()<2:
		return
	var total:=pts.size()-1
	if grubosc<1.35:
		draw_polyline(pts,Color(kolor,kolor.a*minf(1.0,grubosc*1.5)),maxf(0.58,grubosc),true)
		return
	var boki:=PackedVector2Array()
	for i in range(pts.size()):
		var norm:Vector2=(pts[mini(i+1,total)]-pts[maxi(0,i-1)]).orthogonal().normalized()
		var weight:float=0.10+0.90*sqrt(maxf(0,sin(PI*i/total)))
		var edge:Vector2=norm*weight*grubosc*(0.428+0.144*r(52*i+ziarno)+.032*sin(.62*i+ziarno))
		boki.append(pts[i]+edge)
		boki.append(pts[i]-edge)
	# Pasmo budowane z dwóch trójkątów na odcinek. Krzyżowanie nici nie zaburza obrysu.
	var indeksy:=PackedInt32Array()
	var barwy:=PackedColorArray()
	var uv:=PackedVector2Array()
	for i in range(pts.size()):
		var k:=i*2
		if i<total:
			indeksy.append_array(PackedInt32Array([k,k+1,k+2,k+1,k+3,k+2]))
		var col:=kolor*(0.85+0.15*r(ziarno+17*i))
		barwy.append(col)
		barwy.append(kolor)
		var xx:=0.028+0.944*i/total
		uv.append(Vector2(xx,0.045))
		uv.append(Vector2(xx,0.955))
	var tusz:Texture2D=_pigmenty[posmod(ziarno,4)]
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indeksy,boki,barwy,uv,PackedInt32Array(),PackedFloat32Array(),tusz.get_rid())
	
func farba(plik:String, prostokat:Rect2, p:Vector2, rozmiar:Vector2, kat:float, kolor:Color, pivot:Vector2=Vector2(0.5,0.5)) -> void:
	if kolor.a<=0.003 or absf(rozmiar.x)<0.02 or absf(rozmiar.y)<0.02:
		return
	if not _tusze.has(plik):
		_tusze[plik]=load("res://teatr/plotno/"+plik+".png")
	draw_set_transform(p,kat,rozmiar.sign())
	var roz:=rozmiar.abs()
	draw_texture_rect_region(_tusze[plik],Rect2(-roz*pivot,roz),prostokat,kolor)
	draw_set_transform(Vector2.ZERO)

func maluj() -> void:
	pass

func _draw() -> void:
	if _a.is_empty() or f<=0.0 or f>=288.0:
		return
	maluj()

## Impast. Światło biegnie w poprzek pasma, a faktura przywiera do malowanej materii.
static var _paleta:Dictionary={}
static var _wycinki:Dictionary={}
static var _pigmenty:Dictionary={}

func _grunt() -> void:
	for i in range(1,9):
		if _paleta.has(i):continue
		var farby:Texture2D=load("res://teatr/plotno/olej%d.png"%i)
		if farby==null:continue
		_paleta[i]=farby
		var px:PackedInt32Array=[0,418,836,1254]
		var py:PackedInt32Array=[0,418,836,1254]
		match i:
			1:
				px[2]=827
				py[2]=822
			3:
				px[1]=415
				px[2]=834
				py[1]=391
				py[2]=782
			4:px[1]=413
			7:py[2]=834
			8:py[2]=810
		for j in range(9):
			var u1:=j%3
			var v1:=floori(j/3.)
			var poczatek:=Vector2(px[u1],py[v1])
			var koniec:=Vector2(px[u1+1],py[v1+1])
			var region:=Rect2(poczatek+Vector2.ONE*1.5,koniec-poczatek-Vector2.ONE*3)
			_wycinki[10*i+j+1]=region
	if not _pigmenty.is_empty():return
	# Ślad czterech płaskich pędzli, zaschnięty brzeg i prześwity gruntu.
	for k in range(4):
		var data:=Image.create(256,96,false,Image.FORMAT_RGBA8)
		for y in range(96):
			var pos:=y/96.
			var hairs:=r(y+147*k)
			for x in range(256):
				var t:=x/255.
				var q:=pos+sin(t*12+k+pos*6)*.021+.019*sin(t*5.+pos*11.)
				var ln:=int(100*q)
				var bristle:=r(ln+147*k)
				var dry:=r(ln+10*k+1465)
				var grain:=r(x+451*y+k*481)
				var gleam:=smoothstep(.08,.84,cos(14.*q+3.*k+2.*t)*.65+bristle*.67)
				var gap:=clampf(8.*(minf(q,1.-q)-.16*dry)+.43,0.,1.)
				var flow:=minf(t+.037*sin(q*30),1.0-t+.03*sin(q*34+1))
				var edge:=smoothstep(-.046,.008,flow-.084*dry-.06*hairs)
				var a:float=gap*edge*clampf(.61+dry*.24+bristle*.28+.105*grain,0.,1.)
				var v:=.71+bristle*.123+hairs*.066+gleam*.084+grain*.045
				data.set_pixel(x,y,Color(v,v*(.94+.06*hairs),v*(.94+.07*grain),a))
		data.generate_mipmaps()
		_pigmenty[k]=ImageTexture.create_from_image(data)

func olej(indeks:int,p:Vector2,rozmiar:Vector2,kat:float,alfa:float,pivot:Vector2=Vector2(.5,.5),tint:Color=Color.WHITE,z_kogo:int=0) -> void:
	if alfa<.002 or absf(rozmiar.x)<.12 or absf(rozmiar.y)<.12:return
	var id:=z_kogo if z_kogo else kto
	if not _wycinki.has(id*10+indeks):return
	var tekst:Texture2D=_paleta[id]
	var region:Rect2=_wycinki[id*10+indeks]
	var roz:=rozmiar.abs()
	draw_set_transform(p,kat,rozmiar.sign())
	draw_texture_rect_region(tekst,Rect2(-roz*pivot,roz),region,Color(tint,clampf(tint.a*alfa,0.,1.)))
	draw_set_transform(Vector2.ZERO)

func _trasa(wierzcholki:PackedVector2Array,uv:PackedVector2Array,kolory:PackedColorArray,licznik:int,ile:int,papier:Texture2D) -> void:
	var klucz := licznik*1024+ile
	var indeksy: PackedInt32Array
	if _trojkaty.has(klucz):
		indeksy = _trojkaty[klucz]
	else:
		indeksy = PackedInt32Array()
		indeksy.resize((licznik-1)*(ile-1)*6)
		var ii:=0
		for i in range(licznik-1):
			for h in range(ile-1):
				var a:=i*ile+h
				indeksy[ii]=a
				indeksy[ii+1]=a+1
				indeksy[ii+2]=a+ile
				indeksy[ii+3]=a+ile
				indeksy[ii+4]=a+1
				indeksy[ii+5]=a+ile+1
				ii+=6
		_trojkaty[klucz] = indeksy
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),indeksy,wierzcholki,kolory,uv,PackedInt32Array(),PackedFloat32Array(),papier.get_rid())

func olej_po_linii(indeks:int,pts:PackedVector2Array,szer:float,alfa:float,poziom:bool=true,tint:Color=Color.WHITE,z_kogo:int=0) -> void:
	if szybko:
		pts = _mniej(pts)
	var n:=pts.size()
	if n<2 or absf(szer)<.02 or alfa<=.002:return
	var id:=z_kogo if z_kogo else kto
	if not _wycinki.has(id*10+indeks):return
	var tekst:Texture2D=_paleta[id]
	var region:Rect2=_wycinki[id*10+indeks]
	var pix:=tekst.get_size()
	var p:=PackedVector2Array()
	var uv:=PackedVector2Array()
	var col:=PackedColorArray()
	col.append(Color(tint,clampf(tint.a*alfa,0.,1.)))
	var ost:=Vector2.UP
	for i in range(n):
		var q:float=i/float(n-1)
		var prev:=maxi(0,i-1)
		var next:=mini(n-1,i+1)
		var normal:Vector2=(pts[next]-pts[prev]).normalized().orthogonal()
		if normal.is_zero_approx():normal=ost
		ost=normal
		for j in range(2):
			p.append(pts[i]+normal*(.5-j)*szer)
			var v:=Vector2(q,j) if poziom else Vector2(j,1.-q)
			uv.append((region.position+v*region.size)/pix)
	_trasa(p,uv,col,n,2,tekst)

func impasto(pts:PackedVector2Array,szer:float,ciemny:Color,sredni:Color,jasny:Color,ziarno:int=0,skret:float=0.) -> void:
	if szybko:
		pts = _mniej(pts)
	var n:=pts.size()
	if n<2 or absf(szer)<.03 or maxf(maxf(ciemny.a,sredni.a),jasny.a)<.003:return
	if absf(szer)<2.5:
		pas(pts,absf(szer),jasny.lerp(sredni,.56),ziarno)
		return
	var ws:=PackedVector2Array()
	var uv:=PackedVector2Array()
	var barwy:=PackedColorArray()
	var a:=r(ziarno+385)*6.283
	var b:=r(ziarno+177)
	var pol:=.49*szer
	var poprz:=Vector2.UP
	var stopnie:=4 if szybko else 7
	var length:=float(n-1)
	var flip:float=-1. if ziarno%3==2 else 1.
	for i in range(n):
		var x:=float(i)/length
		var os:Vector2=(pts[mini(i+1,n-1)]-pts[maxi(0,i-1)]).normalized().orthogonal()
		if os.is_zero_approx():os=poprz
		poprz=os
		var iq:=sin(x*PI)
		var nacisk:=minf(1.,.083+pow(maxf(iq,0.),.54+.19*b)) if n>2 else .8
		var brzeg:=.87+.081*sin(x*12+a)+.13*r(ziarno*47+i)
		var obrys:=pol*nacisk*brzeg*flip
		var rolling:=sin(x*(3.52+skret*2.7)+a+f*.023*skret)
		var blik:=clampf(.33+.20*rolling+.089*sin(x*14.+b*5.),.17,.71)
		var jasnosc:=clampf(.52+.39*rolling+.2*os.y*flip+.14*r(ziarno+17*i),.12,1.)
		var tlo:=sredni.lerp(ciemny,.13+.27*(1.-iq))
		var swiatlo:=sredni.lerp(jasny,jasnosc)
		var pigmenty:Array[Color]=[ciemny.lerp(sredni,.51),sredni.lerp(jasny,.26),swiatlo,jasny.lerp(swiatlo,.81),tlo,ciemny,ciemny.lerp(sredni,.26)]
		var rozklad:PackedFloat32Array=PackedFloat32Array([0.,blik*.61,blik,blik+.06,.52+blik*.35,.84+blik*.09,1.])
		for j in range(stopnie):
			var ktory:=j*2 if szybko else j
			var y:=rozklad[ktory]
			ws.append(pts[i]+os*obrys*(1.-2.*y))
			uv.append(Vector2(x,y))
			barwy.append(pigmenty[ktory])
	_trasa(ws,uv,barwy,n,stopnie,_pigmenty[posmod(ziarno,4)])
