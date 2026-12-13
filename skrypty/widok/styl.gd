class_name Styl
extends RefCounted
## Wspólna oprawa interfejsu według pokoju walki VII (czat „Interfejs”):
## malowane ramy, obręcze, paski z pigmentu, ornamenty paproci i skrzydła,
## Georgia do napisów i Segoe UI do liczb. Rysowanie jest w funkcjach
## statycznych, żeby każdy element HUD wyglądał tak samo.

# --- paleta (oprawa 01 „Straż nad potokiem”)
const ZLOTO := Color("#e6bb7c")
const MOSIADZ := Color("#ad8653")
const ZLOTO_CIEMNE := Color("#8a6d37")
const SZALWIA := Color("#a5d6b3")
const PAPIER := Color("#f3e7c9")
const PERGAMIN := PAPIER
const KURZ := Color("#c5b89f")
const POPIOL := Color("#a49a86")
const ZAR := Color("#e9a47e")
const BRZEG := Color("#806a48")
const TLO := Color(0.07, 0.07, 0.06, 0.94)
const TLO_JASNE := Color(0.12, 0.11, 0.09, 0.95)
const KREW := Color("#b8323a")
const SKUPIENIE := Color("#85cecf")
const OSLONA := Color("#bef8ff")
const OCENY := {"perfect": Color("#a7efa6"), "good": Color("#97dadc"), "bad": Color("#f3be6c"), "miss": Color("#fc8b7b")}
const NAZWY_OCEN := {"perfect": "Perfect", "good": "Good", "bad": "Bad", "miss": "Miss"}

## Ikony czarów: pole w atlasie dla czaru nr 1–5 każdego bohatera.
const OBRAZY_CZAROW := {1: ["szeptucha.0", "szeptucha.2", "szeptucha.5", "szeptucha.3", "szeptucha.4"],
	2: ["guslarz.0", "wzorzec.2", "guslarz.2", "guslarz.0", "guslarz.4"],
	3: ["bartnik.0", "bartnik.1", "bartnik.2", "bartnik.3", "bartnik.4"],
	4: ["strazniczka.0", "strazniczka.2", "strazniczka.1", "strazniczka.4", "strazniczka.3"]}
const OBRAZY_OBRON := {"unik": "atrybuty.3", "obrona_1": "szeptucha.1", "obrona_2": "guslarz.3",
	"obrona_3": "bartnik.5", "obrona_4": "strazniczka.5"}
## Obręcz (kregi.N) przy czarze obronnym bohatera i przy uniku.
const OBRECZE_OBRON := {"unik": 2, "obrona_1": 1, "obrona_2": 5, "obrona_3": 0, "obrona_4": 3}
## Znak statystyki z atlasu atrybutów i jej barwa (runda VII).
const ZNAKI_STATOW := {"moc": [0, "#ffb44c"], "pancerz": [1, "#e4dee7"], "kryt": [2, "#f57360"], "unik": [3, "#71cacf"],
	"skupienie": [4, "#74dcd3"], "szybkosc": [5, "#83deb2"], "leczenie": [6, "#c0d883"], "hart": [7, "#ffa07b"],
	"egzekucja": [8, "#e08a8a"], "zycie": [6, "#c0d883"], "przyspieszenie": [11, "#e6c48a"], "obrazenia": [7, "#ffa07b"],
	"wampiryzm": [6, "#e07a7a"], "opor": [10, "#e6d3a0"], "precyzja": [2, "#f0a080"], "regeneracja": [6, "#a8d890"]}
## Statystyki na dolnej belce (3 × 3).
const STATY_BELKI := ["moc", "pancerz", "kryt", "unik", "skupienie", "szybkosc", "leczenie", "hart", "przyspieszenie"]

