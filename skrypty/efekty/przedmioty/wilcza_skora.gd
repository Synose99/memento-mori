extends Efekt
## Wilcza skóra: po każdej obronie osłona zależna od Grozy.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "obrona_po" and ctx.cel == wlasciciel and wlasciciel.zyje():
		var ile: float = float(dane.get("oslona", 6)) + wlasciciel.stat("groza") * float(dane.get("z_grozy", 0.3))
		ctx.bitwa.chron(wlasciciel, "", ile)
