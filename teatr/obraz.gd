extends "res://teatr/pracownia.gd"
## Obie warstwy obrzędu i sylwetki żyją w układzie świata. Kamerę,
## interfejs, ocenę gestów i czas dostarcza widok bitwy.
const Odruch = preload("res://teatr/odruch.gd")
const Podloze = preload("res://teatr/podloze.gdshader")
const Swiatlo = preload("res://teatr/swiatlo.gdshader")
const Tusz = preload("res://teatr/tusz.gdshader")
const PROGRAMY = [
	preload("res://teatr/efekty/szeptucha.gd"),preload("res://teatr/efekty/guslarz.gd"),
	preload("res://teatr/efekty/bartnik.gd"),preload("res://teatr/efekty/strazniczka.gd"),
	preload("res://teatr/efekty/leszy.gd"),preload("res://teatr/efekty/wodnik.gd"),
	preload("res://teatr/efekty/poludnica.gd"),preload("res://teatr/efekty/zmora.gd")
]

var lewy := Aktor.new()
var prawy := Aktor.new()
var ruch_l := Odruch.new()
var ruch_p := Odruch.new()
var bohater
var wrog
var pokoje: Array
var zaklecia: Array
var tory: Dictionary
var wpis: Dictionary = {}
var cienie: Array = []
var stawy: Array = []
var plotna: Array[SubViewport] = []
var obrazy: Array[Sprite2D] = []
var farby: Array[ShaderMaterial] = []
var warstwy: Array = []
var grunt := Polygon2D.new()
var pigment := Color.WHITE
var _pokoj := -1
var _numer := -1
var _pozycje := {}
var _swiatla: Array = []
var szybko := false

func _ready() -> void:
	pokoje = JSON.parse_string(FileAccess.get_file_as_string("res://teatr/dane/szlak.json")).rooms
	zaklecia = JSON.parse_string(FileAccess.get_file_as_string("res://teatr/dane/czary.json"))
	tory = JSON.parse_string(FileAccess.get_file_as_string("res://teatr/dane/tory.json"))
	for czar in zaklecia:
		czar.t = tory[czar.id].t
	for aktor in [lewy,prawy]:
		var cien := Cien.new()
		cien.z_index = -6
		cien.aktor = aktor
		cienie.append(cien)
		add_child(cien)
		add_child(aktor)
		var echo_p := Powierzchnia.new()
		echo_p.aktor = aktor
		echo_p.z_index = -5
		var material_wody := ShaderMaterial.new()
		material_wody.shader = Tafla
		echo_p.material = material_wody
		stawy.append(echo_p)
		add_child(echo_p)
	for i in range(2):
		var okno := SubViewport.new()
		okno.transparent_bg = true
		okno.size = Vector2i(1600,900)
		okno.disable_3d = true
		okno.gui_disable_input = true
		okno.render_target_update_mode = SubViewport.UPDATE_ONCE
		okno.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(okno)
		plotna.append(okno)
		var sprite := Sprite2D.new()
		sprite.centered = false
		sprite.texture = okno.get_texture()
		sprite.z_index = -3 if i==0 else 4
		var tusz := ShaderMaterial.new()
		tusz.shader = Oleje
		tusz.set_shader_parameter("z_tylu",1.0-i)
		sprite.material = tusz
		sprite.visible = false
		add_child(sprite)
		obrazy.append(sprite)
	grunt.z_index = -7
	grunt.polygon = PackedVector2Array([Vector2(0,572),Vector2(1600,572),Vector2(1600,900),Vector2(0,900)])
	var smugi := ShaderMaterial.new()
	smugi.shader = Podloze
	smugi.set_shader_parameter("dale",plotna[0].get_texture())
	smugi.set_shader_parameter("blizej",plotna[1].get_texture())
	grunt.material = smugi
	grunt.visible = false
	add_child(grunt)
	lewy.position = Vector2(400,735)
	prawy.position = Vector2(1200,735)
	for item in [lewy,prawy]:
		var mat := ShaderMaterial.new()
		mat.shader = Pigment
		mat.set_shader_parameter("postac",true)
		mat.set_shader_parameter("dale",plotna[0].get_texture())
		mat.set_shader_parameter("blizej",plotna[1].get_texture())
		mat.set_shader_parameter("os",item.position)
		mat.set_shader_parameter("przesun",Vector2.ZERO)
		mat.set_shader_parameter("zoom",1.0)
		item.material = mat
		farby.append(mat)
	# Malarskie atlasy i proceduralne końcówki pędzli przygotowujemy raz.
	# Koszt pierwszego napełnienia palety nie zatrzymuje zegara pierwszego czaru.
	var farba := preload("res://teatr/efekty/pedzel.gd").new()
	farba.przygotuj(zaklecia[0],tory[zaklecia[0].id].linie,lewy.position,prawy.position,false)
	farba.free()

