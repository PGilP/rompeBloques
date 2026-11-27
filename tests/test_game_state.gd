## Tests del estado de la partida (specs game-session y piece-tray).
extends "res://tests/base_test_case.gd"


## Generador de pruebas: devuelve siempre las tandas que le digamos, en orden.
class FakeGenerator extends PieceGenerator:
	var batches: Array = []

	func next_batch(_fill: float) -> Array[String]:
		var batch: Array[String] = []
		batch.assign(batches.pop_front() if not batches.is_empty() else ["dot", "dot", "dot"])
		return batch


## Registra qué señales se emiten y en qué orden.
class SignalLog:
	var events: Array[String] = []

	func watch(state: GameState) -> void:
		state.board_changed.connect(func() -> void: events.append("board"))
		state.tray_changed.connect(func() -> void: events.append("tray"))
		state.lines_cleared.connect(func(rows: Array[int], cols: Array[int]) -> void:
			events.append("lines %s %s" % [rows, cols]))
		state.game_over.connect(func(_score: int, _best: int, _is_new_best: bool) -> void:
			events.append("game_over"))


# --- Inicio de partida y colocación -------------------------------------

func test_partida_nueva() -> void:
	var state := GameState.new(_fake([["dot", "t_up", "square3"]]))
	state.board.set_cell(0, 0, 1)
	state.new_game()
	assert_true(state.board.is_empty(), "tablero vacío")
	assert_eq(state.tray, ["dot", "t_up", "square3"] as Array[String])
	assert_false(state.is_over)


func test_colocar_pieza_vacia_su_hueco() -> void:
	var state := _started(["t_down", "dot", "dot"])
	var log := SignalLog.new()
	log.watch(state)
	assert_true(state.place_from_tray(0, Vector2i(2, 2)))
	assert_eq(state.board.filled_count(), 4)
	assert_eq(state.tray, ["", "dot", "dot"] as Array[String])
	assert_eq(log.events, ["board", "tray"] as Array[String])


func test_colocacion_invalida_no_cambia_nada() -> void:
	var state := _started(["square3", "dot", "dot"])
	state.board.set_cell(1, 1, 1)
	var log := SignalLog.new()
	log.watch(state)
	assert_false(state.place_from_tray(0, Vector2i(0, 0)), "celda ocupada")
	assert_false(state.place_from_tray(0, Vector2i(6, 6)), "fuera del tablero")
	assert_eq(state.board.filled_count(), 1)
	assert_eq(state.tray, ["square3", "dot", "dot"] as Array[String])
	assert_eq(log.events, [] as Array[String], "no se emite ninguna señal")


func test_hueco_vacio_no_se_puede_colocar() -> void:
	var state := _started(["dot", "dot", "dot"])
	state.place_from_tray(1, Vector2i(0, 0))
	assert_false(state.place_from_tray(1, Vector2i(5, 5)))


func test_orden_libre() -> void:
	var state := _started(["dot", "line2_h", "t_up"])
	assert_true(state.place_from_tray(2, Vector2i(0, 0)), "empezar por la tercera")
	assert_true(state.place_from_tray(0, Vector2i(5, 5)))
	assert_eq(state.tray, ["", "line2_h", ""] as Array[String])


func test_coloca_y_elimina_lineas() -> void:
	var state := _started(["dot", "dot", "dot"])
	for x in 7:
		state.board.set_cell(x, 4, 2)  # fila 4 completa salvo (7,4)
	var log := SignalLog.new()
	log.watch(state)
	assert_true(state.place_from_tray(0, Vector2i(7, 4)))
	assert_true(state.board.is_empty(), "la fila se ha eliminado")
	assert_eq(log.events[0], "lines [4] []")
	assert_eq(log.events[1], "board")


func test_ultima_pieza_trae_tanda_nueva() -> void:
	var state := GameState.new(_fake([["dot", "dot", "dot"], ["t_up", "line3_h", "square2"]]))
	state.new_game()
	state.place_from_tray(0, Vector2i(0, 0))
	state.place_from_tray(1, Vector2i(2, 0))
	assert_eq(state.tray, ["", "", "dot"] as Array[String])
	state.place_from_tray(2, Vector2i(4, 0))
	assert_eq(state.tray, ["t_up", "line3_h", "square2"] as Array[String])


# --- Fin de partida -----------------------------------------------------

func test_ninguna_pieza_cabe() -> void:
	var state := _started(["dot", "square3", ""])
	_fill_leaving_diagonal(state.board)
	var log := SignalLog.new()
	log.watch(state)
	assert_true(state.place_from_tray(0, Vector2i(0, 0)))
	assert_true(state.is_over, "el 3x3 no cabe")
	assert_eq(log.events.back(), "game_over")


func test_al_menos_una_cabe() -> void:
	var state := _started(["dot", "line2_v", ""])
	_fill_leaving_diagonal(state.board)
	assert_true(state.place_from_tray(0, Vector2i(0, 0)))
	assert_false(state.is_over, "la línea de 2 vertical cabe en (1,0)-(1,1)")


func test_tanda_nueva_que_no_cabe() -> void:
	var state := GameState.new(_fake([["dot", "dot", "dot"], ["square3", "square3", "square3"]]))
	state.new_game()
	state.tray.assign(["dot", "", ""])
	_fill_leaving_diagonal(state.board)
	assert_true(state.place_from_tray(0, Vector2i(0, 0)))
	assert_eq(state.tray, ["square3", "square3", "square3"] as Array[String], "se ha repuesto")
	assert_true(state.is_over)


