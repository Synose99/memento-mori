extends RefCounted
## Opcjonalne uzupełnienie Styl dla HUD i panelu F2. Źródła to bitwa/oprawa.js
## (icons) i bitwa/zasady.js (pictures). Nie zmienia słowników ani pamięci Styl.

const BAZA := preload("res://skrypty/widok/styl.gd")
const DODATKOWE := {
	"sound": "M3 9h4l5-4v14l-5-4H3z M15 8q4 4 0 8m3-11q7 7 0 14",
	"mute": "M3 9h4l5-4v14l-5-4H3z M16 9l6 6m-6 0 6-6",
	"full": "M3 9V3h6m6 0h6v6m0 6v6h-6m-6 0H3v-6",
	"restart": "M5 4v6h6M5 10a8 8 0 1 1 0 6",
	"copy": "M8 9h12v13H8z M15 6V2H3v14h2",
	"play": "M6 3l14 9-14 9z"
}
static var _tekstury: Dictionary[String, Texture2D] = {}

## Styl.svg używa strzałki przy literówce. Tutaj brak symbolu daje null.
static func svg(nazwa: String, kolor: Color = Color("#e0cba3"), rozmiar: int = 24) -> Texture2D:
	if rozmiar < 1:
		return null
	if not DODATKOWE.has(nazwa):
		return BAZA.svg(nazwa, kolor, rozmiar) if BAZA.SCIEZKI.has(nazwa) else null
	var klucz := "%s|%s|%d" % [nazwa, kolor.to_html(), rozmiar]
	if _tekstury.has(klucz):
		return _tekstury[klucz]
	var obraz := _obraz(nazwa, kolor, rozmiar)
	if obraz == null:
		return null
	var ikona := ImageTexture.create_from_image(obraz)
	if _tekstury.size() >= 96:
		_tekstury.erase(_tekstury.keys()[0])
	_tekstury[klucz] = ikona
	return ikona

static func _obraz(nazwa: String, kolor: Color, rozmiar: int) -> Image:
	var svg_xml := '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><path d="%s" fill="none" stroke="#%s" stroke-opacity="%f" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/></svg>' % [DODATKOWE[nazwa], kolor.to_html(false), kolor.a]
	var obraz := Image.new()
	if obraz.load_svg_from_string(svg_xml, rozmiar / 24.0) != OK:
		return null
	return obraz

## Do wywołania z _draw() obok przycisków Styl.rysuj_przycisk_okragly.
static func rysuj_przycisk_okragly(ci: CanvasItem, srodek: Vector2, promien: float, nazwa: String, jasny: bool) -> void:
	if not DODATKOWE.has(nazwa):
		if BAZA.SCIEZKI.has(nazwa):
			BAZA.rysuj_przycisk_okragly(ci, srodek, promien, nazwa, jasny)
		return
	var t := svg(nazwa, Color("#ffe8b3") if jasny else Color("#e0cba3"), 22)
	if t == null:
		return
	ci.draw_circle(srodek + Vector2(0, 2), promien + 1, Color(0, 0, 0, 0.45))
	ci.draw_circle(srodek, promien, Color("#1a1a15"))
	ci.draw_circle(srodek, promien * 0.7, Color("#24251e"))
	ci.draw_arc(srodek, promien - 3.5, 0, TAU, 40, Color(0.47, 0.4, 0.29, 0.35), 1.0, true)
	ci.draw_arc(srodek, promien, 0, TAU, 40, BAZA.ZLOTO if jasny else Color(0.68, 0.545, 0.337, 0.45), 1.2, true)
	ci.draw_texture(t, srodek - t.get_size() * 0.5)
