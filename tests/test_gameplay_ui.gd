## Tests de la pantalla de juego completa: simulan toques de verdad (pulsar,
## arrastrar y soltar) sobre la escena game.tscn y comprueban el resultado.
## Cubren los specs piece-tray y game-session desde el punto de vista del jugador.
extends "res://tests/base_test_case.gd"

const GAME_SCENE: String = "res://scenes/game.tscn"

var _holder: Control
var _main: Control


# --- Arrastrar y soltar -------------------------------------------------

func test_soltar_en_sitio_valido() -> void:
	await _open(["t_down", "dot", "dot"])
	await _drag_to(0, Vector2i(3, 4))
	assert_eq(_board().get_cell(3, 4), PieceCatalog.Family.T, "celda (3,4)")
	assert_eq(_board().get_cell(4, 5), PieceCatalog.Family.T, "celda (4,5)")
	assert_eq(_state().tray[0], "", "el hueco queda vacío")
	_close()


func test_soltar_en_sitio_invalido_vuelve_al_hueco() -> void:
	await _open(["t_down", "dot", "dot"])
	_board().set_cell(4, 4, PieceCatalog.Family.DOT)
	await _drag_to(0, Vector2i(3, 4))
	assert_eq(_board().filled_count(), 1, "el tablero no cambia")
	assert_eq(_state().tray[0], "t_down", "la pieza sigue en la bandeja")
	# La pieza vuelve volando: mientras tanto, el hueco sigue oculto.
	assert_false(_slot_view(0).visible, "durante la vuelta el hueco está oculto")
	await tree.create_timer(TrayView.RETURN_TIME + 0.1).timeout
	assert_true(_slot_view(0).visible, "la pieza vuelve a verse en su hueco")
	_close()


func test_soltar_fuera_del_tablero() -> void:
	await _open(["line5_h", "dot", "dot"])
	await _drag_to(0, Vector2i(5, 0))   # se saldría por la derecha
	assert_true(_board().is_empty())
	assert_eq(_state().tray[0], "line5_h")
	_close()


func test_tocar_sin_arrastrar_no_rota() -> void:
	await _open(["l4_b", "dot", "dot"])
	var slot_center := _slot_center(0)
	await _touch(0, slot_center, true)
	await _touch(0, slot_center, false)
	assert_eq(_state().tray[0], "l4_b", "misma pieza y misma orientación")
	assert_true(_board().is_empty())
	_close()


func test_con_giro_tocar_gira_la_pieza() -> void:
	await _open(["t_down", "dot", "dot"])
	_state().rotation_enabled = true
	var slot_center := _slot_center(0)
	await _touch(0, slot_center, true)
	await _touch(0, slot_center, false)
	assert_eq(_state().tray[0], "t_left", "la T hacia abajo pasa a apuntar a la izquierda")
	assert_true(_board().is_empty(), "no se coloca nada")
	assert_false(_tray_view().is_dragging())
	assert_true(_slot_view(0).visible, "la pieza se ve en su hueco")
	assert_true(_slot_view(0).rotation < 0.0, "está animando el giro")
	await tree.create_timer(TrayView.ROTATE_TIME + 0.1).timeout
	assert_eq(_slot_view(0).rotation, 0.0, "al terminar queda recta")
	_close()


func test_con_giro_cuatro_toques_vuelven_al_original() -> void:
	await _open(["l4_b", "dot", "dot"])
	_state().rotation_enabled = true
	var slot_center := _slot_center(0)
	for i in 4:
		await _touch(0, slot_center, true)
		# Si la pieza aún estaba girando, al pulsar el giro se termina al momento.
		assert_eq(_slot_view(0).rotation, 0.0, "pulsar corta la animación anterior")
		await _touch(0, slot_center, false)
	assert_eq(_state().tray[0], "l4_b")
	_close()


func test_con_giro_arrastrar_coloca_sin_girar() -> void:
	await _open(["t_down", "dot", "dot"])
	_state().rotation_enabled = true
	await _drag_to(0, Vector2i(3, 4))
	assert_eq(_board().get_cell(3, 4), PieceCatalog.Family.T, "celda (3,4)")
	assert_eq(_board().get_cell(5, 4), PieceCatalog.Family.T, "celda (5,4): sigue hacia abajo")
	assert_eq(_board().get_cell(4, 5), PieceCatalog.Family.T, "celda (4,5)")
	assert_eq(_state().tray[0], "", "el hueco queda vacío")
	_close()


func test_con_giro_pieza_que_solo_cabe_girada_no_se_atenua() -> void:
	await _open(["line4_v", "dot", "dot"])
	_fill_leaving_horizontal_gap(_board())
	_state().board_changed.emit()
	await tree.process_frame
	assert_true(_tray_view().is_dimmed(0), "en el modo clásico no cabe: atenuada")
	_state().rotation_enabled = true
	_state().board_changed.emit()
	await tree.process_frame
	assert_false(_tray_view().is_dimmed(0), "con giro cabe en horizontal")
	_close()


