extends Node2D
## F01 II • warstwa aktora. Czas bezwzględny, 48 próbek/s.
## Wierzchołki i kości w pikselach oryginalnego obrazu, projekcja ortograficzna.
const PUNKTY := ["dlon", "druga", "oko", "glowa", "piers", "brzuch", "stopa", "tyl", "rekwizyt"]
const UKLAD := [
	[12, 1524, 417, 884, 293, 275, 719, 549, 117, 505, 133, 440, 430, 438, 626, 744, 1506, 114, 1494, 869, 183],
	[3, 1533, 380, 867, 212, 339, 746, 652, 152, 556, 145, 463, 367, 377, 556, 614, 1507, 179, 1510, 890, 438],
	[6, 1528, 391, 869, 367, 350, 717, 474, 131, 428, 152, 429, 431, 420, 665, 660, 1507, 133, 1511, 375, 903],
	[8, 1526, 443, 927, 327, 300, 691, 543, 156, 473, 158, 427, 433, 408, 656, 826, 1500, 87, 1504, 262, 854],
	[14, 1512, 543, 151, 692, 743, 1063, 337, 360, 374, 382, 529, 486, 641, 706, 228, 1475, 843, 1476, 569, 103],
	[119, 1439, 559, 165, 818, 768, 690, 300, 319, 333, 374, 486, 566, 599, 757, 155, 1408, 903, 1400, 490, 933],
	[5, 1528, 502, 145, 430, 610, 794, 510, 166, 551, 177, 554, 422, 522, 577, 456, 1506, 536, 1514, 616, 751],
	[80, 1494, 491, 121, 453, 320, 483, 273, 248, 316, 239, 487, 425, 564, 682, 153, 1470, 849, 1458, 285, 404],
]
var _id: int = 0
var _png: Texture2D
var _siatka: ArrayMesh
var _skala: float = 1.0
var _zero := Vector2.ZERO
var _spoczynek := PackedVector2Array()
var _model := PackedVector3Array()
var _kotwice := PackedFloat32Array()
var _liczba_wag := 3
var _wagi := PackedFloat32Array()
var _kosci := PackedInt32Array()
var _pozycje := PackedVector2Array()
var _liczba: int = 0

var _web: JavaScriptObject

func ustaw(id: int, wysokosc: float) -> void:
	var nowy := clampi(id, 1, 8)
	var u: Array = UKLAD[nowy - 1]
	_zero = Vector2(u[2], u[1])
	_skala = maxf(wysokosc, 1.0) / float(u[1] - u[0])
	if nowy != _id:
		_id = nowy
		_png = load("res://teatr/obrazy/F01-%03d.png" % _id) as Texture2D
		_siatka = null
		_wczytaj()
		if OS.has_feature("web") and _liczba_wag==8:
			_web = JavaScriptBridge.get_interface("MMTeatrMost")
			if _web != null:
				var plik := FileAccess.get_file_as_bytes("res://teatr/obsada/f01_%02d.bin" % _id)
				if not _web.model(_id,Marshalls.raw_to_base64(plik)):
					_web = null
	queue_redraw()

func _wczytaj() -> void:
	var plik := FileAccess.open("res://teatr/obsada/f01_%02d.bin" % _id, FileAccess.READ)
	if plik == null:
		return
	var n := plik.get_32()
	var m := plik.get_32()
	_liczba = plik.get_32()
	var ile := n + PUNKTY.size()
	var xy := plik.get_buffer(ile * 8).to_float32_array()
	_spoczynek.resize(ile)
	for i in range(ile):
		_spoczynek[i] = Vector2(xy[i * 2], xy[i * 2 + 1])
	var glebia := plik.get_buffer(ile * 4).to_float32_array()
	_model.resize(ile)
	for i in range(ile):
		_model[i] = Vector3(_spoczynek[i].x, _spoczynek[i].y, glebia[i])
	_kosci = plik.get_buffer(ile * 12).to_int32_array()
	_wagi = plik.get_buffer(ile * 12).to_float32_array()
	var indeks := plik.get_buffer(m * 4).to_int32_array()
	_liczba_wag = 3
	_kotwice.clear()
	# Stary prefiks zachowuje zgodność z I wydaniem obsady.
	var znaki := PUNKTY.size() * 6 * 4
	if plik.get_length() - plik.get_position() >= znaki + ile * 64:
		_kotwice = plik.get_buffer(znaki).to_float32_array()
		_liczba_wag = 8
		_kosci = plik.get_buffer(ile * 32).to_int32_array()
		_wagi = plik.get_buffer(ile * 32).to_float32_array()
	plik.close()
	_pozycje = _spoczynek.duplicate()
	var uv := PackedVector2Array()
	uv.resize(ile)
	for i in range(ile):
		uv[i] = _spoczynek[i] / Vector2(1024.0, 1536.0)
	var strumien: Array = []
	strumien.resize(Mesh.ARRAY_MAX)
	strumien[Mesh.ARRAY_VERTEX] = _spoczynek
	strumien[Mesh.ARRAY_TEX_UV] = uv
	strumien[Mesh.ARRAY_INDEX] = indeks
	_siatka = ArrayMesh.new()
	_siatka.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, strumien, [], {}, Mesh.ARRAY_FLAG_USE_DYNAMIC_UPDATE | Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	_siatka.custom_aabb = AABB(Vector3(-900, -900, -1), Vector3(2900, 3300, 2))

