extends "res://skrypty/efekty/augmenty/augment.gd"
## Gdy w rundzie właściciel działa przed wszystkimi wrogami, dostaje
## Impet (następny czar +20%).

var _wrog_dzialal := false

func zdarzenie(z: String, ctx: Dictionary) -> void:
	if z == "runda_start":
		_wrog_dzialal = false
	elif z == "tura_start":
		var kto: Jednostka = ctx.kto
		if kto.strona != wlasciciel.strona:
			_wrog_dzialal = true
		elif kto == wlasciciel and not _wrog_dzialal:
			wlasciciel.stany.impet = 1