func test_tocar_sin_mover_no_levanta_la_pieza() -> void:
	for rotation in [false, true]:
		await _open(["t_down", "dot", "dot"])
		_state().rotation_enabled = rotation
		var mode: String = "con giro" if rotation else "clásico"
		var slot_center := _slot_center(0)
		var children_before: int = _tray_view().get_child_count()
		await _touch(0, slot_center, true)
		assert_false(_tray_view().is_dragging(), mode + ": al pulsar no se levanta")
		assert_true(_slot_view(0).visible, mode + ": la pieza sigue en su hueco")
		assert_eq(_tray_view().get_child_count(), children_before, mode + ": no hay copia arrastrada")
		# Un movimiento pequeño (menos de TAP_MAX_DISTANCE) tampoco la levanta.
		var small: float = TrayView.TAP_MAX_DISTANCE * _board_view().cell_size() * 0.5
		await _drag(0, slot_center + Vector2(small, 0))
		assert_false(_tray_view().is_dragging(), mode + ": un temblor del dedo no la levanta")
		await _touch(0, slot_center + Vector2(small, 0), false)
		assert_true(_slot_view(0).visible, mode + ": tras soltar sigue en su hueco")
		assert_true(_board().is_empty(), mode + ": no se coloca nada")
		assert_eq(_state().tray[0], "t_left" if rotation else "t_down", mode + ": solo gira con giro")
		_close()


func test_mover_el_dedo_levanta_la_pieza() -> void:
	await _open(["t_down", "dot", "dot"])
	_state().rotation_enabled = true
	var slot_center := _slot_center(0)
	await _touch(0, slot_center, true)
	var far: float = TrayView.TAP_MAX_DISTANCE * _board_view().cell_size() * 2.0
	await _drag(0, slot_center + Vector2(0, -far))
	assert_true(_tray_view().is_dragging(), "al mover el dedo se levanta")
	assert_false(_slot_view(0).visible, "el hueco queda vacío mientras se arrastra")
	# Se suelta fuera del tablero: vuelve a su hueco sin girar, aunque haya giro.
	await _drag(0, Vector2(10, 10))
	await _touch(0, Vector2(10, 10), false)
	assert_eq(_state().tray[0], "t_down", "un arrastre no gira la pieza")
	assert_true(_board().is_empty())
	_close()


func test_segundo_dedo_se_ignora() -> void:
	await _open(["dot", "t_up", "dot"])
	await _touch(0, _slot_center(0), true)
	await _drag(0, _slot_center(0) + Vector2(0, -100))   # la pieza se levanta al mover el dedo
	await _touch(1, _slot_center(1), true)     # segundo dedo sobre otra pieza
	await _drag(1, Vector2(100, 300))
	await _touch(1, Vector2(100, 300), false)  # soltar el segundo dedo no hace nada
	assert_true(_tray_view().is_dragging(), "el primer dedo sigue arrastrando")
	assert_eq(_state().tray[1], "t_up", "la segunda pieza no se ha movido")
	var finger := _finger_for(PieceCatalog.by_id("dot"), Vector2i(6, 6))
	await _drag(0, finger)
	await _touch(0, finger, false)
	assert_eq(_board().get_cell(6, 6), PieceCatalog.Family.DOT, "el primer dedo coloca su pieza")
	_close()


func test_fila_y_columna_desaparecen() -> void:
	await _open(["dot", "dot", "dot"])
	for i in 8:
		if i != 5:
			_board().set_cell(i, 2, PieceCatalog.Family.LINE)  # fila 2 sin (5,2)
		if i != 2:
			_board().set_cell(5, i, PieceCatalog.Family.LINE)  # columna 5 sin (5,2)
	assert_eq(_board().find_full_lines()["rows"], [] as Array[int], "antes de soltar no hay líneas completas")
	await _drag_to(0, Vector2i(5, 2))
	assert_true(_board().is_empty(), "se eliminan la fila y la columna; quedan %d celdas" % _board().filled_count())
	_close()


func test_tanda_nueva_al_usar_las_tres() -> void:
	await _open(["dot", "dot", "dot"])
	await _drag_to(0, Vector2i(0, 0))
	await _drag_to(1, Vector2i(2, 0))
	await _drag_to(2, Vector2i(4, 0))
	for slot in 3:
		assert_false(_state().tray[slot].is_empty(), "hueco %d con pieza nueva" % slot)
		assert_true(_slot_view(slot).visible, "hueco %d visible" % slot)
	_close()


# --- Fin de partida -----------------------------------------------------

func test_fin_de_partida_y_jugar_otra_vez() -> void:
	await _open(["dot", "square3", ""])
	_fill_leaving_diagonal(_board())
	await _drag_to(0, Vector2i(0, 0))
	var layer: Control = _main.get_node("GameOverLayer")
	assert_true(layer.visible, "aparece la pantalla de fin de partida")

	# Con la pantalla de fin, las piezas no se pueden arrastrar.
	await _touch(0, _slot_center(1), true)
	assert_false(_tray_view().is_dragging(), "piezas bloqueadas")
	await _touch(0, _slot_center(1), false)

	var button: Button = _main.get_node("%PlayAgainButton")
	button.pressed.emit()
	await tree.process_frame
	assert_false(layer.visible, "se oculta la pantalla de fin")
	assert_true(_board().is_empty(), "tablero vacío")
	assert_false(_state().is_over)
	_close()


# --- Marcador y puntuación en pantalla ----------------------------------

func test_marcador_se_actualiza_al_colocar() -> void:
	await _open(["t_down", "dot", "dot"])
	assert_eq(_label("ScoreValue").text, "0")
	await _drag_to(0, Vector2i(0, 0))
	# La puntuación cuenta hasta el valor nuevo: al terminar se ve entera.
	await tree.create_timer(HudView.COUNT_TIME + 0.1).timeout
	assert_eq(_label("ScoreValue").text, "4")
	assert_eq(_label("BestValue").text, "4")
	_close()


