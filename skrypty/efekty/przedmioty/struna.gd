extends Efekt
## Struna Striboga: czysty rzut wzmacnia całą drużynę.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z != "czar_po" or ctx.kto != wlasciciel:
		return
	var oceny: Array = ctx.oceny
	if oceny.size() != 4 or oceny.count("perfect") != 4:
		return
	var bitwa: Bitwa = ctx.bitwa
	for s in bitwa.zywi(bitwa.sojusznicy(wlasciciel)):
		s.sk = minf(s.stat("skupienie"), s.sk + float(dane.get("skupienie", 1)))
		bitwa.chron(s, "", float(dane.get("oslona", 10)))
