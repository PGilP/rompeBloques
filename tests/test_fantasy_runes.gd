## Tests de las runas del modo fantasía (spec fantasy-runes): cuándo salen,
## cómo giran con su pieza, qué hace cada una y las reacciones en cadena.
extends "res://tests/base_test_case.gd"


## Generador de pruebas: siempre puntos sueltos.
class DotGenerator extends PieceGenerator:
	func next_batch(_fill: float) -> Array[String]:
		var batch: Array[String] = ["dot", "dot", "dot"]
		return batch


# --- Runas en las piezas (6.1) --------------------------------------------------

func test_sin_relojes_no_sale_tiempo() -> void:
	var fantasy := FantasyState.new(4)
	var piece := PieceCatalog.by_id("t_up")
	var types: Dictionary = {}
	for i in 300:
		var rune := fantasy.roll_rune(piece)
		if not rune.is_empty():
			types[rune["type"]] = true
			assert_true(rune["cell"] in piece.cells, "la runa cae en una celda de la pieza")
	assert_false(types.has(FantasyState.TIME), "sin Relojes no hay Tiempo")
	assert_eq(types.size(), 3, "salen Oro, Cruz y Fuego")


func test_con_un_reloj_puede_salir_tiempo() -> void:
	var fantasy := FantasyState.new(4)
	fantasy.add_creature(BoardModel.new(), Vector2i(0, 0), FantasyState.CLOCK, 5)
	var found := false
	for i in 300:
		if fantasy.roll_rune(PieceCatalog.by_id("dot")).get("type", "") == FantasyState.TIME:
			found = true
	assert_true(found)


func test_frecuencia_aproximada() -> void:
	var fantasy := FantasyState.new(8)
	var with_rune: int = 0
	for i in 6000:
		if not fantasy.roll_rune(PieceCatalog.by_id("dot")).is_empty():
			with_rune += 1
	assert_almost_eq(with_rune / 6000.0, 1.0 / 6.0, 0.02, "1 de cada 6 piezas")


func test_la_runa_gira_con_su_pieza() -> void:
	var state := _game(["line3_h", "dot", "dot"])
	state.rotation_enabled = true
	state.fantasy.tray_runes[0] = {"cell": Vector2i(0, 0), "type": FantasyState.FIRE}   # la de la izquierda
	assert_true(state.rotate_tray_piece(0))
	assert_eq(state.tray[0], "line3_v")
	assert_eq(state.fantasy.tray_runes[0]["cell"], Vector2i(0, 0), "queda en la celda de arriba")
	state.fantasy.tray_runes[0] = {"cell": Vector2i(0, 2), "type": FantasyState.FIRE}   # la de abajo
	assert_true(state.rotate_tray_piece(0))
	assert_eq(state.tray[0], "line3_h")
	assert_eq(state.fantasy.tray_runes[0]["cell"], Vector2i(0, 0), "abajo de la vertical -> izquierda de la horizontal")


func test_cuatro_giros_devuelven_la_runa_a_su_sitio() -> void:
	var state := _game(["l4_b", "dot", "dot"])
	state.rotation_enabled = true
	state.fantasy.tray_runes[0] = {"cell": Vector2i(2, 0), "type": FantasyState.GOLD}
	for i in 4:
		state.rotate_tray_piece(0)
	assert_eq(state.tray[0], "l4_b")
	assert_eq(state.fantasy.tray_runes[0]["cell"], Vector2i(2, 0))


func test_la_runa_se_queda_en_su_celda_del_tablero() -> void:
	var state := _game(["t_down", "dot", "dot"])
	state.fantasy.tray_runes[0] = {"cell": Vector2i(1, 1), "type": FantasyState.CROSS}   # celda de abajo de la T
	assert_true(state.place_from_tray(0, Vector2i(3, 4)))
	assert_eq(state.fantasy.runes, {Vector2i(4, 5): FantasyState.CROSS})
	assert_true(state.fantasy.tray_runes[0].is_empty(), "el hueco ya no tiene runa")


func test_las_piezas_nuevas_pueden_traer_runa() -> void:
	var found := false
	for seed_value in 20:
		var state := GameState.new(DotGenerator.new())
		state.fantasy_enabled = true
		state.fantasy_seed = seed_value
		state.new_game()
		for rune in state.fantasy.tray_runes:
			if not rune.is_empty():
				found = true
	assert_true(found)


# --- Efectos y cadenas (6.2) -----------------------------------------------------

func test_oro_dobla_los_puntos_de_lineas() -> void:
	# Pieza de 3 celdas que completa una fila con una runa de Oro: 83 x 2 = 166.
	var state := _game(["line3_h", "dot", "dot"])
	_fill_row_except(state, 0, [5, 6, 7])
	state.fantasy.runes[Vector2i(1, 0)] = FantasyState.GOLD
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	var results := _watch(state)
	assert_true(state.place_from_tray(0, Vector2i(5, 0)))
	# 3 puntos de las celdas colocadas + 10 × 8 × 1 × 1 × 2.
	assert_eq(results[0]["points"], 3 + 160)