func jakosc(lekka: bool) -> void:
	if lekka == szybko:
		return
	szybko = lekka
	var skala := 0.5 if szybko else 1.0
	for i in range(2):
		var okno := plotna[i]
		okno.size = Vector2i(int(1600*skala),int(900*skala))
		okno.canvas_transform = Transform2D(0.0,Vector2.ONE*skala,0.0,Vector2.ZERO)
		if _numer<0:
			okno.render_target_update_mode = SubViewport.UPDATE_ONCE
		var sprite := obrazy[i]
		sprite.scale = Vector2.ONE/skala
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		sprite.material.shader = Tusz if szybko else Oleje
		sprite.material.set_shader_parameter("z_tylu",1.0-i)
		var mat := farby[i]
		mat.shader = Swiatlo if szybko else Pigment
		mat.set_shader_parameter("os",lewy.position if i==0 else prawy.position)
		if not szybko:
			mat.set_shader_parameter("postac",true)
			mat.set_shader_parameter("dale",plotna[0].get_texture())
			mat.set_shader_parameter("blizej",plotna[1].get_texture())
			mat.set_shader_parameter("przesun",Vector2.ZERO)
			mat.set_shader_parameter("zoom",1.0)
	for warstwa in warstwy:
		warstwa.szybko = szybko
	grunt.visible = not szybko and _numer>=0
	if _pokoj>0:
		_otoczenie(_pokoj)

func _otoczenie(room:int) -> void:
	_pokoj = room
	var pokoj: Dictionary = pokoje[room-1]
	var jasnosc := clampf(1.0+(float(pokoj.exposure)-1.21)*0.27,0.90,1.10)
	_swiatla.clear()
	for lampa in pokoj.lights:
		var rgb := Color(lampa.color)
		var z := float(lampa.z)
		var zasieg := float(lampa.range)*810.0
		var barwa := Vector3(rgb.r,rgb.g,rgb.b)
		var poz := Vector2(lampa.x*1600.0,lampa.y*900.0)
		var wplyw: Array[Vector3] = []
		for aktor in [lewy,prawy]:
			var dystans: float = (aktor.position-Vector2(0,313)).distance_squared_to(poz)
			var sila := float(lampa.power)*exp(-dystans/(zasieg*zasieg))
			wplyw.append(barwa*sila*(0.059+z*0.058))
		_swiatla.append([wplyw,float(lampa.speed)*TAU,float(lampa.flicker)])
	for sprite in obrazy:
		sprite.material.set_shader_parameter("powietrze",Color(pokoj.ambient))
		sprite.material.set_shader_parameter("pigment",pigment)
	for mat in farby:
		mat.set_shader_parameter("otoczenie",Color(pokoj.ambient))
		mat.set_shader_parameter("ekspozycja",jasnosc)
		mat.set_shader_parameter("pigment",pigment)
	grunt.material.set_shader_parameter("ekspozycja",jasnosc)
	grunt.material.set_shader_parameter("pigment",pigment)

