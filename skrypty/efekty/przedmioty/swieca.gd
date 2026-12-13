extends Efekt
## Woskowa świeca: drogie czary są silniejsze.

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and float(ctx.czar.get("koszt", 0)) >= float(dane.get("prog", 3)):
		ctx.mnoznik *= 1.0 + float(dane.get("premia", 0.15))
