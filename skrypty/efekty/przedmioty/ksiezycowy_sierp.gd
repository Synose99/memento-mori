extends Efekt
## Księżycowy sierp: przeciw osłabionym celom każdy kontakt jest krytyczny.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "kontakt_przed" and ctx.cel.procent_zycia() < 0.4:
		ctx.szansa_kryt = 100.0
