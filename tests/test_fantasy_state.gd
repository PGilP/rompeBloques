## Tests de la capa de fantasía (spec fantasy-mode): estado inicial y azar
## repetible con semilla.
extends "res://tests/base_test_case.gd"


func test_estado_inicial_vacio() -> void:
	var fantasy := FantasyState.new(1)
	fantasy.reset()
	assert_true(fantasy.creatures.is_empty(), "sin criaturas")
	assert_true(fantasy.stones.is_empty(), "sin piedra")
	assert_true(fantasy.runes.is_empty(), "sin runas en el tablero")
	for slot_rune in fantasy.tray_runes:
		assert_true(slot_rune.is_empty(), "sin runas en la bandeja")
	assert_eq(fantasy.spell, "", "hueco mágico vacío")
	assert_eq(fantasy.placements, 0, "0 colocaciones")
	assert_eq(fantasy.frost_left, 0, "sin Escarcha")


func test_reset_vacia_lo_que_hubiera() -> void:
	var fantasy := FantasyState.new(1)
	fantasy.creatures[Vector2i(1, 1)] = {"type": FantasyState.GOLEM, "hits": 0, "count": 0, "mimic": false}
	fantasy.spell = FantasyState.BOMB
	fantasy.placements = 12
	fantasy.reset()
	assert_false(fantasy.has_creature(Vector2i(1, 1)))
	assert_eq(fantasy.spell, "")
	assert_eq(fantasy.placements, 0)


func test_misma_semilla_mismas_decisiones() -> void:
	var a := FantasyState.new(42)
	var b := FantasyState.new(42)
	var picks_a: Array[int] = []
	var picks_b: Array[int] = []
	for i in 20:
		picks_a.append(a.pick_index(64))
		picks_b.append(b.pick_index(64))
	assert_eq(picks_a, picks_b)


func test_tipo_de_criatura() -> void:
	var fantasy := FantasyState.new(1)
	fantasy.creatures[Vector2i(2, 3)] = {"type": FantasyState.CLOCK, "hits": 0, "count": 5, "mimic": false}
	assert_eq(fantasy.creature_type(Vector2i(2, 3)), FantasyState.CLOCK)
	assert_eq(fantasy.creature_type(Vector2i(0, 0)), "")


func test_color_neutro_aceptado() -> void:
	var board := BoardModel.new()
	board.set_cell(0, 0, PieceCatalog.Family.NEUTRAL)
	assert_false(board.can_place(PieceCatalog.by_id("dot"), Vector2i(0, 0)), "la celda neutra está ocupada")
	for style in StyleManager.all_styles():
		assert_eq(style.family_color(PieceCatalog.Family.NEUTRAL), style.neutral_color, "color neutro de " + style.id)
	# Una partida guardada con una celda neutra se acepta.
	var state := GameState.new()
	state.new_game()
	state.board.set_cell(3, 3, PieceCatalog.Family.NEUTRAL)
	var restored := GameState.new()
	assert_true(restored.from_dict(state.to_dict()))
	assert_eq(restored.board.get_cell(3, 3), PieceCatalog.Family.NEUTRAL)


# --- La capa dentro de GameState ---------------------------------------------

func test_partida_sin_fantasia_no_tiene_capa() -> void:
	var state := GameState.new()
	state.new_game()
	assert_eq(state.fantasy, null)


func test_partida_de_fantasia_tiene_capa_vacia() -> void:
	var state := _fantasy_game(["dot", "dot", "dot"])
	assert_true(state.fantasy != null)
	assert_true(state.fantasy.creatures.is_empty())
	# Volver a empezar crea una capa nueva, sin lo de la partida anterior.
	state.fantasy.add_creature(state.board, Vector2i(0, 0), FantasyState.GOLEM)
	state.new_game()
	assert_true(state.fantasy.creatures.is_empty())
	assert_true(state.board.is_empty())


func test_no_se_coloca_encima_de_una_criatura() -> void:
	var state := _fantasy_game(["dot", "dot", "dot"])
	state.fantasy.add_creature(state.board, Vector2i(4, 4), FantasyState.SLIME)
	assert_false(state.place_from_tray(0, Vector2i(4, 4)), "sobre el limo no")
	assert_eq(state.tray[0], "dot", "la pieza sigue en la bandeja")
	assert_true(state.place_from_tray(0, Vector2i(5, 4)), "al lado sí")


func test_una_criatura_ayuda_a_completar_su_fila() -> void:
	var state := _fantasy_game(["dot", "dot", "dot"])
	for x in 6:
		state.board.set_cell(x, 2, PieceCatalog.Family.LINE)
	state.fantasy.add_creature(state.board, Vector2i(6, 2), FantasyState.GOLEM)
	var lines: Array = []
	state.lines_cleared.connect(func(rows: Array[int], cols: Array[int]) -> void: lines.append(rows))
	assert_true(state.place_from_tray(0, Vector2i(7, 2)))
	assert_eq(lines, [[2]], "la fila 2 cuenta como completa")


## Partida de fantasía empezada, con semilla fija y una bandeja concreta.
func _fantasy_game(tray: Array) -> GameState:
	var state := GameState.new()
	state.fantasy_enabled = true
	state.fantasy_seed = 7
	state.new_game()
	state.tray.assign(tray)
	state.fantasy.tray_runes.assign([{}, {}, {}])   # sin runas al azar de la tanda inicial
	return state
