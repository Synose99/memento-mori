extends Efekt
## Kieł strzygi: zabicie wroga leczy nosiciela.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "zabicie" and ctx.kto == wlasciciel and wlasciciel.zyje():
		var ile: float = wlasciciel.stat("zycie") * float(dane.get("ulamek", 0.15))
		ctx.bitwa.lecz(wlasciciel, wlasciciel, ile, false)