func test_dos_runas_de_oro_x4() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 0, [7])
	state.fantasy.runes[Vector2i(1, 0)] = FantasyState.GOLD
	state.fantasy.runes[Vector2i(4, 0)] = FantasyState.GOLD
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	var results := _watch(state)
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(results[0]["points"], 1 + 80 * 4)


func test_cruz_en_una_fila_elimina_su_columna() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 3, [7])
	state.fantasy.runes[Vector2i(5, 3)] = FantasyState.CROSS
	for y in [0, 1, 6]:
		state.board.set_cell(5, y, PieceCatalog.Family.LINE)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	assert_true(state.place_from_tray(0, Vector2i(7, 3)))
	for y in [0, 1, 6]:
		assert_eq(state.board.get_cell(5, y), BoardModel.EMPTY, "(5,%d) eliminada por la Cruz" % y)


func test_fuego_junto_a_un_golem() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 3, [7])
	state.fantasy.runes[Vector2i(4, 3)] = FantasyState.FIRE
	state.fantasy.add_creature(state.board, Vector2i(4, 2), FantasyState.GOLEM)
	state.board.set_cell(4, 4, PieceCatalog.Family.LINE)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	assert_true(state.place_from_tray(0, Vector2i(7, 3)))
	assert_eq(state.fantasy.creatures[Vector2i(4, 2)]["hits"], 1, "el Golem queda agrietado")
	assert_eq(state.board.get_cell(4, 4), BoardModel.EMPTY, "la otra vecina se vacía")


func test_tiempo_suma_2_a_todos_los_relojes() -> void:
	var state := _game(["dot", "dot", "dot"])
	state.fantasy.add_creature(state.board, Vector2i(0, 6), FantasyState.CLOCK, 1)
	state.fantasy.add_creature(state.board, Vector2i(6, 6), FantasyState.CLOCK, 3)
	_fill_row_except(state, 0, [7])
	state.fantasy.runes[Vector2i(2, 0)] = FantasyState.TIME
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	# +2 por la runa y -1 por el turno de las criaturas de esta misma jugada.
	assert_eq(state.fantasy.creatures[Vector2i(0, 6)]["count"], 2)
	assert_eq(state.fantasy.creatures[Vector2i(6, 6)]["count"], 4)


func test_cadena_cruz_y_fuego() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 3, [7])
	state.fantasy.runes[Vector2i(2, 3)] = FantasyState.CROSS
	# En la columna 2 hay una runa de Fuego en (2,6), con vecinas ocupadas.
	state.board.set_cell(2, 6, PieceCatalog.Family.LINE)
	state.fantasy.runes[Vector2i(2, 6)] = FantasyState.FIRE
	state.board.set_cell(1, 6, PieceCatalog.Family.LINE)
	state.board.set_cell(3, 6, PieceCatalog.Family.LINE)
	var results := _watch(state)
	assert_true(state.place_from_tray(0, Vector2i(7, 3)))
	assert_eq(state.board.get_cell(1, 6), BoardModel.EMPTY, "el Fuego quemó (1,6)")
	assert_eq(state.board.get_cell(3, 6), BoardModel.EMPTY, "y (3,6)")
	var runes_in_order: Array = results[0]["steps"].filter(
		func(step: Dictionary) -> bool: return step["type"] == "rune").map(
		func(step: Dictionary) -> String: return step["rune"])
	assert_eq(runes_in_order, [FantasyState.CROSS, FantasyState.FIRE], "primero la Cruz y luego el Fuego")


func test_golem_alcanzado_dos_veces_en_una_cadena_recibe_un_golpe() -> void:
	var state := _game(["dot", "dot", "dot"])
	# Fila 3 completa salvo (7,3), con un Golem en (2,3) y una runa de Fuego
	# justo al lado, en (1,3). Al completar la fila, el Golem cae por la línea
	# y además el Fuego lo alcanza.
	_fill_row_except(state, 3, [7])
	state.fantasy.add_creature(state.board, Vector2i(2, 3), FantasyState.GOLEM)
	state.fantasy.runes[Vector2i(1, 3)] = FantasyState.FIRE
	assert_true(state.place_from_tray(0, Vector2i(7, 3)))
	assert_eq(state.fantasy.creatures[Vector2i(2, 3)]["hits"], 1,
		"la fila y el Fuego vecino lo alcanzan, pero recibe un solo golpe")


# --- Ayudas -------------------------------------------------------------

func _game(tray: Array) -> GameState:
	var state := GameState.new(DotGenerator.new())
	state.fantasy_enabled = true
	state.fantasy_seed = 21
	state.new_game()
	state.tray.assign(tray)
	state.fantasy.tray_runes.assign([{}, {}, {}])
	state.fantasy.spell = ""
	return state


func _watch(state: GameState) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	return results


func _fill_row_except(state: GameState, y: int, gaps: Array) -> void:
	for x in 8:
		if not x in gaps:
			state.board.set_cell(x, y, PieceCatalog.Family.LINE)
