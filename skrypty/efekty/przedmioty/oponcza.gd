extends Efekt
## Lniana opończa: z negatywnym stanem nosiciel ma więcej Pancerza i Hartu.

func staty(j) -> Dictionary:
	if j == null or j.negatywne_stany().is_empty():
		return {}
	var p := float(dane.get("premia", 15))
	return {"pancerz": p, "hart": p}
