extends "res://teatr/obsada/aktor.gd"
## Aktor F01 do widoku pola bitwy. Wagi skóry liczy w wątku roboczym
## (policz), a siatkę podmienia w głównym wątku (zastosuj). Dzięki temu
## osiem postaci oddycha naraz bez spadku płynności.

var _nowe := PackedVector2Array()
var _gotowe := false

func policz(v: PackedFloat32Array) -> void:
	if _siatka == null or v.size() != _liczba * 8:
		return
	var macierze: Array[Transform3D] = []
	macierze.resize(_liczba)
	for b in range(_liczba):
		var j := b * 8
		var osie := Basis(Vector3(v[j], v[j + 4], 0), Vector3(v[j + 1], v[j + 5], 0), Vector3(v[j + 2], v[j + 6], 1))
		macierze[b] = Transform3D(osie, Vector3(v[j + 3], v[j + 7], 0))
	var poz := PackedVector2Array()
	poz.resize(_model.size())
	for i in range(_model.size()):
		var p := _model[i]
		var a := i * _liczba_wag
		var do_wagi := a + _liczba_wag
		var q := (macierze[_kosci[a]] * p) * _wagi[a]
		a += 1
		while a < do_wagi and _wagi[a] > 0.0:
			q += (macierze[_kosci[a]] * p) * _wagi[a]
			a += 1
		poz[i] = Vector2(q.x, q.y)
	if not _kotwice.is_empty():
		var n := poz.size() - PUNKTY.size()
		for i in range(PUNKTY.size()):
			var j := i * 6
			poz[n + i] = (poz[int(_kotwice[j])] * _kotwice[j + 3]
				+ poz[int(_kotwice[j + 1])] * _kotwice[j + 4]
				+ poz[int(_kotwice[j + 2])] * _kotwice[j + 5])
	_nowe = poz
	_gotowe = true

func zastosuj() -> void:
	if not _gotowe:
		return
	_gotowe = false
	_pozycje = _nowe
	_siatka.surface_update_vertex_region(0, 0, _pozycje.to_byte_array())
	queue_redraw()