func test_la_puntuacion_cuenta_y_salta() -> void:
	await _open(["dot", "dot", "dot"])
	_state().score_changed.emit(100, 100, 0)
	await tree.create_timer(HudView.COUNT_TIME + 0.1).timeout
	assert_eq(_label("ScoreValue").text, "100")
	_state().score_changed.emit(150, 150, 0)
	await tree.create_timer(HudView.COUNT_TIME / 2.0).timeout
	var middle: int = int(_label("ScoreValue").text)
	assert_true(middle > 100 and middle < 150, "a mitad cuenta por un valor intermedio (%d)" % middle)
	assert_true(_label("ScoreValue").scale.x > 1.0, "da un salto")
	await tree.create_timer(HudView.COUNT_TIME).timeout
	assert_eq(_label("ScoreValue").text, "150", "al terminar, el valor final")
	assert_eq(_label("ScoreValue").scale, Vector2.ONE, "y vuelve a su tamaño")
	_close()


func test_salto_proporcional_a_los_puntos() -> void:
	await _open(["dot", "dot", "dot"])
	var hud: HudView = _main.hud_view
	_state().score_changed.emit(10, 10, 0)
	var small: float = hud.last_pop_scale
	_state().score_changed.emit(210, 210, 0)
	var big: float = hud.last_pop_scale
	assert_true(big > small, "+200 salta más que +10")
	_close()


func test_seguir_jugando_mientras_cuenta() -> void:
	await _open(["dot", "dot", "dot"])
	_state().score_changed.emit(100, 100, 0)
	# Antes de que termine de contar, otra jugada.
	await tree.process_frame
	_state().score_changed.emit(300, 300, 0)
	await tree.create_timer(HudView.COUNT_TIME + 0.1).timeout
	assert_eq(_label("ScoreValue").text, "300", "sigue contando hasta la puntuación final")
	_close()


func test_corona_al_batir_el_record() -> void:
	await _open(["dot", "dot", "dot"])
	var hud: HudView = _main.hud_view
	hud.begin(1000)
	_state().score_changed.emit(900, 1000, 0)
	assert_false(hud.crowned, "sin batir el récord no hay corona")
	_state().score_changed.emit(1050, 1050, 0)
	await tree.create_timer(0.6).timeout
	assert_true(hud.crowned, "al pasar de 1000 se bate el récord")
	assert_eq(hud.score_crown.modulate.a, 1.0, "la corona se ve junto a la puntuación")
	assert_eq(hud.best_icon.modulate, Color.WHITE, "el destello de la cabecera termina")
	_close()


func test_sin_corona_con_record_0() -> void:
	await _open(["dot", "dot", "dot"])
	var hud: HudView = _main.hud_view
	hud.begin(0)
	_state().score_changed.emit(40, 40, 0)
	await tree.create_timer(0.6).timeout
	assert_false(hud.crowned, "con récord 0 no sale la corona")
	assert_eq(hud.score_crown.modulate.a, 0.0)
	_close()


func test_partida_nueva_quita_la_corona() -> void:
	await _open(["dot", "dot", "dot"])
	var hud: HudView = _main.hud_view
	hud.begin(100)
	_state().score_changed.emit(150, 150, 0)
	await tree.create_timer(0.6).timeout
	assert_true(hud.crowned)
	_main.start_new_game()
	assert_false(hud.crowned, "partida nueva: sin corona")
	assert_eq(hud.score_crown.modulate.a, 0.0)
	assert_eq(_label("ScoreValue").text, "0")
	_close()


func test_partida_nueva_pone_0_de_golpe() -> void:
	await _open(["dot", "dot", "dot"])
	_state().score_changed.emit(500, 500, 0)
	await tree.create_timer(HudView.COUNT_TIME + 0.1).timeout
	_main.start_new_game()
	assert_eq(_label("ScoreValue").text, "0", "al empezar otra partida, 0 al momento")
	_close()


func test_racha_visible_a_partir_de_2() -> void:
	await _open(["dot", "dot", "dot"])
	for x in 7:
		_board().set_cell(x, 0, PieceCatalog.Family.LINE)
		_board().set_cell(x, 1, PieceCatalog.Family.LINE)
	_board().set_cell(0, 5, PieceCatalog.Family.DOT)  # para no vaciar el tablero
	await _drag_to(0, Vector2i(7, 0))
	assert_eq(_label("StreakValue").modulate.a, 0.0, "con racha 1 no se ve")
	await _drag_to(1, Vector2i(7, 1))
	assert_eq(_label("StreakValue").text, "x2")
	assert_eq(_label("StreakValue").modulate.a, 1.0, "con racha 2 se ve")
	_close()


func test_superar_el_record_en_pantalla() -> void:
	await _open(["line2_h", "dot", "dot"])
	_state().score.best = 1000
	_state().score.score = 1048
	await _drag_to(0, Vector2i(0, 0))
	assert_eq(_label("BestValue").text, "1050")
	_close()


