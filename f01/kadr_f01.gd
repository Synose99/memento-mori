extends RefCounted
## Natywny ruch kamery JS z bitwa/pokoj.js w przestrzeni 1600 × 900.
## Wywołuj po przeliczeniu kontaktów. Elementy HUD pozostają w przestrzeni ekranu.
const Kolory := preload("res://f01/paleta_f01.gd")
const SRODEK := Vector2(800, 450)

static func policz(czar: Dictionary, atak: bool, f: float, ostatni_kontakt: float, moc: float, spokojnie := false) -> Transform2D:
	if spokojnie or not Kolory.CZARY.has(czar.id):
		return Transform2D.IDENTITY
	var t: Array = czar.t
	var p: Array = Kolory.CZARY[czar.id]
	var najazd := smoothstep(8.0, float(t[2]) + 2.0, f)
	var lot := smoothstep(lerpf(t[2], t[3], 0.44), t[4] + p[4] * 31.0, f)
	var koniec := smoothstep(t[5] - 1.0, t[6] + 16.0, f)
	var wygas := 1.0 - smoothstep(t[6] + 10.0, 288.0, f)
	var powrot := smoothstep(t[5] - 2.0, t[6] + 42.0, f) if czar.stan == "ssanie" else 0.0
	var skok := sin(PI * smoothstep(t[4] - 9.0, t[6] + 6.0, f)) if czar.stan == "wyrzut" else 0.0
	var start: float = 0.073 + 0.033 * (1.0 - p[4])
	var zoom := maxf(0.0, (lerpf(start, p[1], lot) - 0.017 * skok - 0.021 * koniec) * najazd * wygas)
	var impuls := clampf(1.0 - (f - ostatni_kontakt) / 12.0, 0.0, 1.0) if ostatni_kontakt >= 0.0 and f >= ostatni_kontakt else 0.0
	var drzenie := impuls * impuls * (6.0 if czar.stan in ["wyrzut", "rozbicie"] else 3.0) * moc
	var x: float = (1.0 if atak else -1.0) * (lerpf(39.0, -p[2], lot) + powrot * (p[2] + 14.0)) * najazd * wygas + sin(f * 3.1) * drzenie
	var y := lerpf(4.0, p[3], lot) * najazd * wygas + skok * 18.0 + cos(f * 2.7) * drzenie * 0.5
	var przesuniecie := Vector2(clampf(x, -798 * zoom, 798 * zoom), clampf(y, -448 * zoom, 448 * zoom))
	return Transform2D(0.0, Vector2.ONE * (1.0 + zoom), 0.0, przesuniecie - SRODEK * zoom)