func _przygotuj(numer:int,hero:int,foe:int,room:int) -> void:
	# Drugi tor IV odpowiada tylko konkretnej parze z pracowni. Dla
	# pozostałych ofiar, Q/E i trybu lekkiego mamy adaptacyjne klipy II.
	var czar: Dictionary = zaklecia[numer] if numer >= 0 else {}
	var pelny := not szybko and numer >= 0
	var iv_l := pelny and int(czar.kto) == hero
	var iv_p := pelny and (int(czar.kto) == foe or int(czar.cel) == foe)
	var zmiana := lewy._id != hero or prawy._id != foe or lewy.rytual != iv_l or prawy.rytual != iv_p
	if zmiana:
		lewy.ustaw(hero, WYS[hero-1], iv_l)
		prawy.ustaw(foe, WYS[foe-1], iv_p)
	if numer == _numer and not zmiana:
		if room != _pokoj:
			_otoczenie(room)
		return
	_numer = numer
	for fx in warstwy:
		fx.get_parent().remove_child(fx)
		fx.queue_free()
	warstwy.clear()
	wpis = {}
	for i in range(2):
		plotna[i].render_target_update_mode = SubViewport.UPDATE_ONCE if numer < 0 else SubViewport.UPDATE_ALWAYS
		obrazy[i].visible = numer >= 0
		stawy[i].visible = false
	grunt.visible = not szybko and numer>=0
	if numer >= 0:
		wpis = zaklecia[numer].duplicate()
		var id := int(wpis.kto)
		bohater = lewy if id<=4 else prawy
		wrog = prawy if id<=4 else lewy
		wpis.cel = wrog._id
		pigment = Color(KOLORY[numer])
		for i in range(2):
			var fx = PROGRAMY[id-1].new()
			fx.szybko = szybko
			fx.przygotuj(wpis,tory[wpis.id].linie,bohater.position,wrog.position,i==1)
			if id == 7:
				fx.portret = wrog._png
				fx.podstawa = wrog._zero
			elif id == 8:
				var p: Array = Aktor.UKLAD[wrog._id-1]
				var rozmiar: Vector2 = wrog._png.get_size()
				fx.portret = wrog._png
				fx.oko_uv = Vector2(p[7]-36,p[8]+14)/rozmiar
				fx.dlon_uv = Vector2(p[3],p[4])/rozmiar
				fx.piers_uv = Vector2(p[11],p[12])/rozmiar
			fx.z_index = 4 if i==1 else -3
			plotna[i].add_child(fx)
			warstwy.append(fx)
	else:
		pigment = Color.WHITE
		for mat in farby:
			mat.set_shader_parameter("energia",Vector3.ZERO)
			mat.set_shader_parameter("cien",0.0)
			mat.set_shader_parameter("odbicie",0.0)
	_otoczenie(room)

func _punkty(aktor) -> Dictionary:
	var p := {}
	for k in PUNTOS:
		p[k] = aktor.position + aktor.punkt(k)
	return p

func _lista(p: Dictionary) -> Dictionary:
	var d := {}
	for k in p:
		var v: Vector2 = p[k]
		d[k] = [v.x,v.y]
	return d

func punkty() -> Dictionary:
	return _pozycje

func ustaw(hero:int,foe:int,who:int,slot:int,f:float,moc:float,czas:float,room:int,tryb:String,reakcje:Array,oceny:Array,zywy:bool,zywy_wrog:bool) -> void:
	var numer := (who-1)*5+slot-1 if who==hero or who==foe else -1
	_przygotuj(numer,hero,foe,room)
	for i in range(2):
		var aktor := lewy if i == 0 else prawy
		var ruch := ruch_l if i == 0 else ruch_p
		var zyje := zywy if i == 0 else zywy_wrog
		if aktor.rytual:
			aktor.poza(wpis, f, aktor._id == who, moc)
			# Śmierć od kontry także wygasza aktora, obrys i cień.
			if not zyje or ruch._smierc:
				ruch.oblicz(aktor._id, {}, f, moc, tryb, reakcje, oceny, czas, zyje)
		else:
			aktor.naloz(ruch.oblicz(aktor._id,wpis,f,moc,tryb,reakcje,oceny,czas,zyje))
	var l := _punkty(lewy)
	var p := _punkty(prawy)
	l.parada = ruch_l.parada(l,wpis,f,tryb,reakcje)
	p.parada = p.piers
	_pozycje = {"hero":_lista(l),"foe":_lista(p)}
	for i in range(2):
		var aktor = lewy if i==0 else prawy
		var alfa := ruch_l.alfa if i==0 else ruch_p.alfa
		aktor.modulate.a = alfa
		cienie[i].modulate.a = alfa
		cienie[i].queue_redraw()
		var swiatlo := Vector3.ZERO
		for z in _swiatla:
			swiatlo += z[0][i]*(1.0+sin(czas*z[1])*z[2])
		farby[i].set_shader_parameter("swiatlo_pokoju",swiatlo)
	if numer>=0:
		_rozegraj(f,moc,l if who==hero else p,p if who==hero else l,tryb,reakcje)

