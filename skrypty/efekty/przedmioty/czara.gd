extends Efekt
## Czara żywej wody: osłona dla najsłabszego sojusznika co rundę.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "runda_start" or not wlasciciel.zyje():
		return
	var bitwa: Bitwa = ctx.bitwa
	var najslabszy: Jednostka = null
	for s in bitwa.zywi(bitwa.sojusznicy(wlasciciel)):
		if najslabszy == null or s.procent_zycia() < najslabszy.procent_zycia():
			najslabszy = s
	if najslabszy != null:
		bitwa.chron(najslabszy, "", float(dane.get("oslona", 8)))
