extends "res://skrypty/efekty/augmenty/augment.gd"
## Każdy Perfect w obronie czarem obronnym zbiera pszczołę (najwyżej
## "najwiecej"). Następny czar wypuszcza rój: każda pszczoła kąsa losowego
## wroga za ile + moc × Moc.

var pszczoly := 0

func pokazuje_wariant(_ctx: Dictionary) -> bool:
	return pszczoly > 0

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "obrona_po" and ctx.cel == wlasciciel and ctx.akcja.tryb == "obrona":
		pszczoly = mini(int(p("najwiecej", 6)), pszczoly + ile_perfect(ctx.oceny))
	elif z == "czar_po" and moj_czar(ctx) and pszczoly > 0:
		var b := bitwa_z(ctx)
		var suma := 0.0
		ctx.akcja.roj_f01 = []
		for k in range(pszczoly):
			var zywi := wrogowie_zywi(b)
			if zywi.is_empty():
				break
			var cel: Jednostka = zywi[b.rng.randi() % zywi.size()]
			ctx.akcja.roj_f01.append(cel.get_instance_id())
			suma += b.zran(cel, float(p("ile", 4)) + float(p("moc", 0.1)) * wlasciciel.stat("moc"), wlasciciel)
		ctx.akcja.obrazenia += suma
		ctx.akcja.stany.append("Rój ×%d" % pszczoly)
		pszczoly = 0
