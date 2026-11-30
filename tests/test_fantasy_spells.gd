## Tests de los hechizos del modo fantasía (specs fantasy-spells y
## game-session): hueco mágico, dónde se pueden usar y qué hace cada uno.
extends "res://tests/base_test_case.gd"


## Generador de pruebas: devuelve las tandas indicadas y después puntos.
class FakeGenerator extends PieceGenerator:
	var batches: Array = []

	func next_batch(_fill: float) -> Array[String]:
		var batch: Array[String] = []
		batch.assign(batches.pop_front() if not batches.is_empty() else ["dot", "dot", "dot"])
		return batch


# --- Hueco mágico (5.1) --------------------------------------------------------

func test_el_hechizo_sigue_en_el_hueco_tras_una_tanda() -> void:
	var state := _game([])
	state.fantasy.spell = FantasyState.BOMB
	state.place_from_tray(0, Vector2i(0, 0))
	state.place_from_tray(1, Vector2i(2, 2))
	state.place_from_tray(2, Vector2i(4, 4))
	assert_eq(state.fantasy.spell, FantasyState.BOMB)


func test_purificar_sin_criatura_no_hace_nada() -> void:
	var state := _game([])
	state.fantasy.spell = FantasyState.PURIFY
	state.board.set_cell(3, 3, PieceCatalog.Family.LINE)
	assert_false(state.use_spell(Vector2i(3, 3)), "no hay criatura ahí")
	assert_eq(state.fantasy.spell, FantasyState.PURIFY, "sigue en el hueco")
	assert_eq(state.fantasy.placements, 0, "no cuenta como colocación")


func test_purificar_sin_criaturas_no_es_usable() -> void:
	var state := _game([])
	state.fantasy.spell = FantasyState.PURIFY
	assert_false(state.spell_usable())
	state.fantasy.add_creature(state.board, Vector2i(1, 1), FantasyState.GOLEM)
	assert_true(state.spell_usable())


func test_salvado_por_un_hechizo() -> void:
	var state := _game([["dot", "square3", ""]])
	_fill_leaving_diagonal(state.board)
	state.fantasy.spell = FantasyState.BOMB
	assert_true(state.place_from_tray(0, Vector2i(0, 0)))
	assert_false(state.is_over, "el 3x3 no cabe, pero queda la Bomba")


func test_purificar_sin_criaturas_no_salva() -> void:
	var state := _game([])
	state.tray.assign(["dot", "square3", ""])
	_fill_leaving_diagonal(state.board)
	state.fantasy.spell = FantasyState.PURIFY
	state.fantasy.turns_to_spawn = 100   # que no aparezca ninguna criatura
	assert_true(state.place_from_tray(0, Vector2i(0, 0)))
	assert_true(state.is_over)


func test_usar_un_hechizo_cuenta_como_colocacion_y_no_rompe_la_racha() -> void:
	var state := _game([])
	state.score.streak = 2
	state.score.misses = 2
	state.fantasy.spell = FantasyState.BOMB
	assert_true(state.use_spell(Vector2i(4, 4)))
	assert_eq(state.fantasy.placements, 1)
	assert_eq(state.fantasy.spell, "", "el hueco queda vacío")
	assert_eq(state.score.streak, 2, "la racha sigue")
	assert_eq(state.score.misses, 2)


func test_hechizo_al_azar_solo_con_el_hueco_vacio() -> void:
	var got_one := false
	for seed_value in 60:
		var state := _game([])
		state.fantasy.rng.seed = seed_value
		state.fantasy.spell = ""
		state._refill_tray()
		if not state.fantasy.spell.is_empty():
			got_one = true
		var full := _game([])
		full.fantasy.rng.seed = seed_value
		full.fantasy.spell = FantasyState.RAY
		full._refill_tray()
		assert_eq(full.fantasy.spell, FantasyState.RAY, "con el hueco lleno no cambia")
	assert_true(got_one, "alguna tanda trae un hechizo")


func test_tocar_el_rayo_cambia_su_direccion() -> void:
	var state := _game([])
	state.fantasy.spell = FantasyState.RAY
	var saves: Array[int] = [0]
	state.turn_finished.connect(func() -> void: saves[0] += 1)
	assert_true(state.toggle_ray())
	assert_true(state.fantasy.ray_vertical)
	assert_eq(state.fantasy.placements, 0, "no es una colocación")
	assert_eq(saves[0], 1, "pero se guarda")
	state.fantasy.spell = FantasyState.BOMB
	assert_false(state.toggle_ray(), "solo el Rayo cambia de dirección")


# --- Efectos (5.2) ----------------------------------------------------------

func test_bomba_en_el_centro() -> void:
	var state := _game([])
	state.board.cells.fill(PieceCatalog.Family.LINE)
	for i in 8:
		state.board.set_cell(i, (i + 5) % 8, BoardModel.EMPTY)   # que no haya líneas completas
	state.fantasy.spell = FantasyState.BOMB
	state.fantasy.turns_to_spawn = 100
	assert_true(state.use_spell(Vector2i(4, 4)))
	for y in range(3, 6):
		for x in range(3, 6):
			assert_eq(state.board.get_cell(x, y), BoardModel.EMPTY, "(%d,%d) eliminada" % [x, y])
	assert_eq(state.board.get_cell(2, 2), PieceCatalog.Family.LINE, "fuera del 3x3 no cambia")


