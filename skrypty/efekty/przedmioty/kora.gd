extends Efekt
## Pancerz z dębowej kory: każde otrzymane trafienie daje Pancerz do końca walki.

var warstwy := 0

func staty(_j) -> Dictionary:
	return {"pancerz": float(warstwy * int(dane.get("za_trafienie", 3)))}

func reaguj(z: String, ctx: Dictionary) -> void:
	if z == "walka_start":
		warstwy = 0
	elif z == "trafiony" and ctx.cel == wlasciciel:
		warstwy = mini(warstwy + 1, int(dane.get("maks", 6)))
