## Tests de cómo se resuelve una jugada del modo fantasía (specs fantasy-mode,
## fantasy-creatures, board y scoring): golpes, orden y lista de pasos.
extends "res://tests/base_test_case.gd"


## Generador de pruebas: siempre puntos sueltos (no estorban).
class DotGenerator extends PieceGenerator:
	func next_batch(_fill: float) -> Array[String]:
		var batch: Array[String] = ["dot", "dot", "dot"]
		return batch


# --- Golpes y líneas ------------------------------------------------------

func test_fila_con_golem_lo_agrieta() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 3, [7])
	state.fantasy.add_creature(state.board, Vector2i(2, 3), FantasyState.GOLEM)
	assert_true(state.place_from_tray(0, Vector2i(7, 3)))
	for x in 8:
		if x != 2:
			assert_eq(state.board.get_cell(x, 3), BoardModel.EMPTY, "celda (%d,3) vaciada" % x)
	assert_true(state.fantasy.has_creature(Vector2i(2, 3)), "el Golem sigue")
	assert_eq(state.fantasy.creatures[Vector2i(2, 3)]["hits"], 1, "agrietado")
	assert_eq(state.board.get_cell(2, 3), PieceCatalog.Family.NEUTRAL, "su celda sigue ocupada")


func test_golem_en_un_cruce_recibe_un_solo_golpe() -> void:
	var state := _game(["dot", "dot", "dot"])
	# Columna 2 completa (con el Golem en (2,3)) y fila 3 completa salvo (7,3).
	for y in 8:
		state.board.set_cell(2, y, PieceCatalog.Family.LINE)
	_fill_row_except(state, 3, [7])
	state.fantasy.add_creature(state.board, Vector2i(2, 3), FantasyState.GOLEM)
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 3)))
	assert_eq(results[0]["rows"], [3] as Array[int], "fila 3")
	assert_eq(results[0]["cols"], [2] as Array[int], "y columna 2")
	assert_eq(state.fantasy.creatures[Vector2i(2, 3)]["hits"], 1, "un solo golpe: agrietado, no roto")


func test_criatura_que_aparece_tras_eliminar_no_recibe_golpe() -> void:
	var state := _game(["dot", "dot", "dot"])
	# Filas 1 a 7 de piedra (aguanta: solo se agrieta) y fila 0 completa salvo
	# (7,0). Tras la jugada, las únicas celdas vacías son las de la fila 0, así
	# que la criatura que toca aparece en la fila recién eliminada.
	for y in range(1, 8):
		for x in 8:
			state.fantasy.add_stone(state.board, Vector2i(x, y))
	_fill_row_except(state, 0, [7])
	state.fantasy.turns_to_spawn = 1
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(state.fantasy.creatures.size(), 1, "ha aparecido una criatura")
	var cell: Vector2i = state.fantasy.creatures.keys()[0]
	assert_eq(cell.y, 0, "en la fila recién eliminada")
	assert_eq(state.fantasy.creatures[cell]["hits"], 0, "sin golpes de esta jugada")


func test_fila_llena_por_el_limo_se_elimina_en_la_siguiente_jugada() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 5, [])
	state.board.set_cell(4, 5, BoardModel.EMPTY)
	state.fantasy.add_creature(state.board, Vector2i(4, 5), FantasyState.SLIME)
	# La fila 5 está completa por el limo, pero aún no se ha eliminado.
	assert_eq(state.board.find_full_lines()["rows"], [5] as Array[int])
	assert_true(state.place_from_tray(0, Vector2i(0, 0)), "una jugada en otro sitio")
	for x in 8:
		assert_eq(state.board.get_cell(x, 5), BoardModel.EMPTY, "fila 5 eliminada")
	assert_false(state.fantasy.has_creature(Vector2i(4, 5)), "el limo de la fila también")


func test_lista_de_pasos_en_orden() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 3, [7])
	state.fantasy.add_creature(state.board, Vector2i(1, 3), FantasyState.SLIME)
	state.fantasy.add_creature(state.board, Vector2i(4, 3), FantasyState.GOLEM)
	state.fantasy.turns_to_spawn = 1
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 3)))
	var steps: Array = results[0]["steps"]
	var types: Array = steps.filter(func(step: Dictionary) -> bool: return step["type"] != "clear") \
		.map(func(step: Dictionary) -> String: return step["type"])
	assert_eq(types, ["lines", "defeat", "hit", "spawn"], "líneas, limo vencido, Golem golpeado y aparición")
	var cleared: Array = steps.filter(func(step: Dictionary) -> bool: return step["type"] == "clear")
	assert_eq(cleared.size(), 7, "un paso por cada celda vaciada: 6 bloques y el limo (el Golem aguanta)")