func test_tras_el_fin_no_se_puede_colocar() -> void:
	var state := _started(["dot", "square3", ""])
	_fill_leaving_diagonal(state.board)
	state.place_from_tray(0, Vector2i(0, 0))
	assert_false(state.place_from_tray(1, Vector2i(0, 0)))


func test_jugar_otra_vez() -> void:
	var state := _started(["dot", "square3", ""])
	_fill_leaving_diagonal(state.board)
	state.place_from_tray(0, Vector2i(0, 0))
	assert_true(state.is_over)
	state.new_game()
	assert_false(state.is_over)
	assert_true(state.board.is_empty())
	assert_true(state.tray.all(func(id: String) -> bool: return not id.is_empty()))


# --- Puntuación ---------------------------------------------------------

func test_fila_completada_emite_los_puntos() -> void:
	var state := _started(["line3_h", "dot", "dot"])
	for x in 5:
		state.board.set_cell(x, 0, PieceCatalog.Family.LINE)
	state.board.set_cell(0, 1, PieceCatalog.Family.DOT)  # para que no quede vacío
	var results: Array[Dictionary] = []
	var scores: Array = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	state.score_changed.connect(func(score: int, best: int, streak: int) -> void:
		scores.append([score, best, streak]))

	assert_true(state.place_from_tray(0, Vector2i(5, 0)))
	assert_eq(results.size(), 1)
	var result := results[0]
	assert_eq(result["cells_placed"], 3)
	assert_eq(result["rows"], [0] as Array[int])
	assert_eq(result["cols"], [] as Array[int])
	assert_eq(result["cells_cleared"], 8)
	assert_eq(result["board_empty"], false)
	assert_eq(result["points"], 83, "3 + 10 × 8 × 1 × 1")
	assert_eq(result["cleared"].size(), 8, "celdas eliminadas con su color")
	assert_eq(result["cleared"][0], {"cell": Vector2i(0, 0), "family": PieceCatalog.Family.LINE})
	assert_eq(result["cleared"][7], {"cell": Vector2i(7, 0), "family": PieceCatalog.Family.LINE})
	assert_eq(result["streak"], 1)
	assert_eq(scores, [[83, 83, 1]])


func test_vaciar_el_tablero_marca_board_empty() -> void:
	var state := _started(["dot", "dot", "dot"])
	for x in 7:
		state.board.set_cell(x, 3, PieceCatalog.Family.LINE)
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	state.place_from_tray(0, Vector2i(7, 3))
	assert_true(results[0]["board_empty"])
	assert_eq(results[0]["points"], 1 + 80 + ScoreModel.EMPTY_BOARD_BONUS)


func test_colocar_sin_lineas_no_marca_board_empty() -> void:
	var state := _started(["dot", "dot", "dot"])
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	state.place_from_tray(0, Vector2i(0, 0))
	assert_false(results[0]["board_empty"])
	assert_eq(results[0]["points"], 1)


func test_fin_de_partida_con_nuevo_record() -> void:
	var state := _started(["dot", "square3", ""])
	state.score.best_at_start = 0
	_fill_leaving_diagonal(state.board)
	var ends: Array = []
	state.game_over.connect(func(score: int, best: int, is_new_best: bool) -> void:
		ends.append([score, best, is_new_best]))
	state.place_from_tray(0, Vector2i(0, 0))
	assert_eq(ends, [[1, 1, true]])


func test_fin_de_partida_sin_nuevo_record() -> void:
	var state := GameState.new(_fake([]))
	state.score.best = 5000
	state.new_game()
	state.tray.assign(["dot", "square3", ""])
	_fill_leaving_diagonal(state.board)
	var ends: Array = []
	state.game_over.connect(func(score: int, best: int, is_new_best: bool) -> void:
		ends.append([score, best, is_new_best]))
	state.place_from_tray(0, Vector2i(0, 0))
	assert_eq(ends, [[1, 5000, false]])


func test_partida_nueva_reinicia_puntos_y_conserva_record() -> void:
	var state := _started(["dot", "dot", "dot"])
	state.score.score = 795
	state.place_from_tray(0, Vector2i(0, 0))
	state.new_game()
	assert_eq(state.score.score, 0)
	assert_eq(state.score.streak, 0)
	assert_true(state.score.best >= 796)


# --- Ayudas -------------------------------------------------------------

func _fake(batches: Array) -> FakeGenerator:
	var generator := FakeGenerator.new()
	generator.batches = batches
	return generator


## Partida empezada con una bandeja concreta.
func _started(tray: Array) -> GameState:
	var state := GameState.new(_fake([]))
	state.new_game()
	state.tray.assign(tray)
	return state


## Llena el tablero dejando vacías la diagonal (0,0)...(7,7) y las celdas
## (1,0) y (0,1). Así colocar un punto en (0,0) no completa ninguna línea y
## solo quedan huecos sueltos o de 2 en 2: no cabe ningún 3x3.
func _fill_leaving_diagonal(board: BoardModel) -> void:
	board.cells.fill(PieceCatalog.Family.SQUARE)
	for i in 8:
		board.set_cell(i, i, BoardModel.EMPTY)
	board.set_cell(1, 0, BoardModel.EMPTY)
	board.set_cell(0, 1, BoardModel.EMPTY)
