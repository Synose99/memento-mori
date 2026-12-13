extends Efekt
## Ogólne działanie przedmiotów aktywnych i zużywalnych opisane w JSON.
##
## Cel z pola "cel": "ja" (domyślnie), "sojusznik" albo "wrog". Pole
## "druzyna": true działa na wszystkich żywych sojuszników nosiciela.
## Działania (można łączyć):
##  "leczy": HP (+ "leczenie_skala" × Moc leczenia nosiciela)
##  "skupienie": pkt, "oslona": pkt
##  "stan": klucz stanu nakładany na cel ("stan_sobie": na nosiciela)
##  "oczyszcza": true, zdejmuje negatywne stany
##  "odnowienia": o ile tur skraca odnowienia czarów celu
##  "obrazenia": siła (+ "moc_skala" × Moc nosiciela), "rodzaj": cielesne
##               albo duchowe, "rozprysk_udzial": część na sąsiadów celu
## Specjalne zachowania dostają własny skrypt dziedziczący po tym.

## Czy wskazana postać może być celem (Bitwa.cele_przedmiotu).
func cel_dozwolony(_bitwa, cel) -> bool:
	return cel != null and cel.zyje()

func mozna_uzyc(_bitwa) -> bool:
	return wlasciciel != null and wlasciciel.zyje()

func uzyj(bitwa, cel) -> String:
	var j: Jednostka = wlasciciel
	var cele: Array = [cel if cel != null else j]
	if dane.get("druzyna", false):
		cele = bitwa.zywi(bitwa.sojusznicy(j))
	var suma := {"hp": 0.0, "sk": 0.0, "oslona": 0.0, "rany": 0.0}
	var opis: Array[String] = []
	for t in cele:
		_dzialaj(bitwa, j, t, suma, opis)
	var czesci: Array[String] = []
	if suma.rany > 0: czesci.append("%d obrażeń" % roundi(suma.rany))
	if suma.hp > 0: czesci.append("+%d HP" % roundi(suma.hp))
	if suma.sk > 0: czesci.append("+%d skupienia" % roundi(suma.sk))
	if suma.oslona > 0: czesci.append("+%d osłony" % roundi(suma.oslona))
	for o in opis:
		if not czesci.has(o):
			czesci.append(o)
	if cele.size() > 1:
		czesci.append("cała drużyna")
	return ", ".join(czesci)

func _dzialaj(bitwa, j: Jednostka, t: Jednostka, suma: Dictionary, opis: Array[String]) -> void:
	if dane.has("obrazenia"):
		var sila := float(dane.obrazenia) + float(dane.get("moc_skala", 0.0)) * j.stat("moc")
		var ile: float = bitwa._redukcja(j, t, {"rodzaj": dane.get("rodzaj", "duchowe")}, sila)
		var rany: float = bitwa.zran(t, roundf(ile), j)
		var udzial := float(dane.get("rozprysk_udzial", 0.0))
		if udzial > 0:
			for s in bitwa.sasiedzi(t):
				rany += bitwa.zran(s, roundf(ile * udzial), j)
		suma.rany += rany
	if dane.has("leczy"):
		var ile := float(dane.leczy) + float(dane.get("leczenie_skala", 0.0)) * j.stat("leczenie")
		suma.hp += bitwa.lecz(t, j, ile, false)
	if dane.has("skupienie"):
		var przed := t.sk
		t.sk = minf(t.stat("skupienie"), t.sk + float(dane.skupienie))
		suma.sk += t.sk - przed
	if dane.has("oslona"):
		suma.oslona += bitwa.chron(t, "", float(dane.oslona))
	if dane.get("oczyszcza", false):
		for k in t.negatywne_stany():
			t.stany.erase(k)
		opis.append("oczyszczenie")
	if dane.has("odnowienia"):
		for nr in t.odnowienia.keys():
			t.odnowienia[nr] = maxi(0, int(t.odnowienia[nr]) - int(dane.odnowienia))
		opis.append("odnowienia −%d" % int(dane.odnowienia))
	for pole in ["stan", "stan_sobie"]:
		if dane.has(pole):
			var kto: Jednostka = t if pole == "stan" else j
			var k: String = dane[pole]
			kto.stany[k] = 2 if k in Bitwa.STANY_OBRONNE else 1
			opis.append(Katalog.stan(k).nazwa)