func test_partida_sin_fantasia_sigue_igual() -> void:
	var state := GameState.new(DotGenerator.new())
	state.new_game()
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(0, 0)))
	assert_false(results[0].has("steps"), "sin capa de fantasía no hay pasos")


# --- Puntos (spec scoring) --------------------------------------------------

func test_fila_con_golem_suma_lineas_mas_50() -> void:
	# Pieza de 3 celdas que completa una fila con un Golem intacto, racha a 0:
	# 3 + 10 × 8 × 1 × 1 = 83 de la fila, y 50 por agrietar el Golem.
	var state := _game(["line3_h", "dot", "dot"])
	_fill_row_except(state, 0, [5, 6, 7])
	state.fantasy.add_creature(state.board, Vector2i(2, 0), FantasyState.GOLEM)
	state.board.set_cell(0, 1, PieceCatalog.Family.DOT)   # para que el tablero no quede vacío
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(5, 0)))
	assert_eq(results[0]["points"], 83 + 50)
	assert_eq(results[0]["fantasy_points"], 50)


func test_golem_roto_con_racha_no_se_multiplica() -> void:
	var state := _game(["dot", "dot", "dot"])
	state.score.streak = 2
	_fill_row_except(state, 0, [7])
	state.fantasy.add_creature(state.board, Vector2i(3, 0), FantasyState.GOLEM)
	state.fantasy.creatures[Vector2i(3, 0)]["hits"] = 1   # agrietado
	state.board.set_cell(0, 1, PieceCatalog.Family.DOT)
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(state.score.streak, 3, "la racha sube a 3")
	# 1 + 10 × 8 × 1 × 3 = 241 de la fila, y 150 del Golem sin multiplicar.
	assert_eq(results[0]["points"], 241 + 150)


func test_la_columna_de_una_cruz_no_suma_puntos_de_lineas() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 0, [7])
	state.fantasy.runes[Vector2i(2, 0)] = FantasyState.CROSS
	# Columna 2 con bloques pero con un hueco en (2,6), así que no está
	# completa: la Cruz la eliminará, pero no cuenta como línea.
	for y in range(1, 8):
		if y != 6:
			state.board.set_cell(2, y, PieceCatalog.Family.LINE)
	state.board.set_cell(5, 5, PieceCatalog.Family.DOT)   # para que el tablero no quede vacío
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(state.board.get_cell(2, 5), BoardModel.EMPTY, "la Cruz eliminó la columna 2")
	assert_eq(results[0]["cols"], [] as Array[int], "la columna no cuenta como línea completada")
	assert_eq(results[0]["points"], 81, "solo la fila: 1 + 10 × 8 × 1 × 1")


func test_vencer_criaturas_da_sus_puntos() -> void:
	var state := _game(["dot", "dot", "dot"])
	_fill_row_except(state, 0, [7])
	state.fantasy.add_creature(state.board, Vector2i(0, 0), FantasyState.SLIME)
	state.fantasy.add_creature(state.board, Vector2i(1, 0), FantasyState.CLOCK, 3)
	state.fantasy.add_stone(state.board, Vector2i(2, 0))
	state.board.set_cell(0, 1, PieceCatalog.Family.DOT)
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	# Limo 20 + Reloj 100 + 20 × 3 + piedra 10 (un golpe).
	assert_eq(results[0]["fantasy_points"], 20 + 160 + 10)


func test_usar_un_hechizo_sin_lineas_no_cuenta_como_fallo() -> void:
	var score := ScoreModel.new()
	score.streak = 2
	score.misses = 2
	score.register_placement(0, 0, 0, false, 1, 0, true)
	assert_eq(score.streak, 2, "la racha sigue")
	assert_eq(score.misses, 2, "no suma fallo")


# --- Ayudas -------------------------------------------------------------

func _game(tray: Array) -> GameState:
	var state := GameState.new(DotGenerator.new())
	state.fantasy_enabled = true
	state.fantasy_seed = 11
	state.new_game()
	state.tray.assign(tray)
	state.fantasy.tray_runes.assign([{}, {}, {}])   # sin runas al azar de la tanda inicial
	state.fantasy.spell = ""
	return state


## Llena la fila "y" con bloques normales salvo las columnas de "gaps".
func _fill_row_except(state: GameState, y: int, gaps: Array) -> void:
	for x in 8:
		state.board.set_cell(x, y, BoardModel.EMPTY if x in gaps else PieceCatalog.Family.LINE)