## Ścieżki ikon liniowych z pokoju walki (oprawa.js).
const SCIEZKI := {
	"debug": "M4 5h16M8 3v4m-4 5h16m-5-2v4M4 19h16m-10-2v4",
	"help": "M22 12a10 10 0 1 1-20 0 10 10 0 1 1 20 0M9 9a3 3 0 1 1 4 3q-1 .6-1 2m0 3v.4",
	"log": "M12 6Q7 3 2 5v14q5-2 10 1 5-3 10-1V5q-5-2-10 1v14M5 8l4 1M5 12l4 1M15 9l4-1m-4 5 4-1",
	"close": "M5 5l14 14m0-14L5 19",
	"block": "M12 2q-4 4-9 4 1 11 9 16 8-5 9-16-5 0-9-4Zm0 5 3 5-3 5-3-5Z",
	"dodge": "M2 14q10-2 15-10l5-1-2 7-5 5-6 1-5 5M3 10h4M2 18h3m5-5 7-6",
	"sword": "M4 21l5-6m-4-3 7 7m-4-6L17 4l4-1-1 5-9 8M3 19l3 3",
	"drop": "M12 2C10 7 5 11 5 15a7 7 0 0 0 14 0c0-4-5-8-7-13Z M9 15q0 2 2 3",
	"right": "M8 4l8 8-8 8", "left": "M16 4l-8 8 8 8", "down": "M4 8l8 8 8-8",
	"plus": "M12 4v16M4 12h16", "ok": "M4 12l5 5 11-11", "pause": "M8 5v14m8-14v14",
	"card": "M6 3h12v18H6zM9 7h6M9 11h6M9 15h4",
	"options": "M12 2l2 3 4-1 2 3-1 3 3 2-3 2 1 4-3 2-3-1-2 3-2-3-4 1-2-3 1-3-3-2 3-2-1-4 3-2 3 1z M16 12a4 4 0 1 1-8 0 4 4 0 1 1 8 0",
}
const PAPROC := '<path stroke="currentColor" fill="none" d="M1 22Q46 20 79 21C113 22 119 28 155 17M77 21Q105 18 123 7M111 23Q125 30 134 30M94 21Q88 16 81 15M144 21Q134 15 134 11"/><path fill="currentColor" d="M31 21l13-1 6-2 4 3-4 3-6-2zm22 1q14 2 28-1-11 0-19 6l3-4zm26-7q-8 2-17-5 15 1 17 5m25 2q-1-8 14-14-6 7-14 14m9-4q10-2 18-11-2 10-18 11m14 4q-4 5-15 5 5-5 15-5m6-7q-1-5 5-9 0 5-5 9m12 11q6-9 10-8-4 6-10 8m-19 7q6-6 18-1-9 2-18 1m-15-4q10 3 14 13-11-5-14-13m-10 0q-7 8-20 8 8-7 20-8"/><path stroke="currentColor" fill="none" d="M24 21l4-3 4 3-4 3zM129 31l5-3 6 3-6 3z"/>'
const SKRZYDLO := '<path d="M1 15Q30 15 91 15M45 15Q59 14 67 5M63 15Q73 17 81 23"/><path fill="currentColor" d="M48 14Q41 5 30 6Q36 14 48 14M61 10Q58 3 72 3Q69 10 61 10M57 16Q46 25 37 22Q43 16 57 16M73 15Q75 8 83 9Q82 15 73 15"/><path d="M93 11l4 4-4 4-4-4Z" fill="currentColor"/>'

static var _ksiazka: Font
static var _ksiazka_b: Font
static var _sans: Font
static var _sans_b: Font
static var _kapitaliki: Font
static var _atlasy := {}
static var _portrety := {}
static var _svg := {}
static var _panele := {}

# ------------------------------------------------------------- czcionki

static func czcionka(gruba := false) -> Font:
	if _ksiazka == null:
		_ksiazka = _systemowa(["Georgia", "Palatino Linotype", "Cambria", "serif"], 400)
		_ksiazka_b = _systemowa(["Georgia", "Palatino Linotype", "Cambria", "serif"], 700)
	return _ksiazka_b if gruba else _ksiazka

static func sans(gruba := false) -> Font:
	if _sans == null:
		_sans = _systemowa(["Segoe UI", "Tahoma", "Arial", "sans-serif"], 500)
		_sans_b = _systemowa(["Segoe UI", "Tahoma", "Arial", "sans-serif"], 700)
	return _sans_b if gruba else _sans

## Wersaliki z rozstrzeleniem (napisy „RUNDA”, „PRZEDMIOTY”).
static func kapitaliki() -> Font:
	if _kapitaliki == null:
		var v := FontVariation.new()
		v.base_font = sans(true)
		v.spacing_glyph = 4
		_kapitaliki = v
	return _kapitaliki

static func _systemowa(nazwy: Array, waga: int) -> Font:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(nazwy)
	f.font_weight = waga
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.hinting = TextServer.HINTING_LIGHT
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
	return f

