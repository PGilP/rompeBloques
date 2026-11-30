## Tests de las criaturas y la rampa del modo fantasía (specs fantasy-mode y
## fantasy-creatures). Usan semillas fijas para que el azar sea repetible.
extends "res://tests/base_test_case.gd"


## Generador de pruebas: siempre puntos sueltos.
class DotGenerator extends PieceGenerator:
	func next_batch(_fill: float) -> Array[String]:
		var batch: Array[String] = ["dot", "dot", "dot"]
		return batch


# --- Rampa (spec fantasy-mode) ------------------------------------------------

func test_tras_6_colocaciones_aparece_una_criatura() -> void:
	var state := _game()
	# Puntos en la diagonal: no completan ninguna línea.
	for i in 5:
		state.place_from_tray(i % 3, Vector2i(i, i))
		assert_eq(state.fantasy.creatures.size(), 0, "aún no tras %d colocaciones" % (i + 1))
	state.place_from_tray(2, Vector2i(5, 5))
	assert_eq(state.fantasy.placements, 6)
	assert_eq(state.fantasy.creatures.size(), 1, "tras 6 colocaciones hay una criatura")


func test_niveles_y_frecuencias() -> void:
	var fantasy := FantasyState.new(1)
	var expected := {0: [1, 6], 14: [1, 6], 15: [2, 5], 30: [3, 4], 45: [4, 3], 60: [5, 3], 200: [14, 3]}
	for placements in expected:
		fantasy.placements = placements
		assert_eq([fantasy.level(), fantasy.spawn_every()], expected[placements], "con %d colocaciones" % placements)


func test_criaturas_segun_el_nivel() -> void:
	var fantasy := FantasyState.new(1)
	fantasy.placements = 0
	assert_eq(fantasy.allowed_creatures(), [FantasyState.GOLEM, FantasyState.CHEST] as Array[String])
	fantasy.placements = 15
	assert_eq(fantasy.allowed_creatures(), [FantasyState.GOLEM, FantasyState.CHEST, FantasyState.SLIME] as Array[String])
	fantasy.placements = 30
	assert_true(FantasyState.CLOCK in fantasy.allowed_creatures())


func test_sin_relojes_en_los_niveles_1_y_2() -> void:
	for seed_value in 5:
		var fantasy := FantasyState.new(seed_value)
		var board := BoardModel.new()
		fantasy.begin_turn()
		while fantasy.placements < 29:
			fantasy.end_turn(board)
			# Se vacía el tablero cada vez para que siempre haya sitio.
			for cell in fantasy.creatures.keys():
				assert_ne_clock(fantasy, cell)
			fantasy.creatures.clear()
			board.clear()


func test_cofre_garantizado() -> void:
	var fantasy := FantasyState.new(3)
	var board := BoardModel.new()
	fantasy.begin_turn()
	fantasy.since_chest = 3
	fantasy.turns_to_spawn = 1
	fantasy.end_turn(board)
	assert_eq(fantasy.creatures.size(), 1)
	assert_eq(fantasy.creatures.values()[0]["type"], FantasyState.CHEST, "tras 3 sin Cofre, Cofre")
	assert_eq(fantasy.since_chest, 0)


func test_tablero_lleno_no_aparece_nada() -> void:
	var fantasy := FantasyState.new(3)
	var board := BoardModel.new()
	board.cells.fill(PieceCatalog.Family.LINE)
	fantasy.begin_turn()
	fantasy.turns_to_spawn = 1
	fantasy.end_turn(board)
	assert_true(fantasy.creatures.is_empty())


func test_aparicion_doble_desde_el_nivel_5() -> void:
	var fantasy := FantasyState.new(3)
	var board := BoardModel.new()
	fantasy.begin_turn()
	fantasy.placements = 60
	var counts: Array[int] = []
	for i in 3:
		var before: int = fantasy.creatures.size()
		fantasy.turns_to_spawn = 1
		fantasy.end_turn(board)
		counts.append(fantasy.creatures.size() - before)
	assert_eq(counts, [1, 1, 2] as Array[int], "una de cada 3 apariciones es doble")


func test_reloj_aparece_con_su_cuenta() -> void:
	var fantasy := FantasyState.new(3)
	var board := BoardModel.new()
	fantasy.begin_turn()
	fantasy.placements = 30
	var found: Array[int] = []
	for i in 40:
		fantasy.turns_to_spawn = 1
		fantasy.end_turn(board)
		for cell in fantasy.creatures:
			if fantasy.creatures[cell]["type"] == FantasyState.CLOCK:
				found.append(fantasy.creatures[cell]["count"])
		fantasy.creatures.clear()
		board.clear()
		fantasy.placements = 30 if i < 20 else 60
	assert_true(5 in found, "en los niveles 3 y 4 empieza en 5")
	assert_true(4 in found, "desde el nivel 5 empieza en 4")


func test_girar_no_avanza_la_rampa() -> void:
	var state := _game()
	state.rotation_enabled = true
	state.tray.assign(["t_up", "dot", "dot"])
	assert_true(state.rotate_tray_piece(0))
	assert_eq(state.fantasy.placements, 0)


