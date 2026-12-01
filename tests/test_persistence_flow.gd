## Tests del recorrido completo de la persistencia con la escena real main.tscn
## (spec persistence): "Continuar", "Jugar" descarta, fin de partida y archivos
## dañados. "Reabrir la app" se simula liberando la pantalla, reiniciando
## StyleManager (como un proceso nuevo) y abriendo main.tscn otra vez.
##
## SaveService apunta a una carpeta temporal (lo hace run_tests.gd), así que
## nunca se toca el perfil real.
extends "res://tests/base_test_case.gd"

const MAIN_SCENE: String = "res://scenes/main.tscn"

var _holder: Control
var _main: Main


# --- Récord y estilos ---------------------------------------------------------

func test_reabrir_tras_un_record_muestra_el_record() -> void:
	await _open()
	SaveService.update_best(2400)
	_reopen_app()
	await _open_keeping_state()
	assert_eq(_menu().best_label.text, "2400")
	_close()


func test_continuar_una_partida_que_batio_el_record_muestra_la_corona() -> void:
	_save_profile(500, 0, false)
	await _play()
	# La partida bate el récord (500) y se sale al menú: se guarda.
	_game().state.score.score = 800
	_game().state.score.best = 800
	SaveService.update_best(800)
	_game().exit_button.pressed.emit()
	await tree.process_frame
	_reopen_app()
	await _open_keeping_state()
	_menu().continue_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_eq(_game().state.score.score, 800)
	assert_true(_game().hud_view.crowned, "ya había batido el récord: la corona sale desde el principio")
	assert_eq(_game().hud_view.score_crown.modulate.a, 1.0)
	assert_eq(_game().hud_view.score_value.text, "800", "la puntuación guardada se pone de golpe")
	_close()


func test_continuar_una_partida_sin_record_no_muestra_la_corona() -> void:
	_save_profile(5000, 0, false)
	await _play()
	_game().state.score.score = 800
	_game().exit_button.pressed.emit()
	await tree.process_frame
	_reopen_app()
	await _open_keeping_state()
	_menu().continue_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_eq(_game().state.score.score, 800)
	assert_false(_game().hud_view.crowned, "por debajo del récord: sin corona")
	_close()


func test_reabrir_con_madera_desbloqueada_y_seleccionada() -> void:
	await _open()
	StyleManager.rotation.unlock("wood")
	StyleManager.select_start("wood")
	_reopen_app()
	await _open_keeping_state()
	assert_true(StyleManager.is_unlocked("wood"))
	assert_eq(StyleManager.selected_start.id, "wood")
	assert_true(_menu().swatches()[3].is_selected(), "Madera seleccionada en el menú")
	assert_false(_menu().swatches()[3].is_locked())
	_close()


# --- Continuar -------------------------------------------------------------------

func test_sin_partida_guardada_no_hay_continuar() -> void:
	await _open()
	assert_false(_menu().continue_button.visible)
	_close()


func test_reanudar_tras_cerrar_la_app() -> void:
	await _play()
	StyleManager.rotation.unlock("jelly")
	StyleManager.set_current_by_id("jelly")
	var state: GameState = _game().state
	state.place_from_tray(0, Vector2i(2, 2))
	state.place_from_tray(1, Vector2i(5, 5))
	var board: Array = state.board.cells.duplicate()
	var tray: Array = state.tray.duplicate()
	var score: Dictionary = state.score.to_dict()
	# El sistema avisa del cierre: es lo último que se guarda.
	SaveService.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)

	_reopen_app()
	await _open_keeping_state()
	assert_true(_menu().continue_button.visible, "aparece Continuar")
	_menu().continue_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_true(_main.current_screen is GameController)
	assert_eq(_game().state.board.cells, board)
	assert_eq(_game().state.tray, tray)
	assert_eq(_game().state.score.to_dict(), score)
	assert_eq(StyleManager.current.id, "jelly", "el estilo es el que tenía la partida")
	assert_false(_game().game_over_layer.visible)
	assert_true(_game().tray_view.enabled)
	_close()


func test_salir_al_menu_y_continuar_vuelve_a_la_misma_partida() -> void:
	await _play()
	_game().state.place_from_tray(0, Vector2i(2, 2))
	var board: Array = _game().state.board.cells.duplicate()
	var tray: Array = _game().state.tray.duplicate()
	var score: int = _game().state.score.score
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	assert_true(_menu().continue_button.visible)
	_menu().continue_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_eq(_game().state.board.cells, board)
	assert_eq(_game().state.tray, tray)
	assert_eq(_game().state.score.score, score)
	assert_eq(_game().state.score.best, score, "el récord sigue ahí")
	_close()


# --- Jugar descarta la guardada ---------------------------------------------------