# --------------------------------------------------------------- motyw

static func motyw() -> Theme:
	var t := Theme.new()
	t.default_font = czcionka()
	t.default_font_size = 20
	t.set_color("font_color", "Label", PAPIER)
	t.set_color("font_outline_color", "Label", Color(0, 0, 0, 0.8))
	t.set_constant("outline_size", "Label", 4)
	t.set_color("font_color", "Button", Color("#ffe9bf"))
	t.set_color("font_hover_color", "Button", Color("#ffdc95"))
	t.set_color("font_pressed_color", "Button", Color("#ffdc95"))
	t.set_color("font_focus_color", "Button", Color("#ffe9bf"))
	t.set_color("font_disabled_color", "Button", Color(0.55, 0.5, 0.43))
	t.set_color("font_outline_color", "Button", Color(0, 0, 0, 0.7))
	t.set_constant("outline_size", "Button", 3)
	t.set_stylebox("normal", "Button", przycisk_tlo(false))
	t.set_stylebox("hover", "Button", przycisk_tlo(false, true))
	t.set_stylebox("pressed", "Button", przycisk_tlo(true, true))
	t.set_stylebox("disabled", "Button", przycisk_tlo(false, false, true))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_stylebox("panel", "PanelContainer", panel())
	t.set_stylebox("panel", "TooltipPanel", panel())
	t.set_color("font_color", "TooltipLabel", Color("#eddfc7"))
	t.set_font("font", "TooltipLabel", sans())
	t.set_font_size("font_size", "TooltipLabel", 17)
	t.set_color("default_color", "RichTextLabel", Color("#eddfc7"))
	t.set_font("bold_font", "RichTextLabel", czcionka(true))
	t.set_font("normal_font", "RichTextLabel", sans())
	t.set_font("italics_font", "RichTextLabel", czcionka())
	t.set_font_size("normal_font_size", "RichTextLabel", 17)
	t.set_font_size("bold_font_size", "RichTextLabel", 19)
	t.set_stylebox("normal", "LineEdit", pole_tekstowe())
	t.set_stylebox("focus", "LineEdit", pole_tekstowe(true))
	t.set_font("font", "LineEdit", sans())
	t.set_font_size("font_size", "LineEdit", 16)
	t.set_color("font_color", "LineEdit", Color("#e5dabf"))
	t.set_stylebox("normal", "OptionButton", pole_tekstowe())
	t.set_stylebox("hover", "OptionButton", pole_tekstowe(true))
	t.set_stylebox("pressed", "OptionButton", pole_tekstowe(true))
	t.set_stylebox("focus", "OptionButton", StyleBoxEmpty.new())
	t.set_font("font", "OptionButton", sans())
	t.set_font_size("font_size", "OptionButton", 16)
	t.set_stylebox("panel", "PopupMenu", panel())
	t.set_font("font", "PopupMenu", sans())
	t.set_font_size("font_size", "PopupMenu", 16)
	t.set_color("font_color", "PopupMenu", Color("#e5dabf"))
	t.set_color("font_hover_color", "PopupMenu", Color("#ffdc95"))
	t.set_stylebox("hover", "PopupMenu", ramka(Color(0.3, 0.22, 0.12, 0.8), Color(0, 0, 0, 0), 0, 2))
	t.set_font("font", "CheckBox", sans())
	t.set_font_size("font_size", "CheckBox", 16)
	t.set_color("font_color", "CheckBox", Color("#d0c3ab"))
	t.set_color("font_hover_color", "CheckBox", Color("#ffdc95"))
	t.set_color("font_pressed_color", "CheckBox", Color("#f3e7c9"))
	for s in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		t.set_stylebox(s, "CheckBox", StyleBoxEmpty.new())
	t.set_font("font", "SpinBox", sans())
	t.set_stylebox("grabber_area", "VScrollBar", ramka(MOSIADZ.darkened(0.3), Color(0, 0, 0, 0), 0, 3))
	t.set_stylebox("grabber_area_highlight", "VScrollBar", ramka(MOSIADZ, Color(0, 0, 0, 0), 0, 3))
	t.set_stylebox("grabber", "VScrollBar", ramka(MOSIADZ.darkened(0.2), Color(0, 0, 0, 0), 0, 3))
	t.set_stylebox("scroll", "VScrollBar", ramka(Color(0.05, 0.05, 0.04, 0.8), Color(0, 0, 0, 0), 0, 3))
	t.set_stylebox("grabber_area", "HSlider", ramka(MOSIADZ, Color(0, 0, 0, 0), 0, 2))
	t.set_stylebox("slider", "HSlider", ramka(Color(0.05, 0.05, 0.04, 0.9), BRZEG, 1, 2))
	t.set_stylebox("panel", "TabContainer", StyleBoxEmpty.new())
	t.set_stylebox("tab_selected", "TabContainer", ramka(Color(0.3, 0.22, 0.12, 0.9), ZLOTO, 1, 3))
	t.set_stylebox("tab_unselected", "TabContainer", ramka(Color(0.08, 0.08, 0.07, 0.9), BRZEG, 1, 3))
	t.set_stylebox("tab_hovered", "TabContainer", ramka(Color(0.2, 0.15, 0.09, 0.9), ZLOTO, 1, 3))
	t.set_font("font", "TabContainer", czcionka())
	t.set_font_size("font_size", "TabContainer", 19)
	t.set_color("font_selected_color", "TabContainer", Color("#ffe9bf"))
	t.set_color("font_unselected_color", "TabContainer", KURZ)
	t.set_color("font_hovered_color", "TabContainer", Color("#ffdc95"))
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
	return s