# --- Golem y Cofre (spec fantasy-creatures) ------------------------------------

func test_golem_primer_y_segundo_golpe() -> void:
	var state := _game()
	state.fantasy.add_creature(state.board, Vector2i(3, 0), FantasyState.GOLEM)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)   # para que el tablero no quede vacío
	_fill_row_except(state, 0, [3, 7])
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(state.fantasy.creatures[Vector2i(3, 0)]["hits"], 1, "primer golpe: agrietado")
	assert_eq(results[0]["fantasy_points"], 50)
	_fill_row_except(state, 0, [3, 7])
	assert_true(state.place_from_tray(1, Vector2i(7, 0)))
	assert_false(state.fantasy.has_creature(Vector2i(3, 0)), "segundo golpe: roto")
	assert_eq(state.board.get_cell(3, 0), BoardModel.EMPTY, "su celda queda vacía")
	assert_eq(results[1]["fantasy_points"], 150)


func test_abrir_un_cofre_da_un_hechizo() -> void:
	var state := _game()
	state.fantasy.add_creature(state.board, Vector2i(2, 0), FantasyState.CHEST)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	_fill_row_except(state, 0, [2, 7])
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_false(state.fantasy.has_creature(Vector2i(2, 0)))
	assert_true(state.fantasy.spell in FantasyState.SPELL_TYPES, "hay un hechizo en el hueco mágico")
	assert_eq(results[0]["fantasy_points"], 50)


func test_cofre_con_el_hueco_ocupado_da_100_puntos() -> void:
	var state := _game()
	state.fantasy.spell = FantasyState.RAY
	state.fantasy.add_creature(state.board, Vector2i(2, 0), FantasyState.CHEST)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	_fill_row_except(state, 0, [2, 7])
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(state.fantasy.spell, FantasyState.RAY, "el Rayo sigue en el hueco")
	assert_eq(results[0]["fantasy_points"], 50 + 100, "los del Cofre y 100 por el hechizo sobrante")


# --- Limo -------------------------------------------------------------------

func test_una_mancha_crece_una_celda_pegada() -> void:
	var fantasy := FantasyState.new(2)
	var board := BoardModel.new()
	fantasy.add_creature(board, Vector2i(3, 3), FantasyState.SLIME)
	fantasy.begin_turn()
	for i in 3:
		fantasy._creatures_turn(board)
	assert_eq(fantasy.creatures.size(), 2, "tras 3 colocaciones tiene una celda más")
	assert_eq(fantasy.slime_patches().size(), 1, "pegada a la anterior: sigue siendo una mancha")


func test_dos_manchas_crecen_una_cada_una() -> void:
	var fantasy := FantasyState.new(2)
	var board := BoardModel.new()
	fantasy.add_creature(board, Vector2i(0, 0), FantasyState.SLIME)
	fantasy.add_creature(board, Vector2i(6, 6), FantasyState.SLIME)
	fantasy.begin_turn()
	for i in 3:
		fantasy._creatures_turn(board)
	assert_eq(fantasy.creatures.size(), 4)
	for patch in fantasy.slime_patches():
		assert_eq(patch.size(), 2, "cada mancha tiene 2 celdas")


func test_mancha_encerrada_no_crece() -> void:
	var fantasy := FantasyState.new(2)
	var board := BoardModel.new()
	board.cells.fill(PieceCatalog.Family.LINE)
	fantasy.add_creature(board, Vector2i(3, 3), FantasyState.SLIME)
	fantasy.begin_turn()
	for i in 3:
		fantasy._creatures_turn(board)
	assert_eq(fantasy.creatures.size(), 1)


func test_eliminar_parte_de_una_mancha() -> void:
	var state := _game()
	# Mancha de 4 celdas en cuadrado: (3,0), (4,0), (3,1) y (4,1). La fila 0 se elimina.
	for cell in [Vector2i(3, 0), Vector2i(4, 0), Vector2i(3, 1), Vector2i(4, 1)]:
		state.fantasy.add_creature(state.board, cell, FantasyState.SLIME)
	_fill_row_except(state, 0, [3, 4, 7])
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(results[0]["fantasy_points"], 40, "2 celdas de limo a 20")
	assert_true(state.fantasy.has_creature(Vector2i(3, 1)) and state.fantasy.has_creature(Vector2i(4, 1)),
		"las otras 2 siguen siendo limo")


# --- Reloj y piedra ---------------------------------------------------------

func test_reloj_baja_su_cuenta() -> void:
	var state := _game()
	state.fantasy.placements = 30   # nivel 3
	state.fantasy.add_creature(state.board, Vector2i(6, 6), FantasyState.CLOCK, 5)
	state.place_from_tray(0, Vector2i(0, 0))
	state.place_from_tray(1, Vector2i(1, 1))
	assert_eq(state.fantasy.creatures[Vector2i(6, 6)]["count"], 3)


func test_vencer_un_reloj_con_3_turnos() -> void:
	var state := _game()
	state.fantasy.add_creature(state.board, Vector2i(2, 0), FantasyState.CLOCK, 3)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	_fill_row_except(state, 0, [2, 7])
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_false(state.fantasy.has_creature(Vector2i(2, 0)))
	assert_eq(results[0]["fantasy_points"], 160)


