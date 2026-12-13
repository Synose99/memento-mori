extends SceneTree
## Prawdziwy teatr gry. Zapis klatek tylko w oznaczonej kopii roboczej.
const Teatr=preload("res://teatr/obraz.gd")
const Zmiany=preload("res://teatr/warianty.gd")
var obraz
var farba=Zmiany.new()
var bledy:=0
var pary:=0
var kontakty:=0
var obrazy:=false
var tlo:=Sprite2D.new()

func _init() -> void:
	call_deferred("_start")

func sprawdz(ok:bool,opis:String) -> void:
	if not ok:
		printerr("F01 ",opis)
		bledy+=1

func _farby() -> void:
	var pedzel=preload("res://teatr/efekty/pedzel.gd")
	for i in range(1,9):
		var farba=pedzel._paleta.get(i)
		sprawdz(farba is CanvasTexture,"brak warstwy oleju %d"%i)
		if farba is CanvasTexture:
			sprawdz(farba.diffuse_texture!=null,"brak farby %d"%i)
			sprawdz(farba.normal_texture!=null and farba.normal_texture.get_size()==Vector2(3762,3762),"brak faktury %d"%i)
	for fx in obraz.warstwy:
		sprawdz(fx.material is ShaderMaterial and fx.material.shader==load("res://teatr/wlosie.gdshader"),"shader włosia")
	if "--pakiet" in OS.get_cmdline_user_args():
		sprawdz(FileAccess.file_exists("res://project.binary"),"to nie wyeksportowany pakiet gry")
		sprawdz(not FileAccess.file_exists("res://testy/f01_komplet.gd"),"testy włączone do eksportu")
	print("F01 FARBY atlasy=",pedzel._paleta.size()," bledy=",bledy)

func _start() -> void:
	obrazy="--plansza" in OS.get_cmdline_user_args() and FileAccess.file_exists("res://.kopia-f01") and DisplayServer.get_name()!="headless"
	obraz=Teatr.new()
	if obrazy:
		tlo.centered=false
		tlo.z_index=-100
		root.add_child(tlo)
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.kadry"))
	root.add_child(obraz)
	await process_frame
	var oceny:=["perfect","good","bad"]
	var reakcje:=["block","block","hit"]
	for lekko in [false,true]:
		obraz.jakosc(lekko)
		for i in range(40):
			var czar:Dictionary=obraz.zaklecia[i]
			var id:=int(czar.kto)
			var pokoj:=1+i%10
			if obrazy and not lekko:
				tlo.texture=load("res://zasoby/tla/%02d.webp"%pokoj)
				tlo.scale=Vector2(1600,900)/tlo.texture.get_size()
			for j in range(4):
				var hero:=id if id<=4 else 1+j
				var foe:=5+j if id<=4 else id
				var blok:bool=id>4 and czar.stan not in ["mur","odnowa","odbicie"] and czar.id!="poludnica_4"
				var tryb:="block" if blok else "cast"
				var w:Dictionary={}
				if j==1:
					w={"augmenty":["dwie_dusze","echo_kurhanu"],"echo":true,"skala":1.4,"pigment":Color("bbb192")}
				for h in range(3):
					var f:float=float(czar.t[4+h])+[.01,3.,15.][h]
					obraz.ustaw(hero,foe,id,int(czar.nr),f,1.,f/48.,pokoj,tryb,reakcje,oceny,true,true)
					farba.pokaz(obraz,w,tryb,f,oceny)
					await process_frame
					if not lekko and i==0 and j==0 and h==0:_farby()
					sprawdz(obraz.warstwy.size()==2,czar.id+" dwa plany")
					sprawdz(obraz.warstwy[0].wariant==w,czar.id+" wariant")
					sprawdz(farba.obrony.size()==(2 if blok else 0),czar.id+" liczba zasłon")
					if blok:
						sprawdz(farba.obrony[1].wynik(h)==oceny[h],czar.id+" wynik QTE")
						sprawdz(farba.obrony[1].A("parada")==obraz.warstwy[0].B("parada"),czar.id+" uderzenie")
						kontakty+=1
					if id in [7,8]:sprawdz(obraz.warstwy[1].portret==obraz.lewy._png,czar.id+" portret")
					if j==1:sprawdz(obraz.warstwy[1]._odbitki.size()==2,czar.id+" dwa echa")
					if j==2:
						for e in obraz.warstwy[1]._odbitki.values():sprawdz(not e.visible,czar.id+" stare echo")
					if obrazy and not lekko and j==2 and h==1:
						await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_jpg("res://.kadry/%02d.jpg"%(i+1),.967)
				pary+=1
				if blok:
					var f2:=float(czar.t[6])+24.
					obraz.ustaw(hero,foe,id,int(czar.nr),f2,1.,f2/48.,pokoj,"dodge",["dodge","dodge","hit"],oceny,true,true)
					farba.pokaz(obraz,{},"dodge",f2,oceny)
					sprawdz(farba.obrony.is_empty(),"zasłona pozostała po uniku")
					await process_frame
	farba.wyczysc()
	obraz.queue_free()
	if not obrazy:tlo.free()
	await process_frame
	sprawdz(pary==320,"pełna macierz")
	sprawdz(kontakty==384,"komplet obron")
	print("F01 KOMPLET pary=",pary," kontakty_obrony=",kontakty," bledy=",bledy)
	quit(0 if bledy==0 else 1)
