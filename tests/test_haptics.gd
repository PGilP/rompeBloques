## Tests de la vibración al eliminar líneas (spec placement-feedback).
## Nunca se vibra de verdad: a Haptics.vibrate_fn se le inyecta un contador.
## Las pruebas sobre game.tscn simulan toques reales, igual que test_gameplay_ui.gd.
extends "res://tests/base_test_case.gd"

const GAME_SCENE: String = "res://scenes/game.tscn"

var _holder: Control
var _main: GameController
var _count: int = 0


# --- Haptics en solitario -------------------------------------------------

func test_duracion_corta() -> void:
	assert_true(Haptics.DURATION_MS <= 100, "como máximo 0,1 s")
	assert_true(Haptics.DURATION_MS > 0)


func test_cada_llamada_pide_una_vibracion() -> void:
	var haptics := Haptics.new()
	haptics.vibrate_fn = _count_vibration
	var rows: Array[int] = [1, 2]
	var cols: Array[int] = [3]
	haptics.on_lines_cleared(rows, cols)
	assert_eq(_count, 1, "varias líneas = una vibración")
	haptics.on_lines_cleared([4] as Array[int], [] as Array[int])
	assert_eq(_count, 2, "una línea = una vibración")


func test_vibracion_real_en_pc_no_da_errores() -> void:
	# En PC Input.vibrate_handheld no hace nada: no debe fallar.
	Haptics.new().on_lines_cleared([0] as Array[int], [] as Array[int])
	assert_true(true)


func test_en_pc_no_se_usa_la_ruta_de_android() -> void:
	var haptics := Haptics.new()
	assert_false(OS.has_feature("android"), "los tests corren en PC")
	assert_false(haptics._vibrate_android(), "en PC se usa el respaldo")
	haptics._vibrate_device()  # respaldo Input.vibrate_handheld: sin errores
	assert_true(haptics._vibrator == null and haptics._effect == null, "nada se resolvió")
	assert_false(haptics._android_ready, "ni siquiera se intentó resolver")


# --- Sobre la pantalla de juego --------------------------------------------

func test_una_fila() -> void:
	await _open(["dot", "dot", "dot"])
	for x in 7:
		_board().set_cell(x, 4, PieceCatalog.Family.LINE)
	_board().set_cell(0, 0, PieceCatalog.Family.DOT)  # para no vaciar el tablero
	await _drag_to(0, Vector2i(7, 4))
	assert_eq(_count, 1)
	_close()


func test_dos_filas_y_una_columna_a_la_vez() -> void:
	await _open(["line2_v", "dot", "dot"])
	# Filas 1 y 2 y columna 5 completas salvo las celdas (5,1) y (5,2): una
	# pieza vertical de 2 celdas las completa las tres líneas a la vez.
	for i in 8:
		if i != 5:
			_board().set_cell(i, 1, PieceCatalog.Family.LINE)
			_board().set_cell(i, 2, PieceCatalog.Family.LINE)
		if i != 1 and i != 2:
			_board().set_cell(5, i, PieceCatalog.Family.LINE)
	_board().set_cell(0, 7, PieceCatalog.Family.DOT)  # para no vaciar el tablero
	await _drag_to(0, Vector2i(5, 1))
	assert_eq(_board().get_cell(3, 1), BoardModel.EMPTY, "se eliminaron las filas")
	assert_eq(_board().get_cell(5, 6), BoardModel.EMPTY, "se eliminó la columna")
	assert_eq(_count, 1, "las dos filas y la columna vibran una sola vez")
	_close()


func test_tablero_limpio() -> void:
	await _open(["dot", "dot", "dot"])
	for x in 7:
		_board().set_cell(x, 4, PieceCatalog.Family.LINE)
	await _drag_to(0, Vector2i(7, 4))
	assert_true(_board().is_empty(), "el tablero queda vacío")
	assert_eq(_count, 1)
	_close()


func test_sin_lineas_no_vibra() -> void:
	await _open(["dot", "dot", "dot"])
	await _drag_to(0, Vector2i(2, 2))
	assert_eq(_board().filled_count(), 1, "la pieza se colocó")
	assert_eq(_count, 0)
	_close()


func test_posicion_invalida_no_vibra() -> void:
	await _open(["line5_h", "dot", "dot"])
	await _drag_to(0, Vector2i(5, 0))  # se saldría por la derecha
	assert_true(_board().is_empty(), "no se colocó")
	assert_eq(_count, 0)
	_close()


func test_con_la_vibracion_real_los_efectos_siguen() -> void:
	# Sin inyectar nada: se usa Input.vibrate_handheld, que en PC no hace nada.
	await _open(["dot", "dot", "dot"], false)
	for x in 7:
		_board().set_cell(x, 4, PieceCatalog.Family.LINE)
	_board().set_cell(0, 0, PieceCatalog.Family.DOT)
	await _drag_to(0, Vector2i(7, 4))
	var effects: Node = _main.get_node("EffectsLayer")
	var cleared: Array = effects.get_children().filter(
			func(node: Node) -> bool: return node is ClearedCell and not node.is_queued_for_deletion())
	assert_eq(cleared.size(), 8, "la animación de eliminación sigue")
	var texts: Array = effects.get_children().filter(
			func(node: Node) -> bool: return node is FloatingText)
	assert_true(texts.size() > 0, "los textos flotantes siguen")
	_close()


# --- Ayudas ---------------------------------------------------------------

func _count_vibration() -> void:
	_count += 1


func _open(tray: Array, inject_counter: bool = true) -> void:
	StyleManager.reset()
	_count = 0
	_holder = Control.new()
	_holder.size = Vector2(720, 1280)
	tree.root.add_child(_holder)
	_main = load(GAME_SCENE).instantiate()
	_holder.add_child(_main)
	await tree.process_frame
	await tree.process_frame
	if inject_counter:
		_main.haptics.vibrate_fn = _count_vibration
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


func _slot_center(slot: int) -> Vector2:
	return _tray_view().global_position + _tray_view().slot_rect(slot).get_center()


func _finger_for(piece: PieceShape, cell: Vector2i) -> Vector2:
	var cell_size := _board_view().cell_size()
	var piece_size := Vector2(piece.size) * cell_size
	var top_left := _board_view().global_position + Vector2(cell) * cell_size
	return top_left + Vector2(piece_size.x / 2.0, piece_size.y + TrayView.DRAG_LIFT_CELLS * cell_size)


func _drag_to(slot: int, cell: Vector2i) -> void:
	var finger := _finger_for(_state().tray_piece(slot), cell)
	await _touch(_slot_center(slot), true)
	await _drag(finger)
	await _touch(finger, false)


func _touch(at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 0
	event.position = at
	event.pressed = pressed
	tree.root.push_input(event, true)
	await tree.process_frame


func _drag(to: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = 0
	event.position = to
	tree.root.push_input(event, true)
	await tree.process_frame
