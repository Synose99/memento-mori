extends RefCounted
## F01 • ruch jednego aktora. Zwraca rzut 2x4 każdej kości przed wpłynięciem
## wag skóry. Zegar i wyniki przychodzą wyłącznie od gospodarza sceny.

class Klip:
	var dane: PackedByteArray
	var czasy := PackedInt32Array()
	var lewa := PackedInt32Array()
	var start: int
	var rozmiar: int

	func _init(sciezka: String) -> void:
		dane = FileAccess.get_file_as_bytes(sciezka)
		if dane.size() < 4:
			push_error("Brakuje klipu " + sciezka)
			return
		var n := dane.decode_u16(0)
		rozmiar = dane.decode_u16(2) * 8
		start = 4 + 2 * n
		if n < 2 or rozmiar < 8 or dane.size() != start + n * rozmiar * 2:
			push_error("Błędna długość klipu " + sciezka)
			return
		for i in range(n):
			czasy.append(dane.decode_u16(4+i*2))
		lewa.resize(289)
		var k := 0
		for i in range(289):
			while k < n - 2 and i >= czasy[k+1]:
				k += 1
			lewa[i] = k

	func poza(f: float, nacisk := 1.0) -> PackedFloat32Array:
		var p := PackedFloat32Array()
		if lewa.is_empty():
			return p
		p.resize(rozmiar)
		f = clampf(f,0,288)
		var i := lewa[floori(f)]
		var t := (f-czasy[i])/float(czasy[i+1]-czasy[i])
		var k := start + i*rozmiar*2
		for j in range(rozmiar):
			var a := dane.decode_s16(k)
			var b := dane.decode_s16(k + rozmiar*2)
			p[j] = lerpf(a,b,t) * nacisk / (16.0 if j%4 == 3 else 32767.0)
			k += 2
		# Słabszy gest tak jak w oryginale. Domieszka macierzy jednostkowej
		# przed ważeniem wierzchołków odpowiada domieszce pozycji spoczynkowej.
		if nacisk < 1:
			for j in range(0,rozmiar,8):
				p[j] += 1.0 - nacisk
				p[j+5] += 1.0 - nacisk
		return p

var alfa := 1.0
var _folder: String
var _id := 0
var _klipy := {}
var _ostatnia := PackedFloat32Array()
var _smierc := false
var _od := 0.0
var _poczatek := 0.0
var _wiek := 0.0
var _drogi := PackedFloat32Array()

func _init(folder := "res://teatr/odruch/") -> void:
	_folder = folder

func _klip(nazwa: String) -> Klip:
	if not _klipy.has(nazwa):
		if _klipy.size() >= 8:
			_klipy.erase(_klipy.keys()[0])
		_klipy[nazwa] = Klip.new(_folder.path_join(nazwa + ".bin"))
	return _klipy[nazwa]

static func _lacz(a: PackedFloat32Array, b: PackedFloat32Array, w: float) -> PackedFloat32Array:
	if w <= 0.0 or a.size() != b.size():
		return a
	if w >= 1.0:
		return b
	for i in range(a.size()):
		a[i] = lerpf(a[i],b[i],w)
	return a

func _oddech(sekundy: float) -> PackedFloat32Array:
	var f := fposmod(sekundy*48.0 + _id*71,288)
	return _klip("oddech_%d" % _id).poza(f)

func _krok(klatka: PackedFloat32Array, f: float) -> void:
	# Cios może przyjść w środku kroku. Przenieś odrzut tam, gdzie obecnie
	# stoi bohater, inaczej pięty ujechałyby w przód na czas nieudanego uniku.
	if _drogi.is_empty():
		_drogi = FileAccess.get_file_as_bytes(_folder.path_join("krok_%d.bin" % _id)).to_float32_array()
	f = clampf(f,0,288)
	var i := mini(floori(f),287)
	var a := i*6
	var delta := PackedVector2Array()
	for j in [0,2,4]:
		delta.append(Vector2(lerpf(_drogi[a+j],_drogi[a+j+6],f-i),lerpf(_drogi[a+j+1],_drogi[a+j+7],f-i)))
	for k in range(0,klatka.size(),8):
		var d := delta[0]
		if k == 16*8 or k == 19*8:
			d = d.lerp(delta[1 if k==16*8 else 2],0.54)
		elif k == 17*8 or k == 20*8:
			d = delta[1 if k==17*8 else 2]
		klatka[k+3] += d.x
		klatka[k+7] += d.y

## Kotwica błysku liczona w tej samej przestrzeni co aktualna dłoń.
## Zmiana linii minięcia między trzema fazami odbywa się płynnie.
func parada(punkty: Dictionary, czar: Dictionary, f: float, tryb: String, reakcje: Array) -> Vector2:
	var srodek: Vector2 = punkty.piers
	if _id>4 or czar.is_empty() or int(czar.kto)<=4 or tryb not in ["block","dodge"]:
		return srodek
	var t: Array = czar.t
	var u := f-float(t[4])
	var w := smoothstep(-21.0,-3.0,u)*(1.0-smoothstep(42.0,56.0,u))
	for i in range(mini(3,reakcje.size())):
		if reakcje[i] == "hit":
			var d := f-float(t[i+4])
			w *= 1.0 - smoothstep(0.0,4.0,d)*(1.0-smoothstep(8.0,15.0,d))
	if tryb == "block":
		var zaslona: Vector2 = punkty.rekwizyt if _id==2 else punkty.dlon
		return srodek.lerp(zaslona+Vector2(12,-5),w)
	var sklon := smoothstep(5.0,15.0,u)*(1.0-smoothstep(23.0,33.0,u))
	if _id == 2 or _id == 4:
		sklon = 1.0 - sklon
	var glowa: Vector2 = punkty.glowa
	var na_wprost := glowa + Vector2(157,50)
	var ponad := glowa + Vector2(26,-97)
	return srodek.lerp(na_wprost.lerp(ponad,sklon),w)