static func pole_tekstowe(aktywne := false) -> StyleBoxFlat:
	var s := ramka(Color("#0b0e0df0"), ZLOTO if aktywne else Color("#93856480"), 1, 3)
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	return s

## Tło okien i podpowiedzi: skos #242119 → #111613, brzeg #967441,
## wewnętrzna ciemna linia i cienka złota obwódka (jak #tip w pokoju walki).
static func panel() -> StyleBoxTexture:
	return _panel_z_obrazu("panel", Color("#242119"), Color("#111613"), Color("#967441"), Color("#0c0d0b"), Color(0.667, 0.533, 0.263, 0.2), 5)

static func przycisk_tlo(wcisniety: bool, jasny := false, wylaczony := false) -> StyleBoxTexture:
	var klucz := "p%d%d%d" % [int(wcisniety), int(jasny), int(wylaczony)]
	var a := Color("#61472b") if not wylaczony else Color("#262420")
	var b := Color("#291f12") if not wylaczony else Color("#121210")
	if jasny:
		a = a.lightened(0.12)
	if wcisniety:
		a = a.darkened(0.15)
	var brzeg := ZLOTO if jasny else (Color("#706349") if wylaczony else Color("#b78f52"))
	var s := _panel_z_obrazu(klucz, a, b, brzeg, Color("#241f14"), Color(0.667, 0.533, 0.263, 0.33), 3, true)
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 9
	s.content_margin_bottom = 10
	return s

static func _panel_z_obrazu(klucz: String, a: Color, b: Color, brzeg: Color, wnetrze: Color, zloto: Color, promien: int, promienisty := false) -> StyleBoxTexture:
	if _panele.has(klucz):
		return _panele[klucz]
	var n := 48
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in range(n):
		for x in range(n):
			var t: float
			if promienisty:
				t = clampf(Vector2(x - n * 0.5, (y - n * 0.5) * 1.6).length() / (n * 0.62), 0.0, 1.0)
			else:
				t = clampf((x * 0.42 + y) / (n * 1.42), 0.0, 1.0)
			var c := a.lerp(b, t)
			var d := mini(mini(x, y), mini(n - 1 - x, n - 1 - y))
			if d == 0:
				c = brzeg
			elif d >= 1 and d <= 3:
				c = c.lerp(wnetrze, 0.8)
			elif d == 4:
				c = c.lerp(Color(zloto.r, zloto.g, zloto.b), zloto.a)
			# Zaokrąglone narożniki.
			var r := float(promien)
			var cx := clampf(x, r, n - 1 - r)
			var cy := clampf(y, r, n - 1 - r)
			if Vector2(x - cx, y - cy).length() > r + 0.5:
				c = Color(0, 0, 0, 0)
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	var s := StyleBoxTexture.new()
	s.texture = tex
	s.texture_margin_left = 8
	s.texture_margin_right = 8
	s.texture_margin_top = 8
	s.texture_margin_bottom = 8
	s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	s.content_margin_left = 20
	s.content_margin_right = 20
	s.content_margin_top = 14
	s.content_margin_bottom = 16
	_panele[klucz] = s
	return s