func test_reloj_en_cero_petrifica_su_fila() -> void:
	var fantasy := FantasyState.new(2)
	var board := BoardModel.new()
	# Fila 4 con 5 celdas ocupadas contando el Reloj; las otras 3 vacías.
	for x in [0, 1, 3, 5]:
		board.set_cell(x, 4, PieceCatalog.Family.LINE)
	fantasy.add_creature(board, Vector2i(6, 4), FantasyState.CLOCK, 1)
	fantasy.begin_turn()
	fantasy._creatures_turn(board)
	assert_false(fantasy.has_creature(Vector2i(6, 4)), "el Reloj desaparece")
	for x in [0, 1, 3, 5, 6]:
		assert_true(fantasy.stones.has(Vector2i(x, 4)), "(%d,4) es piedra" % x)
	for x in [2, 4, 7]:
		assert_eq(board.get_cell(x, 4), BoardModel.EMPTY, "(%d,4) sigue vacía" % x)


func test_vencer_el_reloj_en_su_ultimo_turno_no_petrifica() -> void:
	var state := _game()
	state.fantasy.add_creature(state.board, Vector2i(2, 0), FantasyState.CLOCK, 1)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	_fill_row_except(state, 0, [2, 7])
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_true(state.fantasy.stones.is_empty(), "se vence antes de bajar la cuenta")


func test_la_piedra_se_agrieta_y_luego_se_vacia() -> void:
	var state := _game()
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	for x in 7:
		state.fantasy.add_stone(state.board, Vector2i(x, 0))
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(state.fantasy.stones.size(), 7, "agrietada, sigue ahí")
	assert_eq(state.fantasy.stones[Vector2i(0, 0)], 1)
	assert_eq(results[0]["fantasy_points"], 70, "7 golpes a 10")
	# El punto de (7,0) se eliminó con la fila: se vuelve a completar igual.
	assert_true(state.place_from_tray(1, Vector2i(7, 0)))
	assert_true(state.fantasy.stones.is_empty(), "segundo golpe: vacía")
	assert_eq(state.board.get_cell(0, 0), BoardModel.EMPTY)


# --- Mímico -----------------------------------------------------------------

func test_mimico_muerde_una_de_dos_piezas() -> void:
	var state := _game()
	state.tray.assign(["dot", "t_up", "line2_h"])
	state.fantasy.add_creature(state.board, Vector2i(2, 0), FantasyState.CHEST, 0, true)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	_fill_row_except(state, 0, [2, 7])
	var results: Array[Dictionary] = []
	state.placed.connect(func(result: Dictionary) -> void: results.append(result))
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	var left: int = state.tray.filter(func(id: String) -> bool: return not id.is_empty()).size()
	assert_eq(left, 1, "de las 2 piezas que quedaban, queda 1")
	assert_eq(state.fantasy.spell, "", "no da hechizo")
	assert_eq(results[0]["fantasy_points"], 0, "ni puntos")


func test_mimico_muerde_la_ultima_pieza_y_llega_tanda_nueva() -> void:
	var state := _game()
	state.tray.assign(["dot", "", "t_up"])
	state.fantasy.add_creature(state.board, Vector2i(2, 0), FantasyState.CHEST, 0, true)
	state.board.set_cell(0, 7, PieceCatalog.Family.DOT)
	_fill_row_except(state, 0, [2, 7])
	assert_true(state.place_from_tray(0, Vector2i(7, 0)))
	assert_eq(state.tray, ["dot", "dot", "dot"] as Array[String], "se comió la T y llegó una tanda nueva")


func test_mimico_nunca_vacia_un_hueco_ya_vacio() -> void:
	for seed_value in 10:
		var state := _game()
		state.fantasy.rng.seed = seed_value
		state.tray.assign(["dot", "", "t_up"])
		state.fantasy.begin_turn()
		state._bite_tray()
		assert_eq(state.tray[1], "", "el hueco vacío sigue vacío")
		assert_eq(state.tray.filter(func(id: String) -> bool: return not id.is_empty()).size(), 1)


# --- Ayudas -------------------------------------------------------------

func assert_ne_clock(fantasy: FantasyState, cell: Vector2i) -> void:
	assert_true(fantasy.creatures[cell]["type"] != FantasyState.CLOCK,
		"no sale un Reloj con %d colocaciones" % fantasy.placements)


func _game() -> GameState:
	var state := GameState.new(DotGenerator.new())
	state.fantasy_enabled = true
	state.fantasy_seed = 5
	state.new_game()
	state.fantasy.tray_runes.assign([{}, {}, {}])   # sin runas al azar de la tanda inicial
	state.fantasy.spell = ""
	return state


## Llena la fila "y" con bloques normales salvo las columnas de "gaps" (que no
## se tocan, por si tienen una criatura).
func _fill_row_except(state: GameState, y: int, gaps: Array) -> void:
	for x in 8:
		if not x in gaps:
			state.board.set_cell(x, y, PieceCatalog.Family.LINE)
