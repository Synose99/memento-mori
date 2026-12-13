extends Efekt
## Gęśle wędrowca: każdy Perfect w rzucie i w obronie daje osłonę.

func reaguj(z: String, ctx: Dictionary) -> void:
	var moje: bool = (z == "czar_po" and ctx.kto == wlasciciel) or (z == "obrona_po" and ctx.cel == wlasciciel)
	if not moje or not wlasciciel.zyje():
		return
	var ile: float = ctx.oceny.count("perfect") * float(dane.get("za_perfect", 3))
	if ile > 0:
		ctx.bitwa.chron(wlasciciel, "", ile)
