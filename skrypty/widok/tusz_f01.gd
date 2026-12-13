extends Node2D
## F01 • warstwa za aktorem lub pełną ilustracją. Wywołania w głównym wątku.
## Pracuje na istniejącej ArrayMesh. Nie wymaga drugiego liczenia póz.
const PROGRAM: Shader = preload("res://zasoby/f01_kontur/kontur.gdshader")
const NAZWA := &"KonturF01"
const DOMYSLNA_SILA := 1.0
const OSIE := [
	[Vector3(535,139,201), Vector3(884,270,211), Vector3(285,814,202), 0.63],
	[Vector3(641,175,227), Vector3(866,213,167), Vector3(888,440,197), 0.66],
	[Vector3(457,159,192), Vector3(870,360,232), Vector3(366,788,163), 0.67],
	[Vector3(531,166,193), Vector3(934,314,229), Vector3(248,847,167), 0.70],
	[Vector3(329,396,212), Vector3(165,701,204), Vector3(575,93,253), 0.62],
	[Vector3(277,353,245), Vector3(155,817,241), Vector3(85,1042,220), 0.36],
	[Vector3(507,196,186), Vector3(148,439,191), Vector3(124,619,184), 0.29],
	[Vector3(272,264,181), Vector3(127,462,201), Vector3(209,94,208), 0.32],
]
static var _prostokat: ArrayMesh
var _rysunek: MultiMesh
var _obraz: Texture2D
var _ostatni_id := 0
var _sila := -1.0
var _os := Vector2.ZERO
var _skala := 0.0
var _pioro: ShaderMaterial

## Wywołaj po ustaw(id, wysokosc) lub po zmianie postaci w zbliżeniu.
static func aktor(a: Node2D, sila: float = DOMYSLNA_SILA) -> void:
	var id := int(a.get("_id"))
	if id < 1 or id > 8:
		return
	var tusz: Variant = _pod(a)
	var siatka := a.get("_siatka") as ArrayMesh
	var obraz := a.get("_png") as Texture2D
	var zero: Vector2 = a.get("_zero")
	tusz._ustaw(id, siatka, obraz, zero, float(a.get("_skala")), sila)

## Dla TextureRect pełnej sylwetki 2:3 z menu. Nie stosuj do kwadratowej ikony.
static func menu(prostokat: TextureRect, id: int, sila: float = DOMYSLNA_SILA) -> void:
	var tusz: Variant = _pod(prostokat)
	tusz._ustaw(id, _plansza(), prostokat.texture, Vector2.ZERO, 1.0, sila)
	if not prostokat.resized.is_connected(tusz._dopasuj_menu):
		prostokat.resized.connect(tusz._dopasuj_menu)
	tusz._dopasuj_menu()

static func _pod(a: CanvasItem) -> Node2D:
	var wpis := a.get_node_or_null(NodePath(String(NAZWA)))
	if wpis != null:
		return wpis as Node2D
	var warstwa := Node2D.new()
	warstwa.set_script(load("res://skrypty/widok/tusz_f01.gd"))
	warstwa.name = NAZWA
	warstwa.show_behind_parent = true
	warstwa.use_parent_material = false
	a.add_child(warstwa)
	return warstwa

func _dopasuj_menu() -> void:
	var widok := get_parent() as TextureRect
	if widok == null:
		return
	var s := minf(widok.size.x / 1024.0, widok.size.y / 1536.0)
	scale = Vector2.ONE * s
	position = Vector2.ZERO
	if widok.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED:
		position = 0.5 * (widok.size - Vector2(1024, 1536) * s)

func _ustaw(id: int, siatka: ArrayMesh, obraz: Texture2D, zero: Vector2, skala_aktora: float, sila: float) -> void:
	if obraz == null or sila <= 0.0 or id < 1 or id > 8:
		visible = false
		return
	visible = true
	if siatka == null:
		siatka = _plansza()
	if _rysunek != null and _rysunek.mesh == siatka and _obraz == obraz and id == _ostatni_id and is_equal_approx(sila, _sila) and _os == zero and is_equal_approx(_skala, skala_aktora):
		return
	_os = zero
	_skala = skala_aktora
	_ostatni_id = id
	_obraz = obraz
	_sila = sila
	if _pioro == null:
		_pioro = ShaderMaterial.new()
		_pioro.shader = PROGRAM
		material = _pioro
	var strefy: Array = OSIE[id - 1]
	_pioro.set_shader_parameter("twarz", strefy[0])
	_pioro.set_shader_parameter("gest", strefy[1])
	_pioro.set_shader_parameter("detal", strefy[2])
	_pioro.set_shader_parameter("nacisk_detalu", strefy[3])
	_pioro.set_shader_parameter("grubosc_px", 17.0 * clampf(sila, 0.0, 1.65))
	if _rysunek == null:
		_rysunek = MultiMesh.new()
		_rysunek.transform_format = MultiMesh.TRANSFORM_2D
		_rysunek.use_custom_data = true
		_rysunek.instance_count = 18
		_rysunek.custom_aabb = AABB(Vector3(-960, -960, -2), Vector3(3020, 3500, 4))
		# Dwa obiegi domykają też cienkie, wystające elementy stroju i dłoni.
		for i in range(18):
			var kat := TAU * float(i) / 12.0 if i < 12 else TAU * (float(i - 12) + 0.25) / 6.0
			var d := Vector2.from_angle(kat) * (1.0 if i < 12 else 0.49)
			_rysunek.set_instance_transform_2d(i, Transform2D.IDENTITY)
			_rysunek.set_instance_custom_data(i, Color(0.5 + 0.5*d.x, 0.5 + 0.5*d.y, 0.0, 1.0))
	_rysunek.mesh = siatka
	queue_redraw()

func _draw() -> void:
	if _rysunek == null or _obraz == null:
		return
	draw_set_transform(-_os * _skala, 0.0, Vector2.ONE * _skala)
	draw_multimesh(_rysunek, _obraz)

## Ten sam nacisk pędzla na statycznej karcie. Tylko jedna siatka dla całego menu.
static func _plansza() -> ArrayMesh:
	if _prostokat != null:
		return _prostokat
	var v := PackedVector2Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	for y in range(97):
		for x in range(65):
			v.append(Vector2(x*16, y*16))
			uv.append(Vector2(x/64.0, y/96.0))
			if x < 64 and y < 96:
				var p := y*65 + x
				idx.append_array(PackedInt32Array([p,p+1,p+65,p+1,p+66,p+65]))
	var buf: Array = []
	buf.resize(Mesh.ARRAY_MAX)
	buf[Mesh.ARRAY_VERTEX] = v
	buf[Mesh.ARRAY_TEX_UV] = uv
	buf[Mesh.ARRAY_INDEX] = idx
	_prostokat = ArrayMesh.new()
	_prostokat.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, buf)
	_prostokat.custom_aabb = AABB(Vector3(-64,-64,-1), Vector3(1152,1664,2))
	return _prostokat
