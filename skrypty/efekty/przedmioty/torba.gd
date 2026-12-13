extends Efekt
## Torba zielarki: użycie przedmiotu leczy i oddaje skupienie.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "przedmiot" or ctx.kto != wlasciciel or not wlasciciel.zyje():
		return
	ctx.bitwa.lecz(wlasciciel, wlasciciel, float(dane.get("leczy", 12)), false)
	wlasciciel.sk = minf(wlasciciel.stat("skupienie"), wlasciciel.sk + float(dane.get("skupienie", 1)))