func test_jugar_con_partida_guardada_empieza_de_cero_y_descarta_la_anterior() -> void:
	await _play()
	_game().state.place_from_tray(0, Vector2i(2, 2))
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	assert_true(_menu().continue_button.visible)

	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_true(_game().state.board.is_empty(), "partida nueva")
	assert_eq(_game().state.score.score, 0)
	assert_false(FileAccess.file_exists(SaveService.game_path()), "la anterior se ha descartado")

	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	# Lo único guardado ahora es la partida nueva (vacía), no la anterior.
	var saved := GameState.new()
	assert_true(SaveService.load_game(saved))
	assert_true(saved.board.is_empty(), "la partida anterior ya no se puede continuar")
	_close()


# --- Modo con giro ------------------------------------------------------------------

func test_partida_con_giro_usa_y_actualiza_solo_su_record() -> void:
	_save_profile(2000, 500, true)
	await _play()
	assert_true(_game().state.rotation_enabled, "el interruptor activado da una partida con giro")
	assert_eq(_game().state.score.best, 500, "récord del modo con giro")
	assert_eq(_game().hud_view.best_value.text, "500", "el marcador muestra el récord con giro")
	_game().state.score.score = 899
	_end_game()   # +1 punto: 900
	assert_true(_game().game_over_layer.visible)
	assert_eq(_game().final_best_label.text, "900")
	assert_true(_game().new_best_label.visible, "¡Nuevo récord! en el modo con giro")
	assert_eq(SaveService.bests["rotation"], 900, "sube el récord con giro")
	assert_eq(SaveService.bests["classic"], 2000, "el récord clásico no cambia")
	_close()


func test_partida_clasica_usa_el_record_clasico() -> void:
	_save_profile(2000, 500, false)
	await _play()
	assert_false(_game().state.rotation_enabled)
	assert_eq(_game().hud_view.best_value.text, "2000")
	_close()


func test_continuar_una_partida_con_giro_con_el_interruptor_apagado() -> void:
	_save_profile(2000, 500, true)
	await _play()
	_game().state.place_from_tray(0, Vector2i(2, 2))
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	SaveService.rotation_enabled = false   # el jugador apaga el interruptor
	_menu().continue_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_true(_game().state.rotation_enabled, "sigue en el modo con giro")
	assert_eq(_game().state.score.best, 500, "con el récord del modo con giro")
	assert_eq(_game().hud_view.best_value.text, "500")
	var piece_id: String = ""
	for slot in GameState.TRAY_SIZE:
		if _game().state.rotate_tray_piece(slot):
			piece_id = _game().state.tray[slot]
			break
	assert_false(piece_id.is_empty(), "tocar una pieza la gira")
	_close()


# --- Fin de partida -----------------------------------------------------------------

func test_perder_y_reabrir_no_ofrece_continuar() -> void:
	await _play()
	_game().state.place_from_tray(0, Vector2i(2, 2))
	assert_true(FileAccess.file_exists(SaveService.game_path()))
	_end_game()
	assert_true(_game().game_over_layer.visible)
	assert_false(FileAccess.file_exists(SaveService.game_path()), "se borra al terminar")
	var best: int = _game().state.score.best
	assert_true(best > 1)

	# Aunque se cierre la app tras perder (notificación incluida), no reaparece.
	SaveService.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	_reopen_app()
	await _open_keeping_state()
	assert_false(_menu().continue_button.visible)
	assert_eq(_menu().best_label.text, str(best), "el récord sí se conserva")
	_close()


func test_el_menu_tras_perder_no_muestra_continuar() -> void:
	await _play()
	_end_game()
	_game().game_over_menu_button.pressed.emit()
	await tree.process_frame
	assert_false(_menu().continue_button.visible)
	_close()


# --- Datos dañados -------------------------------------------------------------------

func test_partida_corrupta_abre_el_menu_sin_continuar_y_conserva_todo() -> void:
	SaveService.write_json(SaveService.profile_path(), {
		"version": 1, "best": 2400, "unlocked": ["neon", "wood"], "selected_start": "wood"})
	_write_raw(SaveService.game_path(), "{{ esto no es json")
	await _open_keeping_state()
	assert_true(_main.current_screen is MenuController, "la app abre el menú")
	assert_false(_menu().continue_button.visible)
	assert_eq(_menu().best_label.text, "2400")
	assert_true(StyleManager.is_unlocked("wood"))
	assert_eq(StyleManager.selected_start.id, "wood")
	_close()


func test_partida_con_contenido_invalido_tampoco_se_ofrece() -> void:
	# JSON bien formado pero con una pieza que no existe.
	var data: Dictionary = GameState.new().to_dict()
	data["tray"] = ["dot", "no_existe", ""]
	data["style"] = "neon"
	SaveService.write_json(SaveService.game_path(), data)
	await _open_keeping_state()
	assert_false(_menu().continue_button.visible)
	_close()


func test_si_la_partida_falla_al_continuar_se_empieza_una_nueva() -> void:
	# La partida era válida al arrancar pero se estropea antes de pulsar Continuar.
	await _play()
	_game().state.place_from_tray(0, Vector2i(2, 2))
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	_write_raw(SaveService.game_path(), "roto")
	_menu().continue_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_true(_main.current_screen is GameController, "la app no se rompe")
	assert_true(_game().state.board.is_empty(), "partida nueva")
	_close()