func test_record_con_corona_sin_la_palabra() -> void:
	await _open(["dot", "dot", "dot"])
	var best_icon: IconView = _main.get_node("%BestIcon")
	assert_eq(best_icon.icon_id, "crown", "el récord lleva la corona")
	assert_true(best_icon.is_visible_in_tree())
	# En la pantalla de juego ya no aparece la palabra "Récord" en la cabecera.
	for node in _main.get_node("%TopBar").find_children("*", "Label", true, false):
		assert_false((node as Label).text.to_lower().contains("récord"), "sin la palabra Récord")
	_close()


func test_fin_de_partida_con_nuevo_record() -> void:
	await _open(["dot", "square3", ""])
	_fill_leaving_diagonal(_board())
	await _drag_to(0, Vector2i(0, 0))
	assert_true(_label("NewBestLabel").visible, "aviso de nuevo récord")
	await tree.create_timer(GameController.CARD_TIME + GameController.FINAL_COUNT_TIME + 0.2).timeout
	assert_eq(_label("FinalScoreLabel").text, "1", "la puntuación termina de contar")
	assert_eq(_label("FinalBestLabel").text, "1", "el récord junto a la corona")
	var crown: IconView = _main.final_crown
	assert_eq(crown.icon_id, "crown")
	assert_eq(crown.scale, Vector2.ONE, "la corona se asienta")
	assert_eq(crown.modulate, Color.WHITE, "y termina el destello")
	_close()


func test_fin_de_partida_sin_nuevo_record() -> void:
	await _open(["dot", "square3", ""])
	_state().score.best = 5000
	_state().score.best_at_start = 5000
	_fill_leaving_diagonal(_board())
	await _drag_to(0, Vector2i(0, 0))
	assert_false(_label("NewBestLabel").visible, "sin aviso")
	assert_eq(_main.final_crown.scale, Vector2.ONE, "sin récord, la corona no cae")
	assert_true(_main.game_over_card is StyledPanel, "el fin de partida es una tarjeta")
	assert_eq(_main.play_again_button.icon_id, "replay", "Jugar otra vez con flecha circular")
	assert_eq(_main.game_over_menu_button.icon_id, "home", "Menú con la casa")
	await tree.create_timer(GameController.CARD_TIME + GameController.FINAL_COUNT_TIME + 0.2).timeout
	assert_eq(_label("FinalScoreLabel").text, "1")
	assert_eq(_label("FinalBestLabel").text, "5000", "la corona con el récord")
	_close()


# --- Previsualización (spec placement-feedback) -------------------------

func test_sombra_en_posicion_valida() -> void:
	await _open(["t_down", "dot", "dot"])
	var finger := _finger_for(PieceCatalog.by_id("t_down"), Vector2i(3, 4))
	await _touch(0, _slot_center(0), true)
	await _drag(0, finger)
	var expected: Array[Vector2i] = [Vector2i(3, 4), Vector2i(4, 4), Vector2i(5, 4), Vector2i(4, 5)]
	assert_eq(_board_view().preview_cells, expected, "sombra en las celdas exactas")
	assert_eq(_board_view().preview_family, PieceCatalog.Family.T)
	await _touch(0, finger, false)
	assert_eq(_board_view().preview_cells.size(), 0, "la sombra desaparece al soltar")
	for cell in expected:
		assert_eq(_board().get_cell(cell.x, cell.y), PieceCatalog.Family.T, "cae donde la sombra %s" % cell)
	_close()


func test_sin_sombra_en_posicion_invalida() -> void:
	await _open(["t_down", "dot", "dot"])
	_board().set_cell(4, 4, PieceCatalog.Family.DOT)
	await _touch(0, _slot_center(0), true)
	await _drag(0, _finger_for(PieceCatalog.by_id("t_down"), Vector2i(3, 4)))   # celda ocupada
	assert_eq(_board_view().preview_cells.size(), 0, "sin sombra sobre celdas ocupadas")
	await _drag(0, _finger_for(PieceCatalog.by_id("t_down"), Vector2i(6, 0)))   # se sale
	assert_eq(_board_view().preview_cells.size(), 0, "sin sombra fuera del tablero")
	await _touch(0, Vector2(10, 10), false)
	_close()


func test_resaltado_de_lineas() -> void:
	await _open(["dot", "dot", "dot"])
	for x in 7:
		_board().set_cell(x, 4, PieceCatalog.Family.LINE)   # fila 4 sin (7,4)
	await _touch(0, _slot_center(0), true)
	await _drag(0, _finger_for(PieceCatalog.by_id("dot"), Vector2i(7, 4)))
	assert_eq(_board_view().preview_rows, [4] as Array[int], "fila 4 resaltada")
	await _drag(0, _finger_for(PieceCatalog.by_id("dot"), Vector2i(2, 1)))
	assert_eq(_board_view().preview_rows, [] as Array[int], "al apartarla desaparece")
	assert_eq(_board_view().preview_cells, [Vector2i(2, 1)] as Array[Vector2i])
	await _touch(0, Vector2(10, 10), false)
	_close()


func test_pieza_que_no_cabe_atenuada() -> void:
	await _open(["dot", "square3", "dot"])
	_fill_leaving_diagonal(_board())
	_state().board_changed.emit()
	await tree.process_frame
	assert_true(_tray_view().is_dimmed(1), "el 3x3 no cabe: atenuado")
	assert_false(_tray_view().is_dimmed(0), "el punto cabe")
	_close()