func test_bomba_en_una_esquina() -> void:
	var state := _game([])
	for y in 3:
		for x in 3:
			state.board.set_cell(x, y, PieceCatalog.Family.LINE)
	state.fantasy.spell = FantasyState.BOMB
	assert_true(state.use_spell(Vector2i(0, 0)))
	for cell in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		assert_eq(state.board.get_cell(cell.x, cell.y), BoardModel.EMPTY)
	assert_eq(state.board.get_cell(2, 2), PieceCatalog.Family.LINE, "solo el 2x2 dentro del tablero")


func test_bomba_sobre_un_golem() -> void:
	var state := _game([])
	state.fantasy.add_creature(state.board, Vector2i(4, 4), FantasyState.GOLEM)
	state.fantasy.spell = FantasyState.BOMB
	assert_true(state.use_spell(Vector2i(4, 4)))
	assert_eq(state.fantasy.creatures[Vector2i(4, 4)]["hits"], 1, "agrietado")


func test_rayo_vertical() -> void:
	var state := _game([])
	for y in 8:
		if y != 6:
			state.board.set_cell(2, y, PieceCatalog.Family.LINE)
	state.board.set_cell(5, 5, PieceCatalog.Family.DOT)
	state.fantasy.spell = FantasyState.RAY
	state.fantasy.ray_vertical = true
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.use_spell(Vector2i(2, 5)))
	for y in 8:
		assert_eq(state.board.get_cell(2, y), BoardModel.EMPTY, "(2,%d) eliminada" % y)
	assert_eq(state.board.get_cell(5, 5), PieceCatalog.Family.DOT)
	assert_eq(results[0]["points"], 0, "sin puntos de líneas")


func test_escarcha_congela_relojes_limo_y_apariciones() -> void:
	var state := _game([])
	state.fantasy.add_creature(state.board, Vector2i(6, 6), FantasyState.CLOCK, 5)
	state.fantasy.add_creature(state.board, Vector2i(0, 7), FantasyState.SLIME)
	state.fantasy.turns_to_spawn = 1
	state.fantasy.slime_timer = 2
	state.fantasy.spell = FantasyState.FROST
	assert_true(state.use_spell(Vector2i(0, 0)))
	state.place_from_tray(0, Vector2i(0, 0))
	state.place_from_tray(1, Vector2i(2, 2))
	state.place_from_tray(2, Vector2i(4, 4))
	assert_eq(state.fantasy.creatures[Vector2i(6, 6)]["count"], 5, "el Reloj no ha bajado")
	assert_eq(state.fantasy.creatures.size(), 2, "ni crece el limo ni aparecen criaturas")
	state.place_from_tray(0, Vector2i(1, 3))
	assert_eq(state.fantasy.creatures[Vector2i(6, 6)]["count"], 4, "pasada la Escarcha, vuelve a bajar")


func test_escarcha_sobre_escarcha_vuelve_a_contar() -> void:
	var state := _game([])
	state.fantasy.frost_left = 1
	state.fantasy.spell = FantasyState.FROST
	assert_true(state.use_spell(Vector2i(0, 0)))
	assert_eq(state.fantasy.frost_left, FantasyState.FROST_TURNS, "quedan 3 colocaciones, no 4")


func test_purificar_un_reloj() -> void:
	var state := _game([])
	state.fantasy.add_creature(state.board, Vector2i(3, 3), FantasyState.CLOCK, 2)
	state.fantasy.spell = FantasyState.PURIFY
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.use_spell(Vector2i(3, 3)))
	assert_false(state.fantasy.has_creature(Vector2i(3, 3)), "el Reloj desaparece")
	assert_eq(state.board.get_cell(3, 3), PieceCatalog.Family.NEUTRAL, "queda un bloque neutro")
	assert_eq(results[0]["fantasy_points"], 0, "sin los puntos del Reloj")


# --- Ayudas -------------------------------------------------------------

func _game(batches: Array) -> GameState:
	var generator := FakeGenerator.new()
	generator.batches = batches
	var state := GameState.new(generator)
	state.fantasy_enabled = true
	state.fantasy_seed = 9
	state.new_game()
	state.fantasy.spell = ""   # por si la tanda inicial trajo uno al azar
	state.fantasy.tray_runes.assign([{}, {}, {}])   # y lo mismo con las runas
	return state


## Como en test_game_state: tras colocar un punto en (0,0) no cabe un 3x3.
func _fill_leaving_diagonal(board: BoardModel) -> void:
	board.cells.fill(PieceCatalog.Family.SQUARE)
	for i in 8:
		board.set_cell(i, i, BoardModel.EMPTY)
	board.set_cell(1, 0, BoardModel.EMPTY)
	board.set_cell(0, 1, BoardModel.EMPTY)
