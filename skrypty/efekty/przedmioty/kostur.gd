extends Efekt
## Kostur Welesa: co trzeci czar w walce jest silniejszy.

var licznik := 0

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "walka_start":
		licznik = 0
	elif z == "czar_przed":
		licznik += 1
		if licznik % int(dane.get("co_ile", 3)) == 0:
			ctx.mnoznik *= 1.0 + float(dane.get("premia", 0.4))
