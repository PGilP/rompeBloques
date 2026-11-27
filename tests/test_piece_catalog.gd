## Tests del catálogo de piezas (spec piece-catalog).
extends "res://tests/base_test_case.gd"

## Número de piezas y de celdas esperado en cada grupo.
const EXPECTED_GROUPS: Dictionary = {
	"dot": {"count": 1, "cells": 1},
	"line2": {"count": 2, "cells": 2},
	"line3": {"count": 2, "cells": 3},
	"line4": {"count": 2, "cells": 4},
	"line5": {"count": 2, "cells": 5},
	"square2": {"count": 1, "cells": 4},
	"square3": {"count": 1, "cells": 9},
	"corner3": {"count": 4, "cells": 3},
	"l5": {"count": 4, "cells": 5},
	"l4": {"count": 8, "cells": 4},
	"t": {"count": 4, "cells": 4},
	"sz": {"count": 4, "cells": 4},
}


func test_hay_35_piezas_con_id_unico() -> void:
	var pieces := PieceCatalog.all()
	assert_eq(pieces.size(), 35, "número de piezas")
	var ids := {}
	for piece in pieces:
		assert_false(ids.has(piece.id), "id repetido " + piece.id)
		ids[piece.id] = true


func test_ninguna_forma_repetida() -> void:
	var shapes := {}
	for piece in PieceCatalog.all():
		# Las celdas ya están normalizadas, así que dos formas iguales
		# producen exactamente la misma lista ordenada.
		var cells := piece.cells.duplicate()
		cells.sort()
		var key := str(cells)
		assert_false(shapes.has(key), "%s repite la forma de %s" % [piece.id, shapes.get(key, "")])
		shapes[key] = piece.id


func test_piezas_y_celdas_por_grupo() -> void:
	var counts := {}
	for piece in PieceCatalog.all():
		assert_true(EXPECTED_GROUPS.has(piece.group), "grupo desconocido " + piece.group)
		counts[piece.group] = counts.get(piece.group, 0) + 1
		assert_eq(piece.cell_count(), EXPECTED_GROUPS[piece.group]["cells"], "celdas de " + piece.id)
	for group in EXPECTED_GROUPS:
		assert_eq(counts.get(group, 0), EXPECTED_GROUPS[group]["count"], "piezas del grupo " + group)


func test_celdas_normalizadas() -> void:
	for piece in PieceCatalog.all():
		var min_x := 99
		var min_y := 99
		for cell in piece.cells:
			min_x = mini(min_x, cell.x)
			min_y = mini(min_y, cell.y)
		assert_eq(Vector2i(min_x, min_y), Vector2i.ZERO, "esquina de " + piece.id)


func test_familias_validas() -> void:
	for piece in PieceCatalog.all():
		assert_true(piece.family >= 1 and piece.family <= PieceCatalog.FAMILY_COUNT, "familia de " + piece.id)


func test_celdas_conectadas() -> void:
	for piece in PieceCatalog.all():
		assert_eq(_reachable_count(piece.cells), piece.cell_count(), "celdas conectadas en " + piece.id)


func test_buscar_por_id() -> void:
	assert_eq(PieceCatalog.by_id("t_down").cells, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)] as Array[Vector2i])
	assert_eq(PieceCatalog.by_id("square3").size, Vector2i(3, 3))
	assert_eq(PieceCatalog.by_id("no_existe"), null)


## Cuenta cuántas celdas se alcanzan desde la primera moviéndose solo por
## lados compartidos (recorrido en anchura). Si se alcanzan todas, la pieza
## está conectada.
func _reachable_count(cells: Array[Vector2i]) -> int:
	var pending: Array[Vector2i] = [cells[0]]
	var seen := {cells[0]: true}
	while not pending.is_empty():
		var current: Vector2i = pending.pop_back()
		for step in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = current + step
			if next in cells and not seen.has(next):
				seen[next] = true
				pending.append(next)
	return seen.size()