func test_perfil_corrupto_abre_con_record_0_y_solo_neon() -> void:
	_write_raw(SaveService.profile_path(), "[[[")
	await _open_keeping_state()
	assert_eq(_menu().best_label.text, "0")
	assert_true(StyleManager.is_unlocked("neon"))
	for id in ["pastel", "pixel", "wood", "jelly"]:
		assert_false(StyleManager.is_unlocked(id), id)
	assert_eq(StyleManager.selected_start.id, "neon")
	_close()


func test_perfil_corrupto_no_afecta_a_la_partida_guardada() -> void:
	await _play()
	_game().state.place_from_tray(0, Vector2i(2, 2))
	var board: Array = _game().state.board.cells.duplicate()
	SaveService.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	_write_raw(SaveService.profile_path(), "basura")
	_reopen_app()
	await _open_keeping_state()
	assert_eq(_menu().best_label.text, "0")
	assert_true(_menu().continue_button.visible, "la partida sigue disponible")
	_menu().continue_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_eq(_game().state.board.cells, board)
	_close()


# --- Ayudas -------------------------------------------------------------------------

func _write_raw(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


## Abre main.tscn partiendo de cero (estilos reiniciados).
func _open() -> void:
	StyleManager.reset()
	await _open_keeping_state()


## Abre main.tscn sin reiniciar nada: lo que haya en SaveService se carga como
## al arrancar la app de verdad.
func _open_keeping_state() -> void:
	_holder = Control.new()
	_holder.size = Vector2(720, 1280)
	tree.root.add_child(_holder)
	_main = load(MAIN_SCENE).instantiate()
	_holder.add_child(_main)
	await tree.process_frame
	await tree.process_frame


func _play() -> void:
	await _open()
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame


## Simula cerrar la app: se libera la pantalla y se pierde todo lo que había en
## memoria (StyleManager, los récords y el interruptor de SaveService), pero no lo escrito en disco.
func _reopen_app() -> void:
	_close()
	StyleManager.reset()
	SaveService.bests["classic"] = 0
	SaveService.bests["rotation"] = 0
	SaveService.rotation_enabled = false


func _close() -> void:
	tree.paused = false
	_holder.free()


func _menu() -> MenuController:
	return _main.current_screen as MenuController


func _game() -> GameController:
	return _main.current_screen as GameController


## Deja la partida terminada con 1 punto.
func _end_game() -> void:
	var board: BoardModel = _game().state.board
	board.cells.fill(PieceCatalog.Family.SQUARE)
	for i in 8:
		board.set_cell(i, i, BoardModel.EMPTY)
	board.set_cell(1, 0, BoardModel.EMPTY)
	board.set_cell(0, 1, BoardModel.EMPTY)
	_game().state.tray.assign(["dot", "square3", ""])
	_game().state.place_from_tray(0, Vector2i(0, 0))


## Escribe en disco un perfil con estos récords e interruptor (solo Neón), como
## si la app se hubiera cerrado así. main.tscn lo leerá al abrirse.
func _save_profile(best: int, best_rotation: int, rotation_enabled: bool) -> void:
	StyleManager.reset()
	SaveService.bests["classic"] = best
	SaveService.bests["rotation"] = best_rotation
	SaveService.rotation_enabled = rotation_enabled
	SaveService.save_profile()


# --- Modo fantasía (change 11) ----------------------------------------------------

func test_continuar_una_partida_de_fantasia_con_el_interruptor_apagado() -> void:
	StyleManager.reset()
	SaveService.fantasy_enabled = true
	SaveService.save_profile()
	await _play()
	assert_true(_game().state.fantasy_enabled)
	_game().state.fantasy.add_creature(_game().state.board, Vector2i(6, 6), FantasyState.GOLEM)
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	SaveService.fantasy_enabled = false   # el jugador apaga el interruptor
	_menu().continue_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_true(_game().state.fantasy_enabled, "sigue siendo de fantasía")
	assert_true(_game().state.fantasy.has_creature(Vector2i(6, 6)), "con su Golem")
	_close()


func test_partida_de_fantasia_con_giro_solo_actualiza_su_record() -> void:
	StyleManager.reset()
	SaveService.bests = {"classic": 2000, "rotation": 500, "fantasy": 3000, "fantasy_rotation": 1000}
	SaveService.rotation_enabled = true
	SaveService.fantasy_enabled = true
	SaveService.save_profile()
	await _play()
	assert_eq(_game().hud_view.best_value.text, "1000", "el marcador muestra el récord de fantasía con giro")
	var state: GameState = _game().state
	state.fantasy.spell = ""
	state.fantasy.turns_to_spawn = 100
	state.score.score = 1499
	_end_game()   # +1 punto: 1500
	assert_true(_game().game_over_layer.visible)
	assert_eq(SaveService.bests, {"classic": 2000, "rotation": 500, "fantasy": 3000, "fantasy_rotation": 1500})
	_close()
