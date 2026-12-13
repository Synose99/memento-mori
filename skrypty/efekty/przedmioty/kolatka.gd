extends Efekt
## Kołatka stróża: Perfect w obronie oddaje skupienie.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "obrona_po" and ctx.cel == wlasciciel:
		var n: int = ctx.oceny.count("perfect")
		wlasciciel.sk = minf(wlasciciel.stat("skupienie"), wlasciciel.sk + n)
