extends Efekt
## Strzałka piorunowa: trzeci raniący kontakt czaru nakłada Rozbicie.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "kontakt_po" or int(ctx.i) != 2 or float(ctx.wynik.obrazenia) <= 0:
		return
	var cel: Jednostka = ctx.cel
	if not cel.zyje():
		return
	var opor: float = cel.stat("opor") - wlasciciel.stat("sila_stanow")
	if ctx.bitwa.rng.randf() * 100.0 < opor:
		return
	cel.stany.rozbicie = 2
