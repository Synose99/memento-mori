class_name Staty
extends RefCounted
## Rejestr wszystkich statystyk. Każda ma tu opis działania, a jej wpływ
## na grę sprawdza testy/test_staty.gd: zmiana wartości musi zmienić wynik.
##
## Pola: klucz, nazwa, kategoria, domyślna, min, max, procent, opis.

const KATEGORIE := ["Przetrwanie", "Atak", "Skupienie", "Tempo", "Rytm", "Wyprawa"]

const LISTA := [
	# --- Przetrwanie ---
	["zycie", "Zdrowie", "Przetrwanie", 100, 1, 9999, false, "Maksymalne punkty życia."],
	["regeneracja", "Regeneracja", "Przetrwanie", 0, 0, 200, false, "Zdrowie odzyskiwane na początku każdej własnej tury."],
	["pancerz", "Pancerz", "Przetrwanie", 0, -100, 400, false, "Zmniejsza obrażenia cielesne: obrażenia × 100 / (100 + pancerz)."],
	["hart", "Hart", "Przetrwanie", 0, -100, 400, false, "Zmniejsza obrażenia duchowe: obrażenia × 100 / (100 + hart)."],
	["unik", "Unik", "Przetrwanie", 0, 0, 75, true, "Szansa, że kontakt bez oceny Perfect napastnika chybi. Przy Uniku daje drugą szansę po błędzie."],
	["obrona", "Siła obrony", "Przetrwanie", 0, 0, 85, true, "Dodatkowo zmniejsza obrażenia, które przeszły przez czar obronny."],
	["opor", "Opór", "Przetrwanie", 0, 0, 90, true, "Szansa na odparcie negatywnego stanu."],
	["nieustepliwosc", "Nieustępliwość", "Przetrwanie", 0, 0, 100, true, "Na początku tury szansa na zrzucenie jednego negatywnego stanu."],
	["ciernie", "Ciernie", "Przetrwanie", 0, 0, 200, false, "Obrażenia zwracane napastnikowi za każdy kontakt, który zrani."],
	["przyjmowanie_leczenia", "Przyjmowanie leczenia", "Przetrwanie", 0, -90, 300, true, "Zwiększa całe otrzymywane leczenie."],
	["sila_oslon", "Siła osłon", "Przetrwanie", 0, -90, 300, true, "Zwiększa każdą zdobytą osłonę."],
	["hart_krytyczny", "Twardość", "Przetrwanie", 0, 0, 100, true, "Zmniejsza dodatkowe obrażenia otrzymanych trafień krytycznych."],
	# --- Atak ---
	["moc", "Moc", "Atak", 0, 0, 500, false, "Każdy punkt wzmacnia czar o 1% jego bazowej siły."],
	["obrazenia", "Obrażenia stałe", "Atak", 0, 0, 300, false, "Stała premia do każdego czaru przed redukcją celu."],
	["kryt", "Szansa na krytyk", "Atak", 0, 0, 100, true, "Szansa, że kontakt trafi krytycznie."],
	["sila_kryt", "Siła krytyka", "Atak", 150, 100, 400, true, "Mnożnik obrażeń trafienia krytycznego."],
	["przebicie_p", "Przebicie pancerza", "Atak", 0, 0, 300, false, "Ignoruje tyle pancerza celu."],
	["przebicie_h", "Przebicie hartu", "Atak", 0, 0, 300, false, "Ignoruje tyle hartu celu."],
	["wampiryzm", "Wampiryzm", "Atak", 0, 0, 100, true, "Leczy o część zadanych obrażeń."],
	["precyzja", "Precyzja", "Atak", 0, 0, 100, true, "Odejmuje się od Uniku celu."],
	["egzekucja", "Egzekucja", "Atak", 0, 0, 300, true, "Dodatkowe obrażenia przeciw celom poniżej 40% zdrowia."],
	["rozprysk", "Rozprysk", "Atak", 0, 0, 100, true, "Część obrażeń każdego kontaktu spada na sąsiada celu w szyku."],
	["sila_stanow", "Siła stanów", "Atak", 0, 0, 100, true, "Odejmuje się od Oporu celu przy nakładaniu stanów."],
	# --- Skupienie ---
	["skupienie", "Skupienie", "Skupienie", 9, 0, 40, false, "Maksymalny zapas skupienia na czary."],
	["odnowa_skupienia", "Odnowa skupienia", "Skupienie", 2, 0, 20, false, "Skupienie odzyskiwane na początku własnej tury."],
	["oszczednosc", "Oszczędność", "Skupienie", 0, 0, 100, true, "Szansa, że czar zwróci swój koszt."],
	["przyspieszenie", "Przyspieszenie", "Skupienie", 0, 0, 300, false, "Każde 100 punktów skraca odnowienie czarów o dodatkową turę."],
	# --- Tempo ---
	["szybkosc", "Szybkość", "Tempo", 10, 0, 100, false, "Kolejność w rundzie. Szybsi działają wcześniej."],
	["zryw", "Zryw", "Tempo", 0, 0, 100, true, "Szansa na początku rundy, że postać zadziała przed wszystkimi."],
	# --- Rytm ---
	["wyczucie", "Wyczucie", "Rytm", 0, 0, 120, false, "Poszerza okno Perfect w rzucaniu czarów (ms)."],
	["tolerancja", "Tolerancja", "Rytm", 0, 0, 200, false, "Poszerza okno Good w rzucaniu czarów (ms)."],
	["refleks", "Refleks", "Rytm", 0, 0, 120, false, "Poszerza okna Perfect i Good w obronie (ms)."],
	["opanowanie", "Opanowanie", "Rytm", 0, 0, 100, true, "Zmniejsza utratę mocy za oceny gorsze niż Perfect."],
	["rezonans", "Rezonans", "Rytm", 0, 0, 100, true, "Premia do obrażeń za każdą ocenę Perfect w rzucie."],
	["seria", "Seria", "Rytm", 0, 0, 100, true, "Premia za każdy kolejny czysty rzut (same Perfect), do 5 razy. Błąd zeruje serię."],
	# --- Wyprawa ---
	["leczenie", "Moc leczenia", "Wyprawa", 0, 0, 300, false, "Stała premia do każdego leczenia czarem."],
	["groza", "Groza", "Wyprawa", 0, 0, 200, false, "Ściąga ataki potworów. Wyższa Groza, częściej celem."],
	["szczescie", "Szczęście", "Wyprawa", 0, 0, 300, true, "Więcej złota za każdą wygraną walkę."],
]

