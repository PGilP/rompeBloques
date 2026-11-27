## Tests de la puntuación (spec scoring). Los números de los escenarios son
## los del spec, para comprobar exactamente lo que dice.
extends "res://tests/base_test_case.gd"


func _new_score() -> ScoreModel:
	var score := ScoreModel.new()
	score.new_game()
	return score


# --- Puntos por celdas y líneas -----------------------------------------

func test_pieza_sin_lineas() -> void:
	var score := _new_score()
	assert_eq(score.register_placement(4, 0, 0, false), 4)
	assert_eq(score.score, 4)


func test_una_fila_sin_racha_previa() -> void:
	var score := _new_score()
	assert_eq(score.register_placement(3, 8, 1, false), 83)


func test_fila_y_columna_a_la_vez() -> void:
	var score := _new_score()
	assert_eq(score.register_placement(1, 15, 2, false), 301)


# --- Racha --------------------------------------------------------------

func test_dos_colocaciones_seguidas_con_lineas() -> void:
	var score := _new_score()
	score.register_placement(3, 8, 1, false)
	assert_eq(score.streak, 1)
	assert_eq(score.register_placement(2, 16, 2, false), 642)
	assert_eq(score.streak, 2)


func test_dos_fallos_no_rompen_la_racha() -> void:
	var score := _racha_2()
	score.register_placement(4, 0, 0, false)
	score.register_placement(4, 0, 0, false)
	assert_eq(score.streak, 2, "sigue en 2 tras dos fallos")
	score.register_placement(3, 8, 1, false)
	assert_eq(score.streak, 3)


func test_tres_fallos_rompen_la_racha() -> void:
	var score := _racha_2()
	for i in 3:
		score.register_placement(4, 0, 0, false)
	assert_eq(score.streak, 0)


func test_tras_romper_la_racha_vuelve_a_multiplicar_por_1() -> void:
	var score := _racha_2()
	for i in 3:
		score.register_placement(1, 0, 0, false)
	assert_eq(score.register_placement(3, 8, 1, false), 83)


# --- Tablero vacío ------------------------------------------------------

func test_vaciar_el_tablero() -> void:
	var score := _new_score()
	# 1 celda + fila (10 × 8 × 1 × 1) + premio de 500, sin multiplicar.
	assert_eq(score.register_placement(1, 8, 1, true), 1 + 80 + ScoreModel.EMPTY_BOARD_BONUS)


func test_premio_sin_multiplicador() -> void:
	var score := _racha_2()
	# Racha pasa a 3: 1 + 10 × 8 × 1 × 3 = 241, más 500 sin multiplicar.
	assert_eq(score.register_placement(1, 8, 1, true), 241 + ScoreModel.EMPTY_BOARD_BONUS)


# --- Récord y partida nueva ---------------------------------------------

func test_superar_el_record() -> void:
	var score := ScoreModel.new()
	score.best = 1000
	score.new_game()
	score.score = 1040
	score.register_placement(10, 0, 0, false)
	assert_eq(score.best, 1050)
	assert_true(score.is_new_best())


func test_sin_superar_el_record() -> void:
	var score := ScoreModel.new()
	score.best = 1000
	score.new_game()
	score.register_placement(4, 0, 0, false)
	assert_eq(score.best, 1000)
	assert_false(score.is_new_best())


func test_partida_nueva_conserva_el_record() -> void:
	var score := _new_score()
	score.score = 795
	score.register_placement(5, 0, 0, false)
	score.streak = 4
	score.new_game()
	assert_eq(score.score, 0)
	assert_eq(score.streak, 0)
	assert_eq(score.misses, 0)
	assert_true(score.best >= 800)


## Puntuación con la racha ya en 2.
func _racha_2() -> ScoreModel:
	var score := _new_score()
	score.register_placement(1, 8, 1, false)
	score.register_placement(1, 8, 1, false)
	return score