static func napis(tekst: String, rozmiar := 20, kolor := PAPIER, gruba := false) -> Label:
	var l := Label.new()
	l.text = tekst
	l.add_theme_font_size_override("font_size", rozmiar)
	l.add_theme_color_override("font_color", kolor)
	l.add_theme_font_override("font", czcionka(gruba))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l

# ---------------------------------------------------------------- ikony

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
	if nazwa == "pigment":
		kol = 1
		wie = 6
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

static func znak_statu(k: String) -> Texture2D:
	return ikona("atrybuty.%d" % int(ZNAKI_STATOW.get(k, [0, ""])[0]))

static func barwa_statu(k: String) -> Color:
	return Color(String(ZNAKI_STATOW.get(k, [0, "#e6d3a0"])[1]))

## Ikona liniowa z pokoju walki jako tekstura (rasteryzacja SVG).
static func svg(nazwa: String, kolor: Color, rozmiar := 24) -> Texture2D:
	var klucz := "%s|%s|%d" % [nazwa, kolor.to_html(), rozmiar]
	if _svg.has(klucz):
		return _svg[klucz]
	var tresc := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="24" height="24"><path d="%s" fill="none" stroke="#%s" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/></svg>' % [SCIEZKI.get(nazwa, SCIEZKI.right), kolor.to_html(false)]
	var t := _rasteryzuj(tresc, rozmiar / 24.0)
	_svg[klucz] = t
	return t

## Gałązka paproci (ornament przy tytułach), 157 × 39 w skali 1.
static func paproc(kolor := Color("#dcb273"), skala := 1.0) -> Texture2D:
	var klucz := "paproc|%s|%.2f" % [kolor.to_html(), skala]
	if not _svg.has(klucz):
		var tresc := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 157 39" width="157" height="39" color="#%s">%s</svg>' % [kolor.to_html(false), PAPROC.replace("currentColor", "#" + kolor.to_html(false))]
		_svg[klucz] = _rasteryzuj(tresc, skala)
	return _svg[klucz]

## Skrzydło przy napisie rundy, 100 × 30 w skali 1.
static func skrzydlo(kolor := ZLOTO, skala := 1.0) -> Texture2D:
	var klucz := "skrzydlo|%s|%.2f" % [kolor.to_html(), skala]
	if not _svg.has(klucz):
		var c := "#" + kolor.to_html(false)
		var tresc := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 30" width="100" height="30" fill="none" stroke="%s" stroke-width="1.25">%s</svg>' % [c, SKRZYDLO.replace("currentColor", c)]
		_svg[klucz] = _rasteryzuj(tresc, skala)
	return _svg[klucz]

static func _rasteryzuj(tresc: String, skala: float) -> Texture2D:
	var img := Image.new()
	if img.load_svg_from_string(tresc, skala) != OK:
		return null
	return ImageTexture.create_from_image(img)

## Portret: kwadrat wokół głowy z malowanego arkusza postaci.
static func portret(id: int) -> Texture2D:
	if _portrety.has(id):
		return _portrety[id]
	var tex: Texture2D = load("res://teatr/obrazy/F01-%03d.png" % id)
	var Aktor = load("res://teatr/obsada/aktor.gd")
	var u: Array = Aktor.UKLAD[id - 1]
	var glowa := Vector2(u[9], u[10])
	var bok := 300.0 if id <= 4 else 360.0
	var a := AtlasTexture.new()
	a.atlas = tex
	a.region = Rect2(clampf(glowa.x - bok * 0.5, 0, tex.get_width() - bok), clampf(glowa.y - bok * 0.45, 0, tex.get_height() - bok), bok, bok)
	_portrety[id] = a
	return a

static func kolor_postaci(id: int) -> Color:
	return Color(Katalog.postac(id).kolor)

# ------------------------------------------------------------ rysowanie

