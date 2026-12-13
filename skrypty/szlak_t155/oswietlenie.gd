extends RefCounted
## Wspólne źródła dla ośmiu aktorów pola i dwóch aktorów teatru F01.
## Wywołanie po Pole._process oraz Obraz.ustaw z zegara tła.

const FARBA := preload("res://skrypty/szlak_t155/oswietlenie.gdshader")
const KADR := Vector2(1600, 900)

# Na polu zostaje oryginalny cień kontaktowy. Rzut jest dzieckiem aktora,
# więc dziedziczy jego widoczność i znika razem z nim przy wymianie składu.
# Ta sama ArrayMesh jest już ugięta przez AktorPola.zastosuj.
class Rzut extends Node2D:
	func _draw() -> void:
		var aktor := get_parent()
		if aktor._png == null:
			return
		var skala: float = aktor._skala
		draw_set_transform(-aktor._zero * skala, 0.0, Vector2.ONE * skala)
		var barwa := Color(.012, .009, .006, 1.)
		if aktor._siatka:
			draw_mesh(aktor._siatka, aktor._png, Transform2D.IDENTITY, barwa)
		else:
			draw_texture(aktor._png, Vector2.ZERO, barwa)


var _pozycje := PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
var _barwy := PackedVector3Array([Vector3.ZERO, Vector3.ZERO])
var _zasieg := PackedFloat32Array([1., 1.])
var _kierunki := PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
var _odbite := PackedVector3Array([Vector3.ZERO, Vector3.ZERO])


func aktualizuj(pole: Node2D, zblizenie: Node2D, pokoj: Dictionary, zrodla: PackedVector4Array) -> void:
	var blisko := zblizenie.visible
	if (not blisko and not pole.visible) or zrodla.size() < 2:
		return
	# Lampy podążają za faktycznym kadrowaniem Sprite2D. Skala i przesunięcie
	# kamery pola są wspólne dla malowidła i aktorów, liczymy w jego układzie.
	var tlo: Sprite2D = zblizenie.tlo if blisko else pole.tlo
	if not tlo.texture:
		return
	var rozmiar := tlo.texture.get_size() * tlo.scale
	for i: int in range(2):
		var z := zrodla[i]
		var lampa: Dictionary = pokoj.lights[i]
		var rgb := Color.from_string(lampa.color, Color.WHITE)
		_pozycje[i] = tlo.position + Vector2(z.x, z.y) * rozmiar
		_barwy[i] = Vector3(rgb.r, rgb.g, rgb.b)
		_zasieg[i] = maxf(1., float(lampa.range) * rozmiar.y * .90)
	if blisko:
		var obraz: Node2D = zblizenie.obraz
		for i: int in range(2):
			var aktor: Node2D = obraz.lewy if i == 0 else obraz.prawy
			var os := _oblicz(aktor, pokoj, zrodla, true)
			# Teatr sam wylicza czar, pigment, odbicia w wodzie i ekspozycję.
			# Zastępujemy wyłącznie statyczne światło pokoju, również w trybie lekkim.
			obraz.farby[i].set_shader_parameter("swiatlo_pokoju", _odbite[0] + _odbite[1])
			_obroc_cien(obraz.cienie[i], aktor.position, os)
	else:
		for j in pole.aktorzy:
			var aktor: Node2D = pole.aktorzy[j]
			var os := _oblicz(aktor, pokoj, zrodla, false)
			_na_polu(aktor, pokoj, os)
			pole.cienie[j].modulate.a = aktor.modulate.a


# Wynik to przesunięcie i głębokość rzutu na jednostkę wzrostu oraz krycie.
func _oblicz(aktor: Node2D, pokoj: Dictionary, zrodla: PackedVector4Array, blisko: bool) -> Vector3:
	var piers: Vector2 = aktor.position + aktor.punkt("piers")
	var rzut := Vector2.ZERO
	var waga := 0.
	for i: int in range(2):
		var lampa: Dictionary = pokoj.lights[i]
		var d := _pozycje[i] - piers
		var z := float(lampa.z)
		var sila := zrodla[i].w * exp(-d.length_squared() / (_zasieg[i]*_zasieg[i]))
		_kierunki[i] = d.normalized()
		_odbite[i] = _barwy[i] * sila * ((.081+.067*z) if blisko else (.16+.075*z))
		var udzial := sila * float(lampa.shadow)
		# Niskie światło wydłuża cień. W pobliżu osi źródła przechodzi on
		# płynnie pod stopami, bez odwracania na granicy dwóch połówek kadru.
		var wysokosc := maxf(80., aktor.position.y - _pozycje[i].y)
		var skos := .56 * d.x / (absf(d.x) + wysokosc*.41 + z*262.)
		var glebia := clampf(.13 + z*.17 - wysokosc*.0001, .10, .23)
		rzut += Vector2(skos, -glebia) * udzial
		waga += udzial
	rzut /= maxf(.001, waga)
	return Vector3(rzut.x, rzut.y, clampf(.39*waga, 0., .45))


func _na_polu(aktor: Node2D, pokoj: Dictionary, os: Vector3) -> void:
	var cien := aktor.get_node_or_null("RzutSzlaku") as Rzut
	if not cien:
		cien = Rzut.new()
		cien.name = "RzutSzlaku"
		cien.z_index = -2
		aktor.add_child(cien)
	cien.transform = Transform2D(Vector2.RIGHT, Vector2(os.x, os.y), Vector2.ZERO)
	cien.self_modulate.a = os.z
	if aktor.material == null:
		var farba := ShaderMaterial.new()
		farba.shader = FARBA
		aktor.material = farba
	var mat := aktor.material as ShaderMaterial
	if mat == null or mat.shader != FARBA:
		return
	mat.set_shader_parameter("stopy_uv", aktor._zero / Vector2(1024, 1536))
	mat.set_shader_parameter("otoczenie", Color.from_string(pokoj.ambient, Color.WHITE))
	mat.set_shader_parameter("ekspozycja", clampf(1. + (float(pokoj.exposure)-1.21)*.14, .94, 1.06))
	mat.set_shader_parameter("kierunek", _kierunki)
	mat.set_shader_parameter("odbite", _odbite)


func _obroc_cien(cien: Node2D, stopy: Vector2, os: Vector3) -> void:
	# Baza użyta w teatr/pracownia.gd, klasa Cien. Zmieniamy drugą oś
	# istniejącego rzutu, utrzymując oba punkty kontaktu na ich miejscu.
	var baza := .39 if stopy.x > KADR.x*.5 else -.39
	var y := Vector2(os.x-baza, os.y) / -.204
	var m := Transform2D(Vector2.RIGHT, y, Vector2.ZERO)
	m.origin = stopy - m*stopy
	cien.transform = m
	cien.self_modulate.a = .70 + .66 * os.z