static var _indeks: Dictionary = {}

static func _zbuduj() -> void:
	if not _indeks.is_empty():
		return
	for wpis in LISTA:
		_indeks[wpis[0]] = wpis

static func klucze() -> Array[String]:
	var k: Array[String] = []
	for wpis in LISTA:
		k.append(wpis[0])
	return k

static func istnieje(klucz: String) -> bool:
	_zbuduj()
	return _indeks.has(klucz)

static func definicja(klucz: String) -> Array:
	_zbuduj()
	return _indeks.get(klucz, [])

static func nazwa(klucz: String) -> String:
	var d := definicja(klucz)
	return d[1] if d.size() > 0 else klucz

static func opis(klucz: String) -> String:
	var d := definicja(klucz)
	return d[7] if d.size() > 0 else ""

static func domyslne() -> Dictionary:
	var d := {}
	for wpis in LISTA:
		d[wpis[0]] = float(wpis[3])
	return d

static func ogranicz(klucz: String, wartosc: float) -> float:
	var d := definicja(klucz)
	if d.is_empty():
		return wartosc
	return clampf(wartosc, float(d[4]), float(d[5]))

static func format(klucz: String, wartosc: float) -> String:
	var d := definicja(klucz)
	var txt := str(roundi(wartosc))
	if d.size() > 0 and d[6]:
		txt += "%"
	if klucz in ["wyczucie", "tolerancja", "refleks"]:
		txt += " ms"
	return txt
