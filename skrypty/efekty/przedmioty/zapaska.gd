extends Efekt
## Zapaska Żywii: co rundę leczy całą drużynę.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "runda_start" or not wlasciciel.zyje():
		return
	var bitwa: Bitwa = ctx.bitwa
	var ile: float = float(dane.get("leczy", 5)) + wlasciciel.stat("leczenie") * float(dane.get("z_mocy", 0.3))
	for s in bitwa.zywi(bitwa.sojusznicy(wlasciciel)):
		bitwa.lecz(s, wlasciciel, ile, false)
