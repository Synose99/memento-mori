extends Efekt
## Łuk Dziewanny: trafienia krytyczne podnoszą Siłę krytyka do końca walki.

var stosy := 0

func staty(_j) -> Dictionary:
	return {"sila_kryt": float(stosy * int(dane.get("za_kryt", 8)))}

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "walka_start":
		stosy = 0
	elif z == "kontakt_po" and ctx.wynik.kryt:
		stosy = mini(stosy + 1, int(dane.get("maks", 6)))