func naloz(v: PackedFloat32Array) -> void:
	if _siatka == null or v.size() != _liczba*8:
		return
	if _web != null:
		var tablica = _web.ugnij(_id,Marshalls.raw_to_base64(v.to_byte_array()))
		if tablica is JavaScriptObject and JavaScriptBridge.is_js_buffer(tablica):
			var bajty := JavaScriptBridge.js_buffer_to_packed_byte_array(tablica)
			if bajty.size()==_model.size()*8:
				var n := _model.size()-PUNKTY.size()
				for i in range(n,_model.size()):
					_pozycje[i] = Vector2(bajty.decode_float(8*i),bajty.decode_float(8*i+4))
				_siatka.surface_update_vertex_region(0,0,bajty)
				queue_redraw()
				return
		_web = null
	var macierze: Array[Transform3D] = []
	for b in range(_liczba):
		var j := b*8
		var osie := Basis(Vector3(v[j], v[j+4], 0), Vector3(v[j+1], v[j+5], 0), Vector3(v[j+2], v[j+6], 1))
		macierze.append(Transform3D(osie, Vector3(v[j+3], v[j+7], 0)))
	# Każdy punkt ma malejąco uporządkowane wagi. Wnętrza sztywnych
	# elementów kończą się zwykle na pojedynczym przeliczeniu.
	for i in range(_model.size()):
		var p := _model[i]
		var a := i * _liczba_wag
		var do_wagi := a + _liczba_wag
		var q := (macierze[_kosci[a]] * p) * _wagi[a]
		a += 1
		while a < do_wagi and _wagi[a] > 0.0:
			q += (macierze[_kosci[a]] * p) * _wagi[a]
			a += 1
		_pozycje[i] = Vector2(q.x, q.y)
	if not _kotwice.is_empty():
		# Kotwica dziedziczy dokładne ugięcie trójkąta pod punktem tekstury.
		var n := _pozycje.size() - PUNKTY.size()
		for i in range(PUNKTY.size()):
			var j := i * 6
			_pozycje[n+i] = (_pozycje[int(_kotwice[j])] * _kotwice[j+3]
				+ _pozycje[int(_kotwice[j+1])] * _kotwice[j+4]
				+ _pozycje[int(_kotwice[j+2])] * _kotwice[j+5])
	_siatka.surface_update_vertex_region(0, 0, _pozycje.to_byte_array())
	queue_redraw()

func punkt(nazwa: String) -> Vector2:
	if _id == 0:
		return Vector2.ZERO
	var i := PUNKTY.find(nazwa)
	if i < 0:
		i = 4
	var u: Array = UKLAD[_id - 1]
	var p := Vector2(u[3 + i * 2], u[4 + i * 2])
	if _siatka != null:
		p = _pozycje[_pozycje.size() - PUNKTY.size() + i]
	return (p - _zero) * _skala

func _draw() -> void:
	if _png == null:
		return
	draw_set_transform(-_zero * _skala, 0.0, Vector2.ONE * _skala)
	if _siatka != null:
		draw_mesh(_siatka, _png)
	else:
		draw_texture(_png, Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)
