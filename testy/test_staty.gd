extends "res://testy/przypadek.gd"
## Dowód, że każda statystyka ma realny wpływ: dla każdego klucza z
## Staty.LISTA istnieje scenariusz, w którym niska i wysoka wartość dają
## inny wynik. Nowa statystyka bez scenariusza oblewa test.

const POWTORZENIA := 60

func _ustaw(j: Jednostka, klucz: String, v: float) -> void:
	j.baza[klucz] = v

## Zwraca miarę wyniku dla danej wartości statystyki.
func _miara(klucz: String, v: float) -> float:
	var b := walka(11)
	var sz := jednostka(b, 1)   # Szeptucha, dystans, duchowe
	var gu := jednostka(b, 2)   # Guślarz, dystans, duchowe
	var ba := jednostka(b, 3)   # Bartnik, zwarcie, cielesne
	var st := jednostka(b, 4)   # Strażniczka
	var le := jednostka(b, 5)   # Leszy, cielesne
	var zm := jednostka(b, 8)   # Zmora, duchowe
	for j in b.wszyscy():
		j.baza.zycie = 99999
		j.hp = 99999
	match klucz:
		"zycie":
			var j := Jednostka.new(1)
			_ustaw(j, klucz, v)
			return j.stat("zycie")
		"regeneracja":
			_ustaw(sz, klucz, v); sz.hp = 50
			b._start_tury(sz)
			return sz.hp
		"pancerz", "hart", "obrona", "ciernie", "hart_krytyczny":
			var atakujacy := le if klucz == "pancerz" else zm
			_ustaw(st, klucz, v)
			if klucz == "hart_krytyczny":
				_ustaw(atakujacy, "kryt", 100)
			var suma := 0.0
			for k in range(POWTORZENIA):
				atakujacy.odnowienia.clear(); st.oslona = 0
				var hp_napastnika := atakujacy.hp
				var a := b.rozegraj_auto(atakujacy, 1, st, "bad", "obrona_4" if klucz == "obrona" else "unik")
				suma += a.obrazenia if klucz != "ciernie" else hp_napastnika - atakujacy.hp
				st.sk = 9
			return suma
		"unik", "precyzja":
			if klucz == "unik": _ustaw(le, "unik", v)
			else:
				_ustaw(le, "unik", 60); _ustaw(gu, "precyzja", v)
			var suma := 0.0
			for k in range(POWTORZENIA):
				gu.odnowienia.clear(); gu.sk = 9
				suma += b.rozegraj_auto(gu, 1, le, "good").obrazenia
			return suma
		"opor", "sila_stanow":
			if klucz == "opor": _ustaw(st, "opor", v)
			else:
				_ustaw(st, "opor", 80); _ustaw(zm, "sila_stanow", v)
			var ile := 0
			for k in range(POWTORZENIA):
				zm.odnowienia.clear(); st.stany.clear(); st.sk = 0
				b.rozegraj_auto(zm, 1, st, "miss", "unik")
				if st.stany.has("cisza"): ile += 1
			return ile
		"nieustepliwosc":
			_ustaw(sz, klucz, v)
			var zrzucone := 0
			for k in range(POWTORZENIA):
				sz.stany = {"cisza": 5}
				b._start_tury(sz)
				if not sz.stany.has("cisza"): zrzucone += 1
			return zrzucone
		"przyjmowanie_leczenia":
			_ustaw(sz, klucz, v); sz.hp = 100
			return b.lecz(sz, sz, 40)
		"sila_oslon":
			_ustaw(sz, klucz, v)
			return b.chron(sz, "", 40)
		"moc", "obrazenia", "kryt", "sila_kryt", "przebicie_p", "przebicie_h", "rezonans", "egzekucja":
			var napastnik := ba if klucz == "przebicie_p" else gu
			_ustaw(napastnik, klucz, v)
			if klucz == "sila_kryt": _ustaw(napastnik, "kryt", 100)
			if klucz == "egzekucja":
				le.baza.zycie = 1000; le.hp = 300
			var suma := 0.0
			for k in range(POWTORZENIA):
				napastnik.odnowienia.clear(); napastnik.sk = 9
				if klucz == "egzekucja": le.hp = 300
				suma += b.rozegraj_auto(napastnik, 1, le, "perfect").obrazenia
			return suma
		"wampiryzm":
			_ustaw(gu, klucz, v); gu.hp = 100
			b.rozegraj_auto(gu, 1, le, "perfect")
			return gu.hp
		"rozprysk":
			_ustaw(gu, klucz, v)
			var sasiad: Jednostka = b.sasiedzi(le)[0]
			var przed := sasiad.hp
			b.rozegraj_auto(gu, 1, le, "perfect")
			return przed - sasiad.hp
		"skupienie":
			_ustaw(sz, klucz, v); sz.sk = 0
			for k in range(20): b._start_tury(sz)
			return sz.sk
		"odnowa_skupienia":
			_ustaw(sz, klucz, v); sz.sk = 0
			b._start_tury(sz)
			return sz.sk
		"oszczednosc":
			_ustaw(gu, klucz, v)
			var zwrot := 0.0
			for k in range(POWTORZENIA):
				gu.sk = 9; gu.odnowienia.clear()
				b.rozegraj_auto(gu, 2, le, "perfect")
				zwrot += gu.sk
			return zwrot
		"przyspieszenie":
			_ustaw(gu, klucz, v)
			gu.odnowienia = {2: 3}
			b._start_tury(gu)
			return gu.odnowienia[2]
		"szybkosc", "zryw":
			_ustaw(ba, klucz, v)
			var pierwszy := 0.0
			for k in range(POWTORZENIA):
				b.nowa_runda()
				pierwszy += 8 - b.kolejka.find(ba)
			return pierwszy
		"wyczucie", "tolerancja":
			_ustaw(gu, klucz, v)
			var a := b.start_czaru(gu, 1, le)
			var okn := b.okna(a)
			var r := Rytm.new(a.czar.t, a.czar.klawisze, true, okn)
			return ["perfect", "good", "bad"].find(r.jakosc(150 if klucz == "wyczucie" else 260))
		"refleks":
			_ustaw(st, klucz, v)
			var a := b.start_czaru(le, 1, st)
			var okn := b.okna(a)
			var r := Rytm.new(a.czar.t, a.czar.klawisze_obrony, false, okn)
			return ["perfect", "good", "bad"].find(r.jakosc(60))
		"opanowanie":
			_ustaw(gu, klucz, v)
			return b.rozegraj_auto(gu, 1, le, "good").rytm.moc
		"seria":
			_ustaw(gu, klucz, v); gu.seria = 3
			return b.rozegraj_auto(gu, 1, le, "perfect").obrazenia
		"leczenie":
			_ustaw(st, klucz, v); st.hp = 100; st.baza.zycie = 99999
			return b.rozegraj_auto(st, 5, le, "perfect").leczenie
		"groza":
			_ustaw(st, klucz, v)
			var razy := 0
			for k in range(POWTORZENIA * 3):
				if b.plan_si(zm).cel == st: razy += 1
			return razy
		"szczescie":
			var w := Wyprawa.new(5)
			for j in w.druzyna:
				_ustaw(j, klucz, v)
			return w.zloto_za_walke()
	return NAN

func test_kazda_statystyka_ma_wplyw() -> void:
	for wpis in Staty.LISTA:
		var k: String = wpis[0]
		var nisko := float(wpis[4]) if float(wpis[4]) >= 0 else 0.0
		if k == "sila_kryt": nisko = 100.0
		if k == "zycie": nisko = 50.0
		var wysoko := minf(float(wpis[5]), nisko + 80.0)
		if k in ["skupienie", "odnowa_skupienia"]: wysoko = nisko + 6
		if k == "przyspieszenie": wysoko = 200
		var a := _miara(k, nisko)
		var b := _miara(k, wysoko)
		sprawdz(not is_nan(a), "brak scenariusza dla " + k)
		sprawdz(is_nan(a) or a != b, "%s bez wpływu (%s → %s)" % [k, str(a), str(b)])
