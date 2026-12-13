extends Efekt
## Zwierciadło wróżki: pierwsze trafienie krytyczne w czarze oddaje skupienie.

var uzyte := false

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed":
		uzyte = false
	elif z == "kontakt_po" and ctx.wynik.kryt and not uzyte:
		uzyte = true
		wlasciciel.sk = minf(wlasciciel.stat("skupienie"), wlasciciel.sk + float(dane.get("skupienie", 1)))