## Obraz w oprawie: wnętrze przycięte do kształtu ("kwadrat", "kolo", "romb"),
## na wierzchu malowana rama ("ramy.N", "kregi.N") albo złocony brzeg (romb).
static func rysuj_obraz(ci: CanvasItem, r: Rect2, obraz: Texture2D, ksztalt := "kwadrat", rama := "", jasnosc := Color.WHITE) -> void:
	var okno := r
	match ksztalt:
		"kwadrat": okno = r.grow(-r.size.x * 0.105)
		"kolo": okno = r.grow(-r.size.x * 0.085)
		"romb": okno = r.grow(-r.size.x * 0.06)
	var punkty := _ksztalt(okno, ksztalt)
	if ksztalt == "romb":
		var zew := _ksztalt(r, "romb")
		var kol := PackedColorArray([Color("#573c24"), ZLOTO, Color("#72583b"), Color("#362c1c")])
		ci.draw_polygon(zew, kol)
	ci.draw_colored_polygon(punkty, Color(0.05, 0.055, 0.055))
	if obraz != null:
		var baza := obraz
		var region := Rect2(Vector2.ZERO, obraz.get_size())
		if obraz is AtlasTexture:
			baza = (obraz as AtlasTexture).atlas
			region = (obraz as AtlasTexture).region
		var wym := baza.get_size()
		var uv := PackedVector2Array()
		for p in punkty:
			var t := (p - okno.position) / okno.size
			uv.append((region.position + t * region.size) / wym)
		ci.draw_colored_polygon(punkty, jasnosc, uv, baza)
	# Cień wewnątrz okna (winieta obrazu).
	if ksztalt == "kolo":
		var sr := okno.get_center()
		var pr := okno.size.x * 0.5
		ci.draw_arc(sr, pr - 3, 0, TAU, 48, Color(0.04, 0.03, 0.02, 0.45), 6, true)
	if rama != "":
		var t := ikona(rama)
		if t != null:
			ci.draw_texture_rect(t, r, false)

static func _ksztalt(r: Rect2, ksztalt: String) -> PackedVector2Array:
	var p := PackedVector2Array()
	match ksztalt:
		"kolo":
			var c := r.get_center()
			for i in range(48):
				var a := TAU * i / 48.0
				p.append(c + Vector2(cos(a) * r.size.x * 0.5, sin(a) * r.size.y * 0.5))
		"romb":
			var c := r.get_center()
			p.append_array([Vector2(c.x, r.position.y), Vector2(r.end.x, c.y), Vector2(c.x, r.end.y), Vector2(r.position.x, c.y)])
		_:
			var k := r.size.x * 0.07
			for naroznik in [[r.end - Vector2(k, k), 0.0], [Vector2(r.position.x + k, r.end.y - k), PI * 0.5], [r.position + Vector2(k, k), PI], [Vector2(r.end.x - k, r.position.y + k), PI * 1.5]]:
				for s in range(6):
					var a: float = naroznik[1] + PI * 0.5 * s / 5.0
					p.append(naroznik[0] + Vector2(cos(a), sin(a)) * k)
	return p

