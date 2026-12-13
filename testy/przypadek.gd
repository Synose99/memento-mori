extends RefCounted
var bledy: Array = []
func sprawdz(warunek: bool, opis: String) -> void:
	if not warunek:
		bledy.append(opis)

## Świeża walka: 4 bohaterów kontra 4 potwory, stałe ziarno.
func walka(ziarno := 7) -> Bitwa:
	Katalog.wczytaj()
	var d: Array = []
	for id in [1, 2, 3, 4]:
		d.append(Jednostka.new(id))
	var w: Array = []
	for id in [5, 6, 7, 8]:
		w.append(Jednostka.new(id))
	return Bitwa.new(d, w, ziarno)

func jednostka(b: Bitwa, id: int) -> Jednostka:
	for j in b.wszyscy():
		if j.id == id:
			return j
	return null