func test_pieza_atenuada_vuelve_a_caber() -> void:
	await _open(["line3_v", "square3", "dot"])
	# Tablero lleno salvo (7,5), (7,6) y (7,7): la línea vertical de 3 las
	# llena y completa a la vez las filas 5, 6 y 7, que dejan sitio al 3x3.
	_board().cells.fill(PieceCatalog.Family.SQUARE)
	for y in [5, 6, 7]:
		_board().set_cell(7, y, BoardModel.EMPTY)
	_state().board_changed.emit()
	await tree.process_frame
	assert_true(_tray_view().is_dimmed(1), "antes no cabe")
	await _drag_to(0, Vector2i(7, 5))
	assert_false(_tray_view().is_dimmed(1), "tras eliminar la fila y la columna, cabe")
	_close()


# --- Animaciones --------------------------------------------------------

func test_animacion_de_eliminacion() -> void:
	await _open(["dot", "dot", "dot"])
	for x in 7:
		_board().set_cell(x, 4, PieceCatalog.Family.LINE)
	_board().set_cell(0, 0, PieceCatalog.Family.DOT)
	await _drag_to(0, Vector2i(7, 4))
	assert_eq(_effects_of(ClearedCell).size(), 8, "8 celdas animándose")
	# Mientras se anima, las celdas ya están libres y se puede seguir jugando.
	assert_eq(_board().get_cell(3, 4), BoardModel.EMPTY)
	await _drag_to(1, Vector2i(3, 4))
	assert_eq(_board().get_cell(3, 4), PieceCatalog.Family.DOT, "se coloca durante la animación")
	await tree.create_timer(ClearedCell.LIFETIME + 0.05).timeout
	assert_eq(_effects_of(ClearedCell).size(), 0, "a los 0,5 s ya no queda ninguna")
	_close()


func test_textos_con_combo() -> void:
	await _open(["dot", "dot", "dot"])
	for x in 7:
		_board().set_cell(x, 4, PieceCatalog.Family.LINE)
	_board().set_cell(0, 0, PieceCatalog.Family.DOT)
	_state().score.streak = 2
	await _drag_to(0, Vector2i(7, 4))
	var texts := _floating_texts()
	assert_true("+241" in texts, "puntos ganados (1 + 10 × 8 × 1 × 3): %s" % [texts])
	assert_true("¡Combo x3!" in texts, "combo: %s" % [texts])
	assert_false("¡Tablero limpio!" in texts)
	await tree.create_timer(FloatingText.DURATION + 0.1).timeout
	assert_eq(_floating_texts().size(), 0, "se desvanecen solos")
	_close()


func test_texto_tablero_limpio() -> void:
	await _open(["dot", "dot", "dot"])
	for x in 7:
		_board().set_cell(x, 4, PieceCatalog.Family.LINE)
	await _drag_to(0, Vector2i(7, 4))
	var texts := _floating_texts()
	assert_true("¡Tablero limpio!" in texts, "tablero limpio: %s" % [texts])
	assert_true("+581" in texts, "1 + 80 + 500: %s" % [texts])
	assert_false("¡Combo x1!" in texts, "con racha 1 no hay combo")
	_close()


func test_sin_lineas_no_hay_texto() -> void:
	await _open(["dot", "dot", "dot"])
	await _drag_to(0, Vector2i(2, 2))
	assert_eq(_floating_texts().size(), 0)
	assert_eq(_effects_of(ClearedCell).size(), 0)
	_close()


# --- Modo fantasía (change 11) ------------------------------------------------

func test_el_tablero_dibuja_criaturas_piedra_y_runas() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	assert_eq(_board_view().fantasy, _state().fantasy, "el tablero tiene la capa de la partida")
	var fantasy := _state().fantasy
	var board := _board()
	fantasy.add_creature(board, Vector2i(0, 0), FantasyState.GOLEM)
	fantasy.creatures[Vector2i(0, 0)]["hits"] = 1
	fantasy.add_creature(board, Vector2i(1, 0), FantasyState.SLIME)
	fantasy.add_creature(board, Vector2i(2, 0), FantasyState.CLOCK, 4)
	fantasy.add_creature(board, Vector2i(3, 0), FantasyState.CHEST, 0, true)
	fantasy.add_stone(board, Vector2i(4, 0))
	board.set_cell(5, 0, PieceCatalog.Family.T)
	fantasy.runes[Vector2i(5, 0)] = FantasyState.FIRE
	board.set_cell(6, 0, PieceCatalog.Family.NEUTRAL)   # bloque purificado
	for style in StyleManager.all_styles():
		StyleManager.set_current_by_id(style.id)
		_state().board_changed.emit()
		await tree.process_frame
	# Si algo fallara al dibujar, el ejecutor lo contaría como error.
	_close()


func test_aura_del_hueco_magico() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	assert_false(_tray_view().is_aura_active(), "sin hechizo, el círculo no late")
	_state().fantasy.spell = FantasyState.BOMB
	_state().tray_changed.emit()
	await tree.create_timer(TrayView.AURA_PERIOD / 2.0).timeout
	assert_true(_tray_view().is_aura_active(), "con hechizo, el aura está encendida")
	assert_true(_tray_view().aura_pulse > 0.0, "y late")
	_state().fantasy.spell = ""
	_state().tray_changed.emit()
	assert_false(_tray_view().is_aura_active(), "al gastarlo, se apaga")
	assert_eq(_tray_view().aura_pulse, 0.0)
	_close()