## Pasek z malowanego pigmentu (wiersz 0 krew, 1 skupienie, 2 zieleń,
## 3 żar, 4 fiolet, 5 noc). Kształt z wcięciami na końcach, podział na
## segmenty, światło u góry i cień u dołu jak .gauge w rundzie VII.
static func rysuj_pasek(ci: CanvasItem, r: Rect2, ile: float, wiersz := 0, ciecia := 1, wciecie := true, slad := -1.0) -> void:
	var w := r.size.x
	var h := r.size.y
	var k := minf(7.0, h * 0.4) if wciecie else 0.0
	var ksztalt := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x - k, r.position.y + h * 0.5),
		r.end, Vector2(r.position.x, r.end.y), Vector2(r.position.x + k, r.position.y + h * 0.5)])
	var obrys := Geometry2D.offset_polygon(ksztalt, 2.0)
	if not obrys.is_empty():
		ci.draw_colored_polygon(obrys[0], BRZEG.darkened(0.15))
	var obrys1 := Geometry2D.offset_polygon(ksztalt, 1.0)
	if not obrys1.is_empty():
		ci.draw_colored_polygon(obrys1[0], Color(0, 0, 0, 0.95))
	ci.draw_polygon(ksztalt, PackedColorArray([Color("#0b0706"), Color("#0b0706"), Color("#181410"), Color("#25201a"), Color("#25201a"), Color("#181410")]))
	var pig := ikona("pigment.%d" % wiersz) as AtlasTexture
	var rysuj_wypelnienie := func(udzial: float, kolor: Color) -> void:
		if udzial <= 0.001:
			return
		var ciecie := PackedVector2Array([r.position - Vector2(1, 1), Vector2(r.position.x + w * clampf(udzial, 0, 1), r.position.y - 1),
			Vector2(r.position.x + w * clampf(udzial, 0, 1), r.end.y + 1), Vector2(r.position.x - 1, r.end.y + 1)])
		for wiel in Geometry2D.intersect_polygons(ksztalt, ciecie):
			var uv := PackedVector2Array()
			var atlas := pig.atlas
			var wym := atlas.get_size()
			for p in wiel:
				var t := (p - r.position) / r.size
				uv.append((pig.region.position + Vector2(t.x * pig.region.size.x, t.y * pig.region.size.y)) / wym)
			ci.draw_colored_polygon(wiel, kolor, uv, atlas)
	if slad > ile:
		rysuj_wypelnienie.call(slad, Color(1.4, 1.2, 1.0, 0.45))
	rysuj_wypelnienie.call(ile, Color.WHITE)
	# Segmenty.
	if ciecia > 1:
		for i in range(1, ciecia):
			var x := r.position.x + w * i / float(ciecia)
			ci.draw_line(Vector2(x, r.position.y + 1), Vector2(x, r.end.y - 1), Color(0.08, 0.07, 0.055, 0.86), 2.0)
	ci.draw_line(Vector2(r.position.x + k + 1, r.position.y + 1), Vector2(r.end.x - k - 1, r.position.y + 1), Color(0.97, 0.83, 0.6, 0.38), 1.0)
	ci.draw_rect(Rect2(r.position.x + k, r.end.y - 3, w - 2 * k, 3), Color(0.035, 0.024, 0.024, 0.45))

## Napis z cieniem (text-shadow 0 2px 3px #000) i obwódką.
static func tekst(ci: CanvasItem, pozycja: Vector2, t: String, rozmiar: int, kolor: Color, wyrownanie := HORIZONTAL_ALIGNMENT_LEFT, szer := -1.0, f: Font = null, obwodka := 4) -> void:
	if f == null:
		f = czcionka()
	ci.draw_string(f, pozycja + Vector2(0, 2), t, wyrownanie, szer, rozmiar, Color(0, 0, 0, 0.75 * kolor.a))
	if obwodka > 0:
		ci.draw_string_outline(f, pozycja, t, wyrownanie, szer, rozmiar, obwodka, Color(0.02, 0.015, 0.01, 0.7 * kolor.a))
	ci.draw_string(f, pozycja, t, wyrownanie, szer, rozmiar, kolor)

static func szerokosc(t: String, rozmiar: int, f: Font = null) -> float:
	if f == null:
		f = czcionka()
	return f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, rozmiar).x

## Nagłówek grupy: wersaliki ze złotymi liniami po bokach (.caption).
static func naglowek(ci: CanvasItem, srodek_x: float, y: float, t: String, szer: float, kolor := ZLOTO) -> void:
	var f := kapitaliki()
	var tw := szerokosc(t, 14, f)
	var lewo := srodek_x - tw * 0.5
	tekst(ci, Vector2(lewo, y + 5), t, 14, kolor, HORIZONTAL_ALIGNMENT_LEFT, -1, f, 3)
	var brz := Color(BRZEG.r, BRZEG.g, BRZEG.b, 0.9)
	var a := srodek_x - szer * 0.5
	var b := srodek_x + szer * 0.5
	_linia_zanikajaca(ci, Vector2(a, y), Vector2(lewo - 10, y), brz)
	_linia_zanikajaca(ci, Vector2(b, y), Vector2(lewo + tw + 10, y), brz)

static func _linia_zanikajaca(ci: CanvasItem, od: Vector2, do_: Vector2, kolor: Color) -> void:
	var n := 12
	for i in range(n):
		var t0 := i / float(n)
		var t1 := (i + 1) / float(n)
		ci.draw_line(od.lerp(do_, t0), od.lerp(do_, t1), Color(kolor.r, kolor.g, kolor.b, kolor.a * t1), 1.0)

