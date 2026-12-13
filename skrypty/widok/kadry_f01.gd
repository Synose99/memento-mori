extends RefCounted
## F01 • statyczne obrazy UI, ID postaci 1–8 z Katalogu. Współdzielone tekstury.
## Ruch i pozycje dłoni w walce pozostają w teatr/obsada/aktor.gd.

const HUD: Texture2D = preload("res://zasoby/f01/portrety.png")
const POLOWA := 448
const BRZEG := 4
# Bok i pierwszy wiersz grupy w atlasie. Po dwa rzędy na rozmiar.
const POZIOMY := [Vector2i(48, 536), Vector2i(64, 392), Vector2i(76, 224), Vector2i(104, 0)]
static var _miniatury: Dictionary[int, AtlasTexture] = {}
static var _detale: Dictionary[String, AtlasTexture] = {}

## Trzeci argument dopasowuje kadr do maski. Ramę i maskę nakłada Styl.rysuj_obraz.
static func portret(id: int, rozmiar: int = 104, ksztalt: String = "kwadrat") -> Texture2D:
	if id < 1 or id > 8:
		return null
	var romb := ksztalt == "romb"
	if rozmiar > 104:
		return _detal(id, "romb" if romb else "portret")
	for poziom: Vector2i in POZIOMY:
		var bok := poziom.x
		if rozmiar > bok:
			continue
		var kod := (bok * 2 + int(romb)) * 8 + id - 1
		if _miniatury.has(kod):
			return _miniatury[kod]
		var krok := bok + 2 * BRZEG
		var x := (POLOWA if romb else 0) + ((id - 1) % 4) * krok + BRZEG
		var y := poziom.y + (krok if id > 4 else 0) + BRZEG
		var kadr := AtlasTexture.new()
		kadr.atlas = HUD
		kadr.region = Rect2(x, y, bok, bok)
		kadr.filter_clip = true
		_miniatury[kod] = kadr
		return kadr
	return null

static func popiersie(id: int) -> Texture2D:
	return _detal(id, "popiersie")

static func gest(id: int) -> Texture2D:
	return _detal(id, "gest")

static func sylwetka(id: int) -> Texture2D:
	if id < 1 or id > 8:
		return null
	return load("res://teatr/obrazy/F01-%03d.png" % id) as Texture2D

static func _detal(id: int, rodzaj: String) -> Texture2D:
	if id < 1 or id > 8:
		return null
	# draw_polygon zapamiętuje RID, nie utrzymuje przy życiu samego atlasu.
	var sciezka := "res://zasoby/f01/%s/F01-%03d.tres" % [rodzaj, id]
	if not _detale.has(sciezka):
		_detale[sciezka] = load(sciezka) as AtlasTexture
	return _detale[sciezka]
