extends Efekt
## Żądło szerszenia: trafienie krytyczne rani też sąsiadów celu.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "kontakt_po" or not ctx.wynik.kryt or float(ctx.wynik.obrazenia) <= 0:
		return
	var ile: float = roundf(float(ctx.wynik.obrazenia) * float(dane.get("udzial", 0.4)))
	for s in ctx.bitwa.sasiedzi(ctx.cel):
		ctx.wynik.rozprysk += ctx.bitwa.zran(s, ile, wlasciciel)