func test_partida_sin_fantasia_tablero_sin_capa() -> void:
	await _open(["dot", "dot", "dot"])
	assert_eq(_board_view().fantasy, null)
	assert_false(_tray_view().has_spell_slot(), "sin hueco mágico")
	_main.pause_game()
	assert_false(_main.legend_button.visible, "sin fantasía, la pausa no tiene leyenda")
	_main.resume_game()
	_close()


func test_leyenda_desde_la_pausa_de_fantasia() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	var filled_before := _board().filled_count()
	var tray_before := _state().tray.duplicate()
	_main.pause_game()
	assert_true(_main.legend_button.visible, "en fantasía, la pausa tiene leyenda")
	_main.legend_button.pressed.emit()
	assert_true(_main.legend.visible, "se abre la leyenda")
	assert_eq(_main.legend.rows.size(), 14, "las 14 casillas especiales")
	_main.legend.close_button.pressed.emit()
	assert_false(_main.legend.visible, "se cierra")
	assert_true(_main.pause_layer.visible, "la pausa sigue abierta")
	assert_true(tree.paused, "el juego sigue parado")
	assert_eq(_board().filled_count(), filled_before, "el tablero no cambia")
	assert_eq(_state().tray, tray_before, "la bandeja no cambia")
	_main.resume_game()
	_close()


func test_arrastrar_la_bomba_resalta_y_se_aplica() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	_state().fantasy.spell = FantasyState.BOMB
	_state().fantasy.turns_to_spawn = 100
	for y in range(3, 6):
		for x in range(3, 6):
			_board().set_cell(x, y, PieceCatalog.Family.LINE)
	_state().tray_changed.emit()
	await tree.process_frame
	var finger := _finger_for(PieceCatalog.by_id("dot"), Vector2i(4, 4))
	await _touch(0, _spell_slot_center(), true)
	await _drag(0, finger)
	assert_true(_tray_view().is_dragging(), "el hechizo se arrastra")
	assert_eq(_board_view().spell_preview_cells.size(), 9, "se resalta el 3x3")
	await _touch(0, finger, false)
	assert_eq(_board().filled_count(), 0, "la Bomba vació el 3x3")
	assert_eq(_state().fantasy.spell, "", "el hueco mágico queda vacío")
	_close()


func test_soltar_un_hechizo_fuera_vuelve_al_hueco() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	_state().fantasy.spell = FantasyState.BOMB
	_state().tray_changed.emit()
	await tree.process_frame
	await _touch(0, _spell_slot_center(), true)
	await _drag(0, Vector2(10, 10))
	await _touch(0, Vector2(10, 10), false)
	assert_eq(_state().fantasy.spell, FantasyState.BOMB, "sigue en el hueco")
	assert_eq(_state().fantasy.placements, 0, "no se ha usado")
	await tree.create_timer(TrayView.RETURN_TIME + 0.1).timeout
	assert_true(_tray_view()._spell_view.visible, "vuelve a verse en el hueco")
	_close()


func test_tocar_el_rayo_cambia_su_direccion() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	_state().fantasy.spell = FantasyState.RAY
	_state().tray_changed.emit()
	await tree.process_frame
	await _touch(0, _spell_slot_center(), true)
	await _touch(0, _spell_slot_center(), false)
	assert_true(_state().fantasy.ray_vertical, "ahora vertical")
	assert_eq(_state().fantasy.spell, FantasyState.RAY, "sin usarlo")
	assert_true(_tray_view()._spell_view.vertical, "la vista lo muestra")
	_close()


func test_segundo_dedo_no_mueve_el_hechizo() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	_state().fantasy.spell = FantasyState.BOMB
	_state().tray_changed.emit()
	await tree.process_frame
	await _touch(0, _slot_center(0), true)
	await _drag(0, _slot_center(0) + Vector2(0, -100))
	await _touch(1, _spell_slot_center(), true)
	await _drag(1, Vector2(200, 300))
	assert_true(_tray_view()._spell_view.visible, "el hechizo sigue en su hueco")
	await _touch(1, Vector2(200, 300), false)
	await _touch(0, Vector2(10, 10), false)
	assert_eq(_state().fantasy.spell, FantasyState.BOMB)
	_close()


func test_cadena_animada_por_oleadas() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	_state().fantasy.turns_to_spawn = 100
	# Fila 3 completa salvo (7,3), con una Cruz en (2,3); en la columna 2 hay
	# una runa de Fuego en (2,6) con vecinas ocupadas.
	for x in 7:
		_board().set_cell(x, 3, PieceCatalog.Family.LINE)
	_state().fantasy.runes[Vector2i(2, 3)] = FantasyState.CROSS
	_board().set_cell(2, 6, PieceCatalog.Family.LINE)
	_state().fantasy.runes[Vector2i(2, 6)] = FantasyState.FIRE
	_board().set_cell(1, 6, PieceCatalog.Family.LINE)
	_board().set_cell(3, 6, PieceCatalog.Family.LINE)
	_state().board_changed.emit()
	await _drag_to(0, Vector2i(7, 3))
	assert_eq(_board().get_cell(1, 6), BoardModel.EMPTY, "el estado ya está al día desde el principio")
	assert_eq(_effects_of(ClearedCell).size(), 8, "oleada 0: solo la fila")
	assert_eq(_effects_of(PulseRing).size(), 1, "y el destello de la Cruz")
	await tree.create_timer(EffectsLayer.STEP_DELAY + 0.05).timeout
	assert_eq(_effects_of(ClearedCell).size(), 9, "oleada 1: la celda (2,6) de la columna de la Cruz")
	assert_eq(_effects_of(PulseRing).size(), 2, "y el destello del Fuego")
	await tree.create_timer(EffectsLayer.STEP_DELAY).timeout
	assert_eq(_effects_of(ClearedCell).size(), 11, "oleada 2: las dos vecinas del Fuego")
	_close()