## Tytuł z gałązkami paproci po obu stronach (.decor).
static func tytul(ci: CanvasItem, srodek: Vector2, t: String, rozmiar := 30, kolor := Color("#f8e4ba"), skala_galazki := 0.85) -> void:
	var tw := szerokosc(t, rozmiar)
	tekst(ci, Vector2(srodek.x - tw * 0.5, srodek.y + rozmiar * 0.33), t, rozmiar, kolor, HORIZONTAL_ALIGNMENT_LEFT, -1, null, 5)
	var g := paproc(Color("#dcb273"), skala_galazki)
	if g == null:
		return
	var gs := g.get_size()
	var y := srodek.y - gs.y * 0.5
	ci.draw_texture(g, Vector2(srodek.x - tw * 0.5 - 12 - gs.x, y))
	ci.draw_texture_rect(g, Rect2(srodek.x + tw * 0.5 + 12 + gs.x, y, -gs.x, gs.y), false)

## Znak z atlasu w miękko gasnącym kole (maska radialna jak w belce).
static func rysuj_znak(ci: CanvasItem, srodek: Vector2, promien: float, obraz: Texture2D, jasnosc := Color.WHITE) -> void:
	if obraz == null:
		return
	var baza := obraz
	var region := Rect2(Vector2.ZERO, obraz.get_size())
	if obraz is AtlasTexture:
		baza = (obraz as AtlasTexture).atlas
		region = (obraz as AtlasTexture).region
	var wym := baza.get_size()
	var uv_dla := func(p: Vector2) -> Vector2:
		var t := (p - (srodek - Vector2(promien, promien))) / (promien * 2.0)
		return (region.position + t * region.size) / wym
	var n := 32
	var wew := PackedVector2Array()
	var uvw := PackedVector2Array()
	for i in range(n):
		var a := TAU * i / n
		var p := srodek + Vector2(cos(a), sin(a)) * promien * 0.62
		wew.append(p)
		uvw.append(uv_dla.call(p))
	ci.draw_colored_polygon(wew, jasnosc, uvw, baza)
	for i in range(n):
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var p0 := srodek + Vector2(cos(a0), sin(a0)) * promien * 0.62
		var p1 := srodek + Vector2(cos(a1), sin(a1)) * promien * 0.62
		var q1 := srodek + Vector2(cos(a1), sin(a1)) * promien
		var q0 := srodek + Vector2(cos(a0), sin(a0)) * promien
		var zero := Color(jasnosc.r, jasnosc.g, jasnosc.b, 0)
		ci.draw_primitive(PackedVector2Array([p0, p1, q1, q0]), PackedColorArray([jasnosc, jasnosc, zero, zero]),
			PackedVector2Array([uv_dla.call(p0), uv_dla.call(p1), uv_dla.call(q1), uv_dla.call(q0)]), baza)

## Ozdobny narożnik ekranu (dwie linie i romb).
static func naroznik(ci: CanvasItem, p: Vector2, sx: float, sy: float, kolor := Color(0.706, 0.525, 0.286, 0.72)) -> void:
	_linia_zanikajaca(ci, p + Vector2(58 * sx, 0), p, kolor)
	_linia_zanikajaca(ci, p + Vector2(0, 58 * sy), p, kolor)
	var c := p + Vector2(8 * sx, 8 * sy)
	var romb := PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0), c + Vector2(0, -5)])
	ci.draw_polyline(romb, kolor, 1.0, true)

## Okrągły przycisk narzędzi (#toolbar): ciemne koło, mosiężna obwódka.
static func rysuj_przycisk_okragly(ci: CanvasItem, srodek: Vector2, promien: float, ikona_svg: String, jasny: bool) -> void:
	ci.draw_circle(srodek + Vector2(0, 2), promien + 1, Color(0, 0, 0, 0.45))
	ci.draw_circle(srodek, promien, Color("#1a1a15"))
	ci.draw_circle(srodek, promien * 0.7, Color("#24251e"))
	ci.draw_arc(srodek, promien - 3.5, 0, TAU, 40, Color(0.47, 0.4, 0.29, 0.35), 1.0, true)
	ci.draw_arc(srodek, promien, 0, TAU, 40, ZLOTO if jasny else Color(0.68, 0.545, 0.337, 0.45), 1.2, true)
	var t := svg(ikona_svg, Color("#ffe8b3") if jasny else Color("#e0cba3"), 22)
	if t != null:
		ci.draw_texture(t, srodek - t.get_size() * 0.5)
