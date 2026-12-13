extends "res://skrypty/efekty/augmenty/augment.gd"
## Czar, który trafił, zostawia ranę (stan z obrażeniami na początku tury).
## parametry: rana (klucz stanu z dane/stany.json), ile, moc (ułamek Mocy
## właściciela doliczany do rany), tury, przeskok (po śmierci celu rana
## przechodzi na losowego innego wroga).

var _skoki_f01: Array = []

func sila() -> float:
	return float(p("ile", 5)) + float(p("moc", 0.2)) * wlasciciel.stat("moc")

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "czar_przed" and moj_czar(ctx) and p("przeskok", false):
		# Tylko identyfikatory, bez utrzymywania referencji do ofiar.
		_skoki_f01 = []
		ctx.akcja.skoki_f01 = _skoki_f01
	if z == "czar_po" and moj_czar(ctx) and ctx.akcja.trafienia > 0:
		bitwa_z(ctx).nadaj_rane(ctx.akcja.cel, wlasciciel, String(p("rana", "zar")), sila(), int(p("tury", 2)))
	elif z == "zabicie" and p("przeskok", false) and ctx.kto == wlasciciel:
		var klucz := String(p("rana", "zar"))
		var ofiara: Jednostka = ctx.ofiara
		if not ofiara.rany.has(klucz):
			return
		var ile := float(ofiara.rany[klucz].ile)
		ofiara.rany.erase(klucz)
		var b := bitwa_z(ctx)
		var zywi := wrogowie_zywi(b)
		if not zywi.is_empty():
			var nowy: Jednostka = zywi[b.rng.randi() % zywi.size()]
			b.nadaj_rane(nowy, wlasciciel, klucz, ile, int(p("tury", 2)))
			_skoki_f01.append([ofiara.get_instance_id(), nowy.get_instance_id()])
			b.zapisz("%s przeskakuje na: %s" % [Katalog.stan(klucz).nazwa, nowy.nazwa()], "stan")