func test_golpe_hace_temblar_la_celda() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	_state().fantasy.turns_to_spawn = 100
	for x in 7:
		_board().set_cell(x, 3, PieceCatalog.Family.LINE)
	_state().fantasy.add_creature(_board(), Vector2i(2, 3), FantasyState.GOLEM)
	_state().board_changed.emit()
	await _drag_to(0, Vector2i(7, 3))
	assert_true(_board_view().is_shaking(Vector2i(2, 3)), "el Golem tiembla al recibir el golpe")
	await tree.create_timer(BoardView.SHAKE_TIME + 0.1).timeout
	assert_false(_board_view().is_shaking(Vector2i(2, 3)), "y deja de temblar")
	_close()


func test_se_puede_jugar_durante_la_animacion() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	_state().fantasy.turns_to_spawn = 100
	for x in 7:
		_board().set_cell(x, 3, PieceCatalog.Family.LINE)
	_state().fantasy.runes[Vector2i(4, 3)] = FantasyState.FIRE
	_board().set_cell(4, 4, PieceCatalog.Family.LINE)
	_state().board_changed.emit()
	await _drag_to(0, Vector2i(7, 3))
	# Sin esperar a que termine la animación, se coloca otra pieza.
	await _drag_to(1, Vector2i(0, 7))
	assert_eq(_board().get_cell(0, 7), PieceCatalog.Family.DOT, "la segunda pieza se coloca")
	_close()


func test_primer_reloj_muestra_su_tarjeta_y_el_segundo_no() -> void:
	await _open_fantasy(["dot", "dot", "dot"], false)
	var cards: FirstTimeLayer = _main.first_time_layer
	_state().fantasy.add_creature(_board(), Vector2i(3, 3), FantasyState.CLOCK, 5)
	_state().board_changed.emit()
	await tree.process_frame
	assert_eq(cards.current, "clock", "sale la tarjeta del Reloj")
	assert_true(cards.visible)
	assert_false(_tray_view().enabled, "mientras, la bandeja no responde")
	assert_true("clock" in SaveService.fantasy_seen, "se apunta como vista")
	await _touch(0, Vector2(360, 640), true)
	await _touch(0, Vector2(360, 640), false)
	assert_false(cards.visible, "un toque la cierra")
	assert_true(_tray_view().enabled, "y la bandeja vuelve a responder")
	_state().fantasy.add_creature(_board(), Vector2i(5, 5), FantasyState.CLOCK, 5)
	_state().board_changed.emit()
	await tree.process_frame
	assert_false(cards.visible, "el segundo Reloj no muestra tarjeta")
	_close()


func test_varias_tarjetas_salen_una_tras_otra() -> void:
	await _open_fantasy(["dot", "dot", "dot"], false)
	var cards: FirstTimeLayer = _main.first_time_layer
	_state().fantasy.add_creature(_board(), Vector2i(1, 1), FantasyState.GOLEM)
	_state().fantasy.spell = FantasyState.BOMB
	_state().tray_changed.emit()
	await tree.process_frame
	var shown: Array[String] = [cards.current]
	await _touch(0, Vector2(360, 640), true)
	await _touch(0, Vector2(360, 640), false)
	shown.append(cards.current)
	await _touch(0, Vector2(360, 640), true)
	await _touch(0, Vector2(360, 640), false)
	assert_eq(shown, ["golem", "bomb"] as Array[String], "primero el Golem y luego la Bomba")
	assert_false(cards.visible)
	_close()


func test_las_tarjetas_vistas_se_guardan_en_el_perfil() -> void:
	await _open_fantasy(["dot", "dot", "dot"], false)
	_state().fantasy.add_creature(_board(), Vector2i(1, 1), FantasyState.SLIME)
	_state().board_changed.emit()
	await tree.process_frame
	var saved: Dictionary = SaveService.read_json(SaveService.profile_path())
	assert_true("slime" in saved["fantasy_seen"], "al reabrir la app no volverá a salir")
	_close()


func test_purificar_atenuado_sin_criaturas() -> void:
	await _open_fantasy(["dot", "dot", "dot"])
	_state().fantasy.spell = FantasyState.PURIFY
	_state().tray_changed.emit()
	await tree.process_frame
	assert_true(_tray_view().is_dimmed(TrayView.SPELL_SLOT), "sin criaturas, atenuado")
	_state().fantasy.add_creature(_board(), Vector2i(2, 2), FantasyState.GOLEM)
	_state().tray_changed.emit()
	await tree.process_frame
	assert_false(_tray_view().is_dimmed(TrayView.SPELL_SLOT), "con una criatura, no")
	_close()


# --- Ayudas -------------------------------------------------------------

## Abre la pantalla de juego con una partida de fantasía nueva (semilla fija)
## y una bandeja concreta, sin runas ni hechizos al azar.
# --- Tamaño de las piezas en la bandeja (change 15) -------------------------------