func _rozegraj(f:float,moc:float,a:Dictionary,punkty_celu:Dictionary,tryb:String,reakcje:Array) -> void:
	var t: Array = wpis.t
	var id := int(wpis.kto)
	var z := punkty_celu
	var samoobrona: bool = wpis.stan in ["odbicie","mur","odnowa"] or wpis.id=="poludnica_4"
	var obrona: bool = id>4 and not samoobrona and tryb in ["block","dodge"]
	var oslabienie := 0.0
	if obrona:
		# Dłoń przechwytuje wyłącznie warstwę uderzenia. Stopy, skraj płaszcza
		# i trwałe ślady na ziemi pozostają w fizycznej przestrzeni aktora.
		z = punkty_celu.duplicate()
		var cel_odbicia: Vector2 = punkty_celu.parada
		var dziala := smoothstep(t[4]-14,t[4]-1,f)*(1.0-smoothstep(t[6]+6,t[6]+18,f))
		for k in ["piers","glowa","oko","brzuch"]:
			var v: Vector2 = punkty_celu[k]
			z[k] = v.lerp(cel_odbicia,dziala)
		for j in range(mini(3,reakcje.size())):
			if reakcje[j] in ["block","dodge"]:
				var d := f-float(t[4+j])
				var wygas := smoothstep(0,5,d)*(1.0-smoothstep(8.0,17.0,d)) if j<2 else smoothstep(0,11,d)
				oslabienie = maxf(oslabienie,wygas*(0.62 if tryb=="dodge" else 0.36))
	for fx in warstwy:
		fx.czas(f,moc,a,z)
	var seed := smoothstep(1.0,t[2],f)
	var koniec := 1.0-smoothstep(t[6]+10.0,288.0,f)
	var lot := clampf((f-t[3])/float(t[4]-t[3]),0,1)
	var hit := 0.0
	for i in range(4,7):
		hit += exp(-pow((f-t[i])/4.0,2.0))*(0.62 if i!=6 else 1.0)
	var dx := signf(wrog.position.x-bohater.position.x)
	var klucz := "piers"
	if wpis.stan in ["sen","cisza","slepota"]:
		klucz = "glowa"
	if wpis.stan in ["wiezy","wyrzut","przyciagniecie"]:
		klucz = "stopa"
	var start: Vector2 = a.dlon
	if wpis.id in ["bartnik_4","strazniczka_3","guslarz_5","szeptucha_1","zmora_1"]:
		start = a.rekwizyt.lerp(a.dlon,smoothstep(t[0],t[2],f))
	var cel: Vector2 = z[klucz] if not samoobrona else a.piers+Vector2(dx*143,0)
	var fala: Vector2 = warstwy[0].tor(0,lot,start,cel)
	var sila := smoothstep(t[0]-24.0,t[2]+3.0,f)*(1.0-smoothstep(t[3],t[4],f))
	var kontakt := smoothstep(t[4]-13.0,t[4]+5.0,f)*koniec
	var echo := smoothstep(t[0]-19.0,t[2]+38.0,f)*(1.0-smoothstep(t[6]+28.0,288.0,f)) if id==6 else 0.0
	for warstwa in stawy:
		var aktor = warstwa.aktor
		warstwa.sila = echo*aktor.modulate.a
		warstwa.visible = warstwa.sila>0.004 and not szybko
		if warstwa.visible:
			var plusk := smoothstep(t[3]-32.0,t[4]-4.0,f)*(1.0-smoothstep(t[5],t[6]+24.0,f))
			var zryw := plusk*149.0 if aktor==wrog and wpis.id=="wodnik_1" else 0.0
			warstwa.p = aktor.position+Vector2(zryw,2)
			warstwa.material.set_shader_parameter("klatka",f)
			warstwa.material.set_shader_parameter("sila",warstwa.sila*0.79)
			warstwa.queue_redraw()
	var alfa := (1.0-oslabienie)*(1.0-smoothstep(278.0,288.0,f))
	grunt.material.set_shader_parameter("sila",alfa)
	var rozblysk := Vector3(sila,sin(PI*lot)*0.68,hit+kontakt*0.51)*moc
	for sprite in obrazy:
		sprite.self_modulate = Color(alfa,alfa,alfa,alfa)
		if not szybko:
			sprite.material.set_shader_parameter("reka",start)
			sprite.material.set_shader_parameter("fala",fala)
			sprite.material.set_shader_parameter("cel",cel)
			sprite.material.set_shader_parameter("ruch",rozblysk)
		sprite.material.set_shader_parameter("moc",moc)
	for mat in farby:
		mat.set_shader_parameter("odbicie",echo)
		if not szybko:
			mat.set_shader_parameter("chwila",f)
		mat.set_shader_parameter("reka",start)
		mat.set_shader_parameter("fala",fala)
		mat.set_shader_parameter("cel",cel)
		mat.set_shader_parameter("energia",rozblysk*alfa)
		mat.set_shader_parameter("cien",(0.18*seed+0.41*kontakt)*koniec)
