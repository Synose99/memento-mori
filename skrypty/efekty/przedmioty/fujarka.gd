extends Efekt
## Fujarka pasterza: błąd połowi Serię zamiast ją zerować.

var przed := 0

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed":
		przed = wlasciciel.seria
	elif z == "czar_po" and wlasciciel.seria == 0 and przed > 0:
		wlasciciel.seria = przed / 2
