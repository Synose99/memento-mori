extends "res://skrypty/widok/t155/zblizenie_t155.gd"
## Dwa układy tej samej partytury: orbitujące znaki lub stałe pieczęcie T/155.
const RuchF01 := preload("res://f01/kadr_f01.gd")
const GestyF01 := preload("res://f01/znaki_f01.gd")
var gesty := GestyF01.new()
var ogranicz_ruch := false
var _ostatni_kontakt := -1.0

func _ready() -> void:
	super._ready()
	gesty.z_index = 31
	add_child(gesty)

func przygotuj(a: Dictionary, r: Rytm, numer_pokoju: int, lekko: bool) -> void:
	transform = Transform2D.IDENTITY
	gesty.transform = Transform2D.IDENTITY
	_ostatni_kontakt = -1.0
	ogranicz_ruch = Ustawienia.ogranicz_ruch
	znaki.visible = Ustawienia.stale_znaki and not gesty.obserwator
	gesty.visible = not znaki.visible
	znaki.transform = Transform2D.IDENTITY
	super.przygotuj(a, r, numer_pokoju, lekko)
	gesty.zacznij(a, r, znaki.uklad)
	gesty.krok(0, 0, punkt("hero", "dlon"), transform, ogranicz_ruch)

func trafienie(i: int, w: Dictionary) -> void:
	super.trafienie(i, w)
	_ostatni_kontakt = float(akcja.czar.t[4 + i])

func klatka(f: float, ms: float, czas: float) -> void:
	super.klatka(f, ms, czas)
	transform = RuchF01.policz(akcja.czar, akcja.atak, f, _ostatni_kontakt, rytm.moc if akcja.atak else 1.0, ogranicz_ruch)
	if znaki.visible:
		znaki.transform = transform.affine_inverse()
		return
	gesty.transform = transform.affine_inverse()
	gesty.krok(f, ms, punkt("hero", "dlon"), transform, ogranicz_ruch)
	gesty.odparcia(f, reakcje, punkt("hero", "parada"), transform)
