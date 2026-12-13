extends Efekt
## Wieniec z krwawnika: leczenie czarem dzieli się z najsłabszym sojusznikiem.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "leczenie" or not ctx.czar or ctx.kto != wlasciciel:
		return
	var bitwa: Bitwa = ctx.bitwa
	var najslabszy: Jednostka = null
	for s in bitwa.zywi(bitwa.sojusznicy(wlasciciel)):
		if s != ctx.cel and (najslabszy == null or s.procent_zycia() < najslabszy.procent_zycia()):
			najslabszy = s
	if najslabszy != null:
		bitwa.lecz(najslabszy, wlasciciel, float(ctx.ile) * float(dane.get("udzial", 0.35)), false)
