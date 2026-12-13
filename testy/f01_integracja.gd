extends SceneTree
## Testuj prawdziwy model walki i scenę Zbliżenie bez zmiany zapisu rozgrywki.
const CzaryF01=preload("res://teatr/warianty.gd")
var widok
var wzorzec
var sprawdzenia := 0
var bledy: Array[String] = []
var przypadki := 0
var klatki := 0
var kontakty := 0
var nazwa := ""
var widziane_warianty := {}

class SamoZblizenie extends Node2D:
	var bitwa: Bitwa
	var zblizenie
	func _ready() -> void:
		zblizenie = load("res://skrypty/widok/zblizenie.gd").new()
		add_child(zblizenie)

func _init() -> void:
	_uruchom.call_deferred()

func _sprawdz(ok: bool, co: String) -> void:
	sprawdzenia += 1
	if not ok:
		bledy.append(nazwa + " " + co)
		printerr(bledy.back())

func _uruchom() -> void:
	wzorzec = load("res://testy/przypadek.gd").new()
	if not "--widok" in OS.get_cmdline_user_args():
		widok = SamoZblizenie.new()
		print("SAMO ZBLIZENIE")
	else:
		widok = load("res://skrypty/widok/bitwa_widok.gd").new()
		print("BITWA_WIDOK")
	root.add_child(widok)
	if "--kontrola-hud" in OS.get_cmdline_user_args():
		print("KONTROLA sam BitwaWidok._ready przed pierwszą akcją")
		widok.queue_free()
		await process_frame
		await process_frame
		Node.print_orphan_nodes()
		quit(0)
		return
	widok.zblizenie.visible = true
	await _sprawa(1,1,6,["rozsiew_paproci"])
	await _sprawa(1,2,6,["makowe_pole"])
	await _sprawa(1,2,6,["makowe_pole"],"odporny")
	await _sprawa(2,2,5,["kondukt_widm"])
	await _sprawa(2,3,5,["kruki_do_pary","dwie_dusze"])
	await _sprawa(2,4,6,["cien_za_cien"])
	await _sprawa(2,1,6,["ostatnie_slowo","zaduszny_ogien"])
	await _sprawa(2,1,6,[])
	await _sprawa(3,3,6,["lepki_roj"])
	await _sprawa(3,1,6,["krolowa_roju"])
	await _sprawa(3,5,5,["dlug_z_procentem"])
	await _sprawa(3,4,6,["dym_nad_laka"])
	await _sprawa(4,3,5,["naczynia_na_cudzy_zar","serce_pieca"])
	await _sprawa(2,1,6,["zaduszny_ogien"],"tarcza")
	await _sprawa(2,1,6,["zaduszny_ogien"],"chybienie","miss")
	await _sprawa(1,3,5,["szew_dla_sasiada"])
	await _sprawa(1,4,5,["parzaca_pokrzywa"])
	await _sprawa(1,5,5,["rosa_dla_wszystkich"])
	await _sprawa(1,1,6,["zielnik_pelni","rozsiew_paproci"])
	await _sprawa(2,5,5,["latarnia_z_kosci"])
	await _sprawa(2,5,5,["latarnia_z_kosci"],"przezycie")
	await _sprawa(2,5,5,["latarnia_z_kosci","zaduszny_ogien"],"stara_rana")
	await _sprawa(2,1,6,["zaduszny_ogien"],"zabicie")
	await _sprawa(3,3,6,["lepki_roj"],"opor_sasiada")
	await _sprawa(3,1,6,["krolowa_roju"],"ostatni_zywy")
	await _sprawa(3,1,6,["krolowa_roju"],"brak_celu")
	await _sprawa(3,1,6,["znak_wywiadowczyn"])
	await _sprawa(3,2,5,["wosk_na_dwoje"])
	await _sprawa(4,1,6,["rozzarzone_pekniecie"])
	await _sprawa(4,4,5,["przeprawa_przez_ogien"])
	await _sprawa(4,5,5,["ognisko_domowe"])
	await _sprawa(2,3,5,["dwie_dusze","echo_kurhanu","kruki_do_pary"])
	await _sprawa(2,1,6,["dwie_dusze"],"ostatni")
	for id in [1,2,3,4]:
		await _sprawa(6,1,id,[],"obrona_%d"%id)
	for ocena in ["good","bad","miss"]:
		await _sprawa(6,1,2,[],"obrona_2",ocena)
	await _sprawa(6,1,2,[],"unik")
	await _sprawa(2,1,6,[])
	widok.zblizenie.malatura.wyczysc()
	widok.queue_free()
	await process_frame
	await process_frame
	for klucz in Katalog.augmenty:
		if Katalog.augmenty[klucz].has("wariant"):
			_sprawdz(widziane_warianty.has(klucz), "brak testu " + klucz)
	print("WYNIK przypadki=",przypadki," warianty=",widziane_warianty.size()," klatki=",klatki," kontakty=",kontakty," sprawdzenia=",sprawdzenia," bledy=",bledy.size())
	quit(0 if bledy.is_empty() and przypadki == 42 and kontakty == 126 else 1)

