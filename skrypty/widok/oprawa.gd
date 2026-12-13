extends RefCounted
## Wspólne elementy okien na płótnie gry (1600 × 900). Tekst i kontrolki
## pozostają natywne, malowane są tylko zdobienia i maski malowideł.
const ATRAMENT := Color("#091112")
const LINIA := Color("#ac844e70")
const IKONY := preload("res://f01/ikony_f01.gd")

static func pole(rodzic: Node, r: Rect2) -> Control:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rodzic.add_child(c)
	c.position = r.position
	c.size = r.size
	return c

static func napis(rodzic: Node, r: Rect2, tekst: String, px := 18, kolor := Styl.PAPIER,
		font: Font = null, wyrownanie := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var n := Label.new()
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	n.text = tekst
	n.horizontal_alignment = wyrownanie
	n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	n.add_theme_font_override("font", font if font != null else Styl.sans())
	n.add_theme_font_size_override("font_size", px)
	n.add_theme_color_override("font_color", kolor)
	n.add_theme_constant_override("outline_size", 3)
	n.add_theme_color_override("font_outline_color", Color("#060706bf"))
	n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	rodzic.add_child(n)
	n.position = r.position
	n.size = r.size
	return n

static func tytul(rodzic: Node, r: Rect2, tekst: String, px := 33, kolor := Styl.PAPIER) -> Label:
	return napis(rodzic, r, tekst, px, kolor, Styl.czcionka(), HORIZONTAL_ALIGNMENT_CENTER)

static func podpis(rodzic: Node, r: Rect2, tekst: String, px := 14, kolor := Styl.ZLOTO) -> Label:
	return napis(rodzic, r, tekst.to_upper(), px, kolor, Styl.kapitaliki(), HORIZONTAL_ALIGNMENT_CENTER)

static func opis(rodzic: Node, r: Rect2, tekst: String, px := 17, kolor := Styl.KURZ) -> Label:
	var n := napis(rodzic, r, tekst, px, kolor)
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n.add_theme_constant_override("line_spacing", 3)
	return n

static func linia(rodzic: Node, r: Rect2, kolor := LINIA) -> void:
	var c := ColorRect.new()
	c.color = kolor
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rodzic.add_child(c)
	c.position = r.position
	c.size = r.size

static func obraz(rodzic: Node, r: Rect2, tex: Texture2D, forma := "kwadrat", rama := "ramy.0") -> Control:
	var c := pole(rodzic, r)
	c.draw.connect(func() -> void:
		Styl.rysuj_obraz(c, Rect2(Vector2.ZERO, c.size), tex, forma, rama))
	return c

static func przycisk(rodzic: Node, r: Rect2, tekst: String, akcja: Callable, px := 18, glowny := false) -> Button:
	var b := Button.new()
	b.text = tekst
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", px)
	b.add_theme_font_override("font", Styl.czcionka() if glowny else Styl.sans(true))
	if not glowny:
		b.add_theme_stylebox_override("normal", Styl.ramka(Color("#0b1214c5"), Color("#927444a0"), 1, 3))
		b.add_theme_stylebox_override("hover", Styl.ramka(Color("#42351e"), Styl.ZLOTO, 1, 3))
		b.add_theme_stylebox_override("pressed", Styl.ramka(Color("#2e291d"), Styl.MOSIADZ, 1, 3))
		b.add_theme_stylebox_override("disabled", Styl.ramka(Color("#11100d"), Color("#544b3e"), 1, 3))
		b.add_theme_color_override("font_color", Styl.PAPIER)
	if akcja.is_valid():
		b.pressed.connect(akcja)
	rodzic.add_child(b)
	b.position = r.position
	b.size = r.size
	return b

static func ikona(rodzic: Node, r: Rect2, kod: String, wskazowka: String, akcja: Callable) -> Button:
	var b := przycisk(rodzic, r, "", akcja)
	b.icon = IKONY.svg(kod, Styl.ZLOTO, 22)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = wskazowka
	return b

static func zaslona(rodzic: Node, alfa := 0.66) -> ColorRect:
	var c := ColorRect.new()
	c.color = Color(0.008, 0.014, 0.017, alfa)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	rodzic.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c

static func panel(rodzic: Node, r: Rect2) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", Styl.panel())
	rodzic.add_child(p)
	p.position = r.position
	p.size = r.size
	return p

static func oproznij(c: Node) -> void:
	for dziecko in c.get_children():
		c.remove_child(dziecko)
		dziecko.queue_free()

static func pokaz(c: Control) -> void:
	if Ustawienia.ogranicz_ruch:
		return
	c.modulate.a = 0
	c.create_tween().tween_property(c, "modulate:a", 1.0, 0.18)
