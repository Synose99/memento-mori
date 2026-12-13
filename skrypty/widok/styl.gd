class_name Styl
extends RefCounted
## Wspólna oprawa interfejsu: kolory, czcionki, ramki, ikony z atlasów.

const ZLOTO := Color("#d6b46a")
const ZLOTO_CIEMNE := Color("#8a6d37")
const PERGAMIN := Color("#efe3c4")
const POPIOL := Color("#a49a86")
const TLO := Color(0.055, 0.045, 0.035, 0.86)
const TLO_JASNE := Color(0.11, 0.09, 0.07, 0.92)
const KREW := Color("#b8323a")
const SKUPIENIE := Color("#3fb0a6")
const OSLONA := Color("#9fc6df")
const OCENY := {"perfect": Color("#ffe08a"), "good": Color("#9fe0b8"), "bad": Color("#e0a070"), "miss": Color("#c0505a")}
const NAZWY_OCEN := {"perfect": "Perfect", "good": "Good", "bad": "Bad", "miss": "Miss"}

## Ikony czarów: pole w atlasie dla czaru nr 1–5 każdego bohatera.
const OBRAZY_CZAROW := {1: ["szeptucha.0", "szeptucha.2", "szeptucha.5", "szeptucha.3", "szeptucha.4"],
	2: ["guslarz.0", "wzorzec.2", "guslarz.2", "guslarz.0", "guslarz.4"],
	3: ["bartnik.0", "bartnik.1", "bartnik.2", "bartnik.3", "bartnik.4"],
	4: ["strazniczka.0", "strazniczka.2", "strazniczka.1", "strazniczka.4", "strazniczka.3"]}
const OBRAZY_OBRON := {"unik": "atrybuty.3", "obrona_1": "szeptucha.1", "obrona_2": "guslarz.3",
	"obrona_3": "bartnik.5", "obrona_4": "strazniczka.5"}
const IKONY_STATOW := {"moc": "atrybuty.0", "pancerz": "atrybuty.1", "kryt": "atrybuty.2", "unik": "atrybuty.3"}

static var _czcionka: Font
static var _czcionka_b: Font
static var _atlasy := {}
static var _portrety := {}

static func czcionka(gruba := false) -> Font:
	if _czcionka == null:
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Cormorant Garamond", "EB Garamond", "Georgia", "Cambria", "Times New Roman", "serif"])
		f.antialiasing = TextServer.FONT_ANTIALIASING_LCD
		_czcionka = f
		var b := SystemFont.new()
		b.font_names = f.font_names
		b.font_weight = 700
		_czcionka_b = b
	return _czcionka_b if gruba else _czcionka

static func motyw() -> Theme:
	var t := Theme.new()
	t.default_font = czcionka()
	t.default_font_size = 20
	t.set_color("font_color", "Label", PERGAMIN)
	t.set_color("font_color", "Button", PERGAMIN)
	t.set_color("font_hover_color", "Button", ZLOTO)
	t.set_color("font_disabled_color", "Button", Color(0.5, 0.46, 0.4))
	t.set_stylebox("normal", "Button", ramka(TLO_JASNE, ZLOTO_CIEMNE))
	t.set_stylebox("hover", "Button", ramka(Color(0.17, 0.13, 0.09, 0.95), ZLOTO))
	t.set_stylebox("pressed", "Button", ramka(Color(0.24, 0.18, 0.1, 0.95), ZLOTO))
	t.set_stylebox("disabled", "Button", ramka(Color(0.07, 0.06, 0.05, 0.8), Color(0.3, 0.26, 0.2)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PanelContainer", ramka(TLO, ZLOTO_CIEMNE))
	t.set_stylebox("panel", "TooltipPanel", ramka(Color(0.06, 0.05, 0.04, 0.97), ZLOTO))
	t.set_color("font_color", "TooltipLabel", PERGAMIN)
	t.set_font_size("font_size", "TooltipLabel", 17)
	t.set_color("default_color", "RichTextLabel", PERGAMIN)
	t.set_font("bold_font", "RichTextLabel", czcionka(true))
	t.set_font("normal_font", "RichTextLabel", czcionka())
	t.set_stylebox("background", "ProgressBar", ramka(Color(0, 0, 0, 0.6), Color(0, 0, 0, 0.8), 1, 2))
	t.set_stylebox("grabber_area", "VScrollBar", ramka(ZLOTO_CIEMNE, ZLOTO_CIEMNE, 0, 3))
	return t

static func ramka(tlo: Color, brzeg: Color, grubosc := 2, promien := 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = tlo
	s.border_color = brzeg
	s.set_border_width_all(grubosc)
	s.set_corner_radius_all(promien)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 6
	return s

static func napis(tekst: String, rozmiar := 20, kolor := PERGAMIN, gruba := false) -> Label:
	var l := Label.new()
	l.text = tekst
	l.add_theme_font_size_override("font_size", rozmiar)
	l.add_theme_color_override("font_color", kolor)
	l.add_theme_font_override("font", czcionka(gruba))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 4)
	return l

## "atlas.indeks" → AtlasTexture z zasoby/ikony; ścieżka res:// → tekstura.
static func ikona(klucz: String) -> Texture2D:
	if klucz.begins_with("res://"):
		return load(klucz) if ResourceLoader.exists(klucz) else null
	var czesci := klucz.split(".")
	if czesci.size() != 2:
		return null
	var nazwa := czesci[0]
	var i := int(czesci[1])
	if not _atlasy.has(nazwa):
		var sciezka := "res://zasoby/ikony/%s.webp" % nazwa
		if not ResourceLoader.exists(sciezka):
			return null
		_atlasy[nazwa] = load(sciezka)
	var tex: Texture2D = _atlasy[nazwa]
	var kol := 4 if nazwa == "atrybuty" else 3
	var wie := 3 if nazwa == "atrybuty" else 2
	var w := tex.get_width() / float(kol)
	var h := tex.get_height() / float(wie)
	var a := AtlasTexture.new()
	a.atlas = tex
	a.region = Rect2((i % kol) * w, floorf(i / float(kol)) * h, w, h)
	return a

static func ikona_czaru(czar: Dictionary) -> Texture2D:
	var kto := int(czar.kto)
	if kto <= 4:
		return ikona(OBRAZY_CZAROW[kto][int(czar.nr) - 1])
	return ikona("wrogowie.%d" % (kto - 5))

static func ikona_wpisu(wpis: Dictionary, zapas := "przedmioty.0") -> Texture2D:
	var t := ikona(String(wpis.get("ikona", zapas)))
	return t if t != null else ikona(zapas)

## Portret: kwadrat wokół głowy z malowanego arkusza postaci.
static func portret(id: int) -> Texture2D:
	if _portrety.has(id):
		return _portrety[id]
	var tex: Texture2D = load("res://teatr/obrazy/F01-%03d.png" % id)
	var Aktor = load("res://teatr/obsada/aktor.gd")
	var u: Array = Aktor.UKLAD[id - 1]
	var glowa := Vector2(u[9], u[10])
	var bok := 330.0
	var a := AtlasTexture.new()
	a.atlas = tex
	a.region = Rect2(clampf(glowa.x - bok * 0.5, 0, tex.get_width() - bok), clampf(glowa.y - bok * 0.42, 0, tex.get_height() - bok), bok, bok)
	_portrety[id] = a
	return a

static func kolor_postaci(id: int) -> Color:
	return Color(Katalog.postac(id).kolor)