func _sprawa(id: int, nr: int, cel_id: int, aug: Array, tryb := "", ocena := "perfect") -> void:
	nazwa = "%d.%d>%d %s %s %s" % [id, nr, cel_id, str(aug), tryb, ocena]
	var b: Bitwa = wzorzec.walka(13)
	widok.bitwa = b
	var v = widok.zblizenie
	var kto: Jednostka = wzorzec.jednostka(b,id)
	var cel: Jednostka = wzorzec.jednostka(b,cel_id)
	for j in b.wszyscy():
		j.baza.zycie = 9999
		j.hp = 9999
		j.baza.opor = 0
	var efekty: Dictionary = {}
	for klucz in aug:
		var e = kto.dodaj_augment(Katalog.augmenty[klucz])
		efekty[klucz] = e
		match klucz:
			"zielnik_pelni": e.krople = 8
			"echo_kurhanu": e.licznik = 2
			"latarnia_z_kosci":
				cel.hp = 1500
				kto.sk = 3
			"szew_dla_sasiada","ognisko_domowe":
				for s in b.sojusznicy(kto): s.hp = 100
			"krolowa_roju": e.pszczoly = 4
			"serce_pieca": e.zar = 33.0
			"cien_za_cien": cel.stany.wiezy = 2
			"ostatnie_slowo": cel.stany = {"cisza":1, "wiezy":2}
			"naczynia_na_cudzy_zar": cel.oslona = 37
			"dlug_z_procentem": kto.hp = 3333
	match tryb:
		"przezycie":cel.hp=9999
		"stara_rana","zabicie":
			b.nadaj_rane(cel,kto,"zaduszny",11.,2)
			if tryb=="zabicie":cel.hp=1.
		"opor_sasiada":b.sasiedzi(cel)[0].baza.opor=5000
		"brak_celu","ostatni_zywy":
			for j in b.sojusznicy(cel):
				if j!=cel:j.hp=0
			if tryb=="brak_celu":cel.hp=1.
		"ostatni":
			for j in b.sojusznicy(cel):
				if j != cel: j.hp = 0
		"odporny": cel.stany.czujnosc = 1
		"tarcza": cel.oslona = 5000
		"chybienie":
			cel.baza.unik = 1000
			kto.baza.precyzja = 0
	var a := b.start_czaru(kto,nr,cel)
	if not a.atak: b.wybierz_obrone(a,tryb)
	var t: Array = a.czar.t
	var klawisze: Array = a.czar.klawisze if a.atak else a.czar.klawisze_obrony
	var okn := b.okna(a)
	var r := Rytm.new(t,klawisze,a.atak,okn,ocena,false,okn.opanowanie)
	var rng := b.rng.state
	var podsumowanie:=""
	v.przygotuj(a,r,1,false)
	_sprawdz(rng == b.rng.state, "RNG przygotuj")
	var m = v.malatura
	var obrona := tryb.begins_with("obrona_")
	_sprawdz(m.obrony.size() == (2 if obrona else 0), "liczba zasłon")
	_sprawdz(v.obraz.warstwy.size() == 2, "liczba warstw")
	var start: Dictionary = v.obraz.warstwy[0].wariant
	for k in start.get("augmenty", []): widziane_warianty[k] = true
	for k in aug:
		_sprawdz((k in start.get("augmenty", [])) == (tryb != "ostatni"), "aktywność " + k)
	if aug.is_empty():
		_sprawdz(start.is_empty(), "resztki wariantu")
		_sprawdz(m.szyk._osoby.is_empty(), "resztki osób")
	if "kondukt_widm" in aug:
		_sprawdz(start.druzyna.size() == 3 and start.sojusznicy.size() == 2, "cała drużyna")
	if "zielnik_pelni" in aug:
		_sprawdz(start.druzyna.size() == 3 and start.sojusznicy.size() == 1 and start.sasiedzi_celu.size() == 2, "dwie strony jednocześnie")
	if "szew_dla_sasiada" in aug or "wosk_na_dwoje" in aug or "ognisko_domowe" in aug or "rosa_dla_wszystkich" in aug:
		_sprawdz(start.sojusznicy.size() == b.sasiedzi(kto).size(), "liczba sąsiadów")
	if tryb == "ostatni":
		_sprawdz(start.get("drugi_cel") == null and m.szyk._osoby.is_empty(), "bez drugiego celu")
	if "kruki_do_pary" in aug:
		for k in ["kruki_do_pary","dwie_dusze"]:
			var cel2 = efekty[k]._cele[0]
			var pozycja = start.najslabszy if k == "kruki_do_pary" else start.drugi_cel
			_sprawdz(m.szyk._adresy[cel2] == pozycja, "wybrany przez silnik " + k)
	if "dym_nad_laka" in aug:
		_sprawdz(start.zwarcie.size() == 2, "pierwszy szereg")
	if "krolowa_roju" in aug:
		_sprawdz(start.cele_roju.is_empty() and start.pszczoly == 4, "rój")
	if "zaduszny_ogien" in aug:
		_sprawdz(m.szyk._osoby.size() == 3, "przenoszenie płomienia")
	if "makowe_pole" in aug or "rozsiew_paproci" in aug or "lepki_roj" in aug:
		_sprawdz(start.sasiedzi_celu.size() == 2, "sąsiedzi celu")
	if "cien_za_cien" in aug: _sprawdz(start.wiezy, "początkowe więzy")
	if "ostatnie_slowo" in aug: _sprawdz(start.stany == 2, "liczba negatywów")
	if "serce_pieca" in aug: _sprawdz(start.ladunek == 33 and start.oslona_celu == 37, "żar i osłona")
	if "dlug_z_procentem" in aug: _sprawdz(is_equal_approx(start.zdrowie,1./3.), "zdrowie")
	for wsk in [t[3]-8.,t[4]-6.,t[4],t[5],t[6],t[6]+16.,t[6]+34.,286.]:
		var ms: float = wsk*Rytm.KLATKA_MS + .001
		r.postep(ms)
		for wpis in r.zabierz_nowe():
			v.znaki.ocena(wpis)
		var f := r.klatka(ms)
		for i in range(3):
			if i == a.widziane and f >= float(t[4+i]) and (a.atak or r.rozstrzygniety(i,ms)):
				var wynik := b.kontakt(a,i,r.oceny,r.moc)
				v.trafienie(i,wynik)
				kontakty += 1
		CzaryF01.po_kontaktach(b,a,r.oceny)
		if a.widziane<3:_sprawdz(not a.has("wynik_f01"),"rozliczenie przed ostatnim kontaktem")
		if a.has("wynik_f01"):
			podsumowanie=a.wynik_f01
			var przed:=b.rng.state
			var hp_przed:float=cel.hp
			var liczba:int=b.licznik.get("perfect",0)
			CzaryF01.po_kontaktach(b,a,r.oceny)
			_sprawdz(przed==b.rng.state and cel.hp==hp_przed and liczba==b.licznik.get("perfect",0),"powtórzony finisz")
		rng = b.rng.state
		v.klatka(f,ms,ms*.001)
		await process_frame
		klatki += 1
		_sprawdz(b.rng.state == rng, "RNG klatka")
		for fx in v.obraz.warstwy:
			var w: Dictionary = fx.wariant
			if tryb == "ostatni":
				_sprawdz(w.is_empty(), "bez wariantu przy samotnym celu")
				_sprawdz(not fx._odbitki.has("dusza") or not fx._odbitki.dusza.visible,"brak fałszywego echa")
			elif not aug.is_empty():
				_sprawdz(w.trafienia == a.trafienia, "licznik trafień")
				if "echo_kurhanu" in aug and wsk == t[5]:
					_sprawdz(fx._odbitki.has("kurhan") and fx._odbitki.kurhan.visible, "echo kurhanu")
					_sprawdz(fx._odbitki.has("dusza") and fx._odbitki.dusza.visible, "dwie dusze")
				if "makowe_pole" in aug: _sprawdz(w.sen == (a.widziane == 3 and tryb != "odporny"), "moment snu")
				if "rozsiew_paproci" in aug: _sprawdz(w.cisza == (a.widziane == 3), "moment ciszy")
				if "lepki_roj" in aug:
					_sprawdz(w.wiezy == (a.widziane == 3), "moment więzów")
					if a.widziane > 0: _sprawdz(w.przytrzymanie == ocena, "przytrzymanie")
				if a.widziane==3 and "krolowa_roju" in aug:
					_sprawdz(a.has("wynik_f01") and a.has("roj_f01"),"adresy po werdykcie")
					_sprawdz(w.pszczoly==a.roj_f01.size() and w.pszczoly==(0 if tryb=="brak_celu" else 4),"liczba pszczół")
					for j in range(a.roj_f01.size()):
						_sprawdz(w.cele_roju[j]==m.szyk._adresy[instance_from_id(a.roj_f01[j])],"adres żądła")
				if a.widziane==3 and "latarnia_z_kosci" in aug:
					_sprawdz(bool(w.get("egzekucja",false))==(tryb!="przezycie"),"egzekucja w tej samej klatce")
				if a.widziane==3 and tryb in ["stara_rana","zabicie"]:
					_sprawdz(w.get("przeskok",false),"skok do żywego")
					var nowy=instance_from_id(a.skoki_f01[0][1])
					_sprawdz(nowy.stany.has("zaduszny") and m.szyk._adresy[nowy]==w.cel_przeskoku,"adres płomienia")
				if a.widziane==3 and tryb=="opor_sasiada":
					_sprawdz(w.sasiedzi_celu.size()==1,"udany opór sąsiada")
				if "serce_pieca" in aug: _sprawdz(w.ladunek == 33 and w.oslona_celu == 37, "pamięć osłony")
		for fx in m.obrony:
			for i in range(3):
				_sprawdz(fx.wynik(i) == (ocena if f >= t[i+4] else ""), "ocena %d" % i)
	_sprawdz(a.widziane == 3, "trzy kontakty")
	if tryb == "tarcza": _sprawdz(a.trafienia == 3 and a.obrazenia == 0, "osłona pochłania obrażenia")
	if tryb == "chybienie": _sprawdz(a.trafienia == 0, "unik")
	var napis:=CzaryF01.podsumowanie(b,a,r.oceny)
	_sprawdz(podsumowanie.is_empty() or napis==podsumowanie,"niespójny wynik")
	var stan_rng:=b.rng.state
	var licznik:Dictionary=b.licznik.duplicate()
	_sprawdz(CzaryF01.podsumowanie(b,a,r.oceny)==napis and b.rng.state==stan_rng and b.licznik==licznik,"ponowne rozliczenie")
	if "latarnia_z_kosci" in aug: _sprawdz(cel.zyje()==(tryb=="przezycie"),"próg egzekucji")
	if tryb=="obrona_2":
		_sprawdz(kto.stany.has("slepota")== (ocena=="perfect"),"Ślepota po obronie")
		if ocena=="perfect":
			var kolejny:=b.start_czaru(kto,nr,cel)
			b.zakoncz(kolejny,["miss","miss","miss"])
			_sprawdz(not kto.stany.has("slepota"),"Ślepota wygasa po następnej akcji")
	print("KONIEC ",nazwa," dodatkowe=", m.szyk._osoby.size(), " trafienia=", a.trafienia, " odparte=",a.odparte, " stany=", a.stany)
	przypadki += 1