## Siła odbicia po każdym z trzech kontaktów. Podczas narastania zawsze
## zaczyna się od zera, także gdy ocena dotrze 1–2 klatki po trafieniu.
static func odbicie(f: float, t: Array, reakcje: Array, oceny: Array) -> float:
	var w := 0.0
	for i in range(3):
		var d := f-float(t[4+i])
		if d <= 0 or i >= reakcje.size():
			continue
		var ocena: Variant = oceny[i] if i < oceny.size() else null
		var skala := 0.0
		if reakcje[i] == "hit":
			skala = 0.67 if ocena == "bad" else 0.94
		elif reakcje[i] == "block" and ocena == "good":
			skala = 0.14
		if skala > 0:
			var zwolnienie := 1.0 - smoothstep(7.0,17.4,d)
			if i == 2:
				zwolnienie = 1.0 - smoothstep(11.0,29.0,d) if skala < 0.2 else 1.0
			w = maxf(w,skala*smoothstep(0.0,6.0,d)*zwolnienie)
	return w

func _ruch(czar: Dictionary, f: float, moc: float, tryb: String, reakcje: Array, oceny: Array, sekundy: float) -> PackedFloat32Array:
	if czar.is_empty() or f >= 288 or f <= 0:
		return _oddech(sekundy)
	var kto := int(czar.kto)
	var rzuca := kto == _id
	# Zgodnie z obsadą II korekty z QTE kształtują tylko wybrzmienie,
	# nie wolno w klatce oceny zrywać ruchu.
	var t: Array = czar.t
	var poczatek := float(t[3 if rzuca else 4])
	var dawka := 0.16 if rzuca else 0.30 * lerpf(0.38,1.0,smoothstep(t[6],t[6]+13.0,f))
	var wplyw := 1.0-(1.0-clampf(moc,0,1))*smoothstep(poczatek,poczatek+13.0,f)*dawka
	var natywny := _klip("%d_%d_%d" % [_id,kto,int(czar.nr)])
	var naturalny := maxf(1.0-smoothstep(0.0,16.0,f),smoothstep(266.0,288.0,f))
	var poza: PackedFloat32Array
	if _id<=4 and kto>4 and (tryb == "block" or tryb == "dodge") and f > t[4]-56.0:
		# Ciężar przenieś jeszcze przed pierwszym uderzeniem. Kontakty w klipie
		# mają numery 171, 189, 207. Daty w grze pochodzą z konkretnego czaru.
		var u := f-float(t[4])
		var gest := smoothstep(-56.0,-29.0,u)*(1.0-odbicie(f,t,reakcje,oceny))
		var lokalnie := u + 171.0
		var obrona := _klip(("blok_%d" if tryb == "block" else "unik_%d") % _id).poza(lokalnie)
		if gest < 1.0:
			var odrzut := natywny.poza(f,wplyw)
			if tryb == "dodge":
				_krok(odrzut,lokalnie)
			poza = _lacz(odrzut,obrona,gest)
		else:
			poza = obrona
		naturalny = maxf(naturalny,smoothstep(62.0,87.0,u)*gest)
	else:
		poza = natywny.poza(f,wplyw)
	if naturalny > 0.0:
		poza = _lacz(poza,_oddech(sekundy),naturalny)
	return poza

func oblicz(id: int, czar: Dictionary, f: float, moc: float, tryb: String, reakcje: Array, oceny: Array, sekundy: float, zyje: bool) -> PackedFloat32Array:
	if id != _id:
		_id = id
		_smierc = false
		_drogi.clear()
		_ostatnia.clear()
		_klipy.clear()
	if zyje:
		_smierc = false
		alfa = 1.0
		_ostatnia = _ruch(czar,f,moc,tryb,reakcje,oceny,sekundy)
		return _ostatnia
	if not _smierc:
		_smierc = true
		_od = sekundy
		_poczatek = f
		_wiek = 0.0
		if _ostatnia.is_empty():
			_ostatnia = _ruch(czar,f,moc,tryb,reakcje,oceny,sekundy)
	# Po przejściu na ekran wyniku f wraca do zera. Czas osunięcia biegnie
	# w jedną stronę, nawet jeśli ostatnia klatka czaru jest już za nami.
	_wiek = maxf(_wiek,maxf((sekundy-_od)*48.0,f-_poczatek))
	alfa = 1.0 - smoothstep(15.0,45.0,_wiek)
	var osuniecie := _klip("osuniecie_%d" % _id).poza(minf(_wiek,42.0))
	return _lacz(_ostatnia.duplicate(),osuniecie,smoothstep(0.0,12.0,_wiek))