func test_piezas_de_la_bandeja_a_dos_tercios_del_tablero() -> void:
	await _open(["square2", "dot", "dot"])
	var ratio: float = _slot_view(0).cell_size / _board_view().cell_size()
	assert_true(ratio >= 0.6 and ratio <= 0.7, "celda de la bandeja al %.2f del tablero" % ratio)
	_close()


func test_linea_de_5_cabe_en_su_hueco_con_fantasia() -> void:
	await _open_fantasy(["line5_h", "dot", "dot"])
	var view := _slot_view(0)
	var piece_rect := Rect2(view.position + view.draw_offset, view.pixel_size())
	assert_true(_tray_view().slot_rect(0).encloses(piece_rect), "la línea de 5 se ve entera en su hueco")
	assert_true(view.cell_size < _slot_view(1).cell_size, "y algo más pequeña que las demás")
	_close()


func _open_fantasy(tray: Array, cards_seen: bool = true) -> void:
	# Con todas las tarjetas ya vistas no sale ninguna (no bloquean la bandeja).
	SaveService.fantasy_seen.assign(FirstTimeLayer.CARDS.keys() if cards_seen else [])
	await _open(tray)
	_state().fantasy_enabled = true
	_state().fantasy_seed = 3
	_main.start_new_game()
	_state().tray.assign(tray)
	_state().fantasy.tray_runes.assign([{}, {}, {}])
	_state().fantasy.spell = ""
	_state().tray_changed.emit()
	await tree.process_frame


func _spell_slot_center() -> Vector2:
	return _tray_view().global_position + _tray_view().slot_rect(TrayView.SPELL_SLOT).get_center()


func _effects() -> EffectsLayer:
	return _main.get_node("EffectsLayer")


## Efectos de un tipo concreto que siguen vivos (los que se van a borrar no cuentan).
func _effects_of(type: Variant) -> Array:
	return _effects().get_children().filter(
		func(node: Node) -> bool: return is_instance_of(node, type) and not node.is_queued_for_deletion())


## Textos flotantes visibles ahora mismo.
func _floating_texts() -> Array:
	return _effects_of(FloatingText).map(func(label: FloatingText) -> String: return label.text)


## Etiqueta marcada como nombre único en game.tscn.
func _label(unique_name: String) -> Label:
	return _main.get_node("%" + unique_name)


## Abre la pantalla de juego (720x1280) con una bandeja concreta.
func _open(tray: Array) -> void:
	StyleManager.reset()
	_holder = Control.new()
	_holder.size = Vector2(720, 1280)
	tree.root.add_child(_holder)
	_main = load(GAME_SCENE).instantiate()
	_holder.add_child(_main)
	await tree.process_frame
	await tree.process_frame
	_state().tray.assign(tray)
	_state().tray_changed.emit()
	await tree.process_frame


func _close() -> void:
	_holder.free()


func _state() -> GameState:
	return _main.state


func _board() -> BoardModel:
	return _main.state.board


func _tray_view() -> TrayView:
	return _main.get_node("Margin/Layout/TrayArea/TrayView")


func _board_view() -> BoardView:
	return _main.get_node("Margin/Layout/BoardArea/BoardView")


func _slot_view(slot: int) -> PieceView:
	return _tray_view().get_child(slot)


func _slot_center(slot: int) -> Vector2:
	return _tray_view().global_position + _tray_view().slot_rect(slot).get_center()


## Posición del dedo para que la pieza quede con su esquina en "cell".
func _finger_for(piece: PieceShape, cell: Vector2i) -> Vector2:
	var cell_size := _board_view().cell_size()
	var piece_size := Vector2(piece.size) * cell_size
	var top_left := _board_view().global_position + Vector2(cell) * cell_size
	return top_left + Vector2(piece_size.x / 2.0, piece_size.y + TrayView.DRAG_LIFT_CELLS * cell_size)


## Arrastra la pieza del hueco "slot" hasta que su esquina caiga en "cell" y suelta.
func _drag_to(slot: int, cell: Vector2i) -> void:
	var finger := _finger_for(_state().tray_piece(slot), cell)
	await _touch(0, _slot_center(slot), true)
	await _drag(0, finger)
	await _touch(0, finger, false)


func _touch(finger: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = pressed
	tree.root.push_input(event, true)
	await tree.process_frame


func _drag(finger: int, to: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = to
	tree.root.push_input(event, true)
	await tree.process_frame


## Igual que en test_game_state: tras colocar un punto en (0,0) no cabe un 3x3.
func _fill_leaving_diagonal(board: BoardModel) -> void:
	board.cells.fill(PieceCatalog.Family.SQUARE)
	for i in 8:
		board.set_cell(i, i, BoardModel.EMPTY)
	board.set_cell(1, 0, BoardModel.EMPTY)
	board.set_cell(0, 1, BoardModel.EMPTY)


## Tablero lleno salvo (0,0)-(3,0) y un hueco suelto en cada fila y columna
## restante: la línea de 4 solo cabe en horizontal.
func _fill_leaving_horizontal_gap(board: BoardModel) -> void:
	board.cells.fill(PieceCatalog.Family.SQUARE)
	for x in 4:
		board.set_cell(x, 0, BoardModel.EMPTY)
	for cell in [Vector2i(4, 1), Vector2i(5, 2), Vector2i(6, 3), Vector2i(7, 4),
			Vector2i(4, 5), Vector2i(5, 6), Vector2i(6, 7), Vector2i(7, 7)]:
		board.set_cell(cell.x, cell.y, BoardModel.EMPTY)
