extends RefCounted
## Jedna instancja na Obraz. Wywołać po Obraz.ustaw w tej samej klatce.
## Transport pozostaje po stronie gry. Nie oceniamy tu QTE ani nie losujemy celów.
const ZASLONY=[
	preload("res://teatr/obrony/obrona_1.gd"),preload("res://teatr/obrony/obrona_2.gd"),
	preload("res://teatr/obrony/obrona_3.gd"),preload("res://teatr/obrony/obrona_4.gd")
]
var obrony:Array=[]
var _zrodlo:int=0
var _oslona:int=0

func wyczysc() -> void:
	for fx in obrony:
		if is_instance_valid(fx):
			if fx.get_parent():fx.get_parent().remove_child(fx)
			fx.queue_free()
	obrony.clear()
	_oslona=0
	_zrodlo=0

func pokaz(obraz, wariant:Dictionary, tryb:String, f:float, oceny:Array) -> void:
	if obraz.warstwy.is_empty():
		wyczysc()
		return
	var zrodlo=obraz.warstwy[0]
	var czar:Dictionary=obraz.wpis
	var kto:=int(czar.kto)
	var aktywna:bool=tryb=="block" and kto>4 and czar.stan not in ["mur","odnowa","odbicie"] and czar.id!="poludnica_4"
	var obronca:=int(obraz.lewy._id) if aktywna else 0
	if _zrodlo!=zrodlo.get_instance_id() or _oslona!=obronca:
		wyczysc()
		_zrodlo=zrodlo.get_instance_id()
		_oslona=obronca
		if obronca in [1,2,3,4]:
			var karta:=czar.duplicate()
			karta.id="obrona_%d"%obronca
			karta.kto=obronca
			karta.nr=obronca
			for i in range(2):
				var fx=ZASLONY[obronca-1].new()
				fx.szybko=obraz.szybko
				fx.przygotuj(karta,zrodlo._tory,obraz.lewy.position,obraz.prawy.position,i==1)
				fx.z_index=6 if i==1 else -4
				obraz.plotna[i].add_child(fx)
				obrony.append(fx)
	var domyslny:=Color(obraz.KOLORY[(kto-1)*5+int(czar.nr)-1])
	var pigment=wariant.get("pigment",domyslny)
	if pigment is String:pigment=Color.from_string(pigment,domyslny)
	if not pigment is Color:pigment=domyslny
	if obraz.pigment!=pigment:
		obraz.pigment=pigment
		obraz._otoczenie(obraz._pokoj)
	for fx in obraz.warstwy:
		if not wariant.is_empty() or not fx.wariant.is_empty():
			fx.ustaw_wariant(wariant)
			fx._echo_rytu()
	if not obrony.is_empty():
		# _b ataku ma już zbieżne punkty twarzy i piersi. Dla uzdrowienia
		# i dla ruchu zasłony przywracamy anatomiczne punkty obrońcy.
		var a:Dictionary=obraz._punkty(obraz.lewy)
		a.parada=zrodlo._b.get("parada",a.dlon)
		for fx in obrony:
			fx.szybko=obraz.szybko
			fx.ustaw_wariant({"oceny":oceny})
			fx.czas(f,1.,a,zrodlo._a)

# Tylko czary z wynikiem ustalanym przez czar_po potrzebują werdyktu
# w chwili trzeciego kontaktu. Zegar animacji i zegar audio trwają dalej.
static func po_kontaktach(bitwa,akcja:Dictionary,oceny:Array) -> void:
	if not akcja.atak or akcja.widziane<3 or akcja.has("wynik_f01"):return
	for id in akcja.get("wariant",{}).get("augmenty",[]):
		if id in ["latarnia_z_kosci","krolowa_roju","zaduszny_ogien"]:
			akcja.wynik_f01=bitwa.zakoncz(akcja,oceny)
			return

static func podsumowanie(bitwa,akcja:Dictionary,oceny:Array) -> String:
	if not akcja.has("wynik_f01"):
		akcja.wynik_f01=bitwa.zakoncz(akcja,oceny)
	return akcja.wynik_f01

var szyk:=preload("res://teatr/szyk.gd").new()

func pokaz_akcje(obraz,bitwa,akcja:Dictionary,tryb:String,f:float,oceny:Array) -> void:
	pokaz(obraz,szyk.kontekst(obraz,bitwa,akcja,f),tryb,f,oceny)
