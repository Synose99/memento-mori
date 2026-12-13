extends Efekt
## Kolczasty kożuch: każdy odparty kontakt rani napastnika.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "obrona_po" or ctx.cel != wlasciciel or int(ctx.odparte) <= 0:
		return
	var napastnik: Jednostka = ctx.kto
	if napastnik.zyje():
		var ile: float = (float(dane.get("kolce", 8)) + wlasciciel.stat("ciernie") * 0.5) * int(ctx.odparte)
		ctx.bitwa.zran(napastnik, roundf(ile), wlasciciel)
