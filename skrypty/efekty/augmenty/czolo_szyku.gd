extends "res://skrypty/efekty/augmenty/augment.gd"
## Na polu zwarcia (2–3): mniej otrzymanych obrażeń i więcej Grozy.
## Na polu dystansowym (0–1): mocniejsze czary.

func staty(j) -> Dictionary:
	return {"groza": float(p("groza", 20))} if j.slot >= 2 else {}

func pokazuje_wariant(_ctx: Dictionary) -> bool:
	return wlasciciel.slot < 2

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "kontakt_cel" and ctx.cel == wlasciciel and wlasciciel.slot >= 2:
		ctx.obrazenia = float(ctx.obrazenia) * (1.0 - float(p("redukcja", 0.12)))
	elif z == "czar_przed" and moj_czar(ctx) and wlasciciel.slot < 2:
		ctx.mnoznik *= 1.0 + float(p("premia", 0.12))
