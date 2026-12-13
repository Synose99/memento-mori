extends Efekt
## Kądziel Mokoszy: czysty rzut skraca odnowienie pozostałych czarów.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "czar_po" or not _czysty(ctx.oceny):
		return
	for nr in wlasciciel.odnowienia.keys():
		if nr != ctx.akcja.nr:
			wlasciciel.odnowienia[nr] = maxi(0, int(wlasciciel.odnowienia[nr]) - 1)

static func _czysty(oceny: Array) -> bool:
	return oceny.size() == 4 and oceny.all(func(o: Variant) -> bool: return o == "perfect")
