extends SceneTree
## Osobny test warstwy widoku. Dołącz opcję -- --kadry=KATALOG przy uruchomieniu z GL.
var bledy := 0
var katalog := ""
var liczba := 0
var gl := false
const Tla := preload("res://skrypty/szlak_t155/szlak.gd")
const Pole := preload("res://skrypty/widok/pole.gd")
const Detal := preload("res://skrypty/widok/zblizenie.gd")


func _sprawdz(ok: bool, napis: String) -> void:
	if not ok:
		push_error(napis)
		bledy += 1


func _klatka() -> void:
	if gl:
		await RenderingServer.frame_post_draw
	else:
		await process_frame


func _kadr(nazwa: String) -> void:
	if not katalog.is_empty():
		var kod := root.get_texture().get_image().save_png(katalog.path_join(nazwa + ".png"))
		_sprawdz(kod == OK, "Zapis " + nazwa)


func _pokoj(nr: int) -> void:
	var widok := Node2D.new()
	root.add_child(widok)
	var pole := Pole.new()
	var z := Detal.new()
	var nakladka := Control.new()
	widok.add_child(pole)
	widok.add_child(z)
	z.hide()
	widok.add_child(nakladka)
	var w := Wyprawa.new(102+nr)
	w.pokoj = nr
	var b := w.nowa_walka()
	pole.ustaw(b,nr,nakladka)
	Tla.podlacz(widok,pole,z,nr)
	b.rozpocznij()
	pole.odswiez()
	var t = widok.get_node_or_null("SzlakT155")
	_sprawdz(t != null,"Brak sterownika T/155")
	if t == null:
		return
	for i in range(3):
		await _klatka()
	var id := "%02d" % nr
	_sprawdz(t.pokoj.id == id and pole.tlo.texture.resource_path.ends_with(id+".webp"), "Pokój " + id)
	_sprawdz(pole.tlo.material == t.farba and t._plan.get_parent() == pole.tlo, "Pole " + id)
	_sprawdz(pole.aktorzy.size()==8 and pole.cienie.size()==8, "Szyk 4 na 4")
	for postac in pole.aktorzy.values():
		_sprawdz(postac.get_node_or_null("RzutSzlaku") != null and postac.material != null, "Brak rzutu lub oświetlenia")
	var chwila := float(t._czas)
	var pozycja: Vector4 = t._zrodla[0]
	t._process(1.63)
	_sprawdz(t._czas>chwila and not is_equal_approx(pozycja.w, t._zrodla[0].w), "Pogoda " + id)
	if nr==6:
		_sprawdz(absf(pozycja.x-t._zrodla[0].x)>.0001, "Nieruchomy ognik")
	t.ustaw_tryb(2)
	chwila = t._czas
	var stop: Vector4 = t._zrodla[0]
	t._process(3.)
	_sprawdz(t._czas==chwila and t._zrodla[0]==stop, "Pauza tła " + id)
	t.ustaw_tryb(0)
	await _klatka()
	_kadr(id+"-pole")
	# Akcja i zegar gry pochodzą z oryginalnego rdzenia, widok dostaje
	# tę samą fazę ujęcia do porównania różnych pokoi.
	var obrona := nr % 2 == 0
	var kto = b.potwory[(nr/2)%4] if obrona else b.bohaterowie[(nr/2)%4]
	var a: Dictionary = b.start_czaru(kto,1,b.cele(kto)[0])
	var klawisze: Array = a.czar.klawisze if a.atak else a.czar.klawisze_obrony
	var r := Rytm.new(a.czar.t,klawisze,a.atak,b.okna(a),"perfect")
	z.przygotuj(a,r,nr,nr%3==0)
	pole.hide()
	nakladka.hide()
	z.show()
	var f := 108.0
	r.postep(1650.)
	z.klatka(f,1650.,2.15)
	t._process(.8)
	for i in range(3): await _klatka()
	_sprawdz(z.tlo.material==t.farba and t._plan.get_parent()==z.tlo, "Przejście na detal " + id)
	_sprawdz(t._plan.global_scale.is_equal_approx(z.tlo.global_scale*z.tlo.texture.get_size()/Vector2(1600,900)), "Skala detalu " + id)
	_sprawdz(t.sila < .66 and t.sila > .25, "Zbyt intensywny ruch pod QTE")
	_sprawdz(z.obraz.farby.size()==2 and z.obraz.cienie.size()==2, "Liczba aktorów detalu")
	for m in z.obraz.farby:
		var v: Vector3 = m.get_shader_parameter("swiatlo_pokoju")
		_sprawdz(v.is_finite() and v.length()>0., "Światło F01 na zbliżeniu")
	_kadr(id+"-gest")
	var slabsza := float(t.sila)
	z.hide()
	pole.show()
	t._process(.9)
	await _klatka()
	_sprawdz(t._plan.get_parent()==pole.tlo and t.sila>slabsza and t._czas>chwila,"Powrót do pola")
	widok.queue_free()
	await process_frame
	liczba += 1
	print("Pokój ",id," 4x4 / ", "obrona" if obrona else "czar"," / powrót")


func _init() -> void:
	call_deferred("_start")


func _start() -> void:
	gl = DisplayServer.get_name() != "headless"
	for arg:String in OS.get_cmdline_user_args():
		if arg.begins_with("--kadry="):
			katalog = arg.trim_prefix("--kadry=")
	if not katalog.is_empty() and not gl:
		push_error("Kadry wymagają renderera GL")
		quit(2)
		return
	if not katalog.is_empty():
		DirAccess.make_dir_recursive_absolute(katalog)
	Katalog.wczytaj()
	for nr in range(1,11):
		await _pokoj(nr)
	for i in range(3): await process_frame
	print("T155: ",liczba,"/10  błędy: ",bledy)
	quit(0 if bledy==0 and liczba==10 else 1)
