## Tests del generador de piezas (spec piece-generation).
##
## Los tests estadísticos usan una semilla fija: el "azar" sale siempre igual,
## así que el resultado no cambia de una ejecución a otra.
extends "res://tests/base_test_case.gd"

const SAMPLES: int = 10000


func test_tanda_de_3_piezas_del_catalogo() -> void:
	var generator := PieceGenerator.new(_seeded_rng())
	for i in 50:
		var batch := generator.next_batch(randf())
		assert_eq(batch.size(), 3)
		for id in batch:
			assert_true(PieceCatalog.has_piece(id), "pieza desconocida " + id)


func test_todas_las_piezas_tienen_peso() -> void:
	var generator := PieceGenerator.new(_seeded_rng())
	for fill in [0.0, 0.5, 60.0 / 64.0, 1.0]:
		for piece in PieceCatalog.all():
			assert_true(generator.weight_for(piece, fill) > 0.0, "peso de %s con llenado %s" % [piece.id, fill])


func test_tablero_casi_lleno_sigue_saliendo_el_3x3() -> void:
	var counts := _sample(60.0 / 64.0)
	assert_true(counts["ids"].get("square3", 0) > 0, "el 3x3 debería aparecer alguna vez")


func test_mas_piezas_pequenas_con_el_tablero_lleno() -> void:
	var empty := _sample(0.0)
	var full := _sample(48.0 / 64.0)
	# "Claramente": al menos un 30 % más de pequeñas y un 30 % menos de grandes.
	assert_true(full["small"] > empty["small"] * 1.3,
		"pequeñas: vacío %d, lleno %d" % [empty["small"], full["small"]])
	assert_true(full["big"] < empty["big"] * 0.7,
		"grandes: vacío %d, lleno %d" % [empty["big"], full["big"]])


func test_familias_equilibradas_l4_frente_a_t() -> void:
	var counts := _sample(0.0)
	var l4: int = counts["groups"].get("l4", 0)
	var t: int = counts["groups"].get("t", 0)
	# Con el mismo peso deberían salir parecido: diferencia menor del 15 %.
	assert_true(absf(l4 - t) < 0.15 * maxf(l4, t), "L4 %d frente a T %d" % [l4, t])


func test_misma_semilla_mismo_resultado() -> void:
	var a := PieceGenerator.new(_seeded_rng())
	var b := PieceGenerator.new(_seeded_rng())
	for i in 20:
		assert_eq(a.next_batch(0.3), b.next_batch(0.3))


## Genera SAMPLES piezas y cuenta cuántas salen de cada tipo.
func _sample(fill: float) -> Dictionary:
	var generator := PieceGenerator.new(_seeded_rng())
	var result := {"small": 0, "big": 0, "ids": {}, "groups": {}}
	for i in SAMPLES:
		var piece := generator.next_piece(fill)
		result["ids"][piece.id] = result["ids"].get(piece.id, 0) + 1
		result["groups"][piece.group] = result["groups"].get(piece.group, 0) + 1
		if piece.cell_count() <= PieceGenerator.SMALL_MAX_CELLS:
			result["small"] += 1
		elif piece.cell_count() >= PieceGenerator.BIG_MIN_CELLS:
			result["big"] += 1
	return result


func _seeded_rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	return rng
