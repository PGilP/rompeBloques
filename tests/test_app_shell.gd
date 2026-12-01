## Tests de la pantalla de juego (spec app-shell): zonas en orden, tablero
## cuadrado que ocupa casi todo el ancho y todo cabiendo en pantalla.
##
## Simulamos distintas pantallas metiendo la escena dentro de un Control del
## tamaño que tendría la pantalla (en coordenadas de la resolución base).
extends "res://tests/base_test_case.gd"

const GAME_SCENE: String = "res://scenes/game.tscn"


## Ahorro de batería (change 16): la pantalla solo se redibuja cuando algo
## cambia. En headless no se pinta nada, así que se comprueba la opción; el
## ahorro en sí se mide en una ventana real (ver README, "Consumo de batería").
func test_redibuja_solo_cuando_algo_cambia() -> void:
	assert_true(ProjectSettings.get_setting("application/run/low_processor_mode", false),
		"low_processor_mode activado en project.godot")


func test_movil_9_16() -> void:
	await _check_layout(Vector2(720, 1280))


func test_movil_alargado_9_20() -> void:
	await _check_layout(Vector2(720, 1600))


func test_pantalla_ancha_3_4() -> void:
	# En pantallas más anchas el tablero se limita por la altura, así que
	# no exigimos que ocupe casi todo el ancho.
	await _check_layout(Vector2(960, 1280), false)


func test_tablero_8x8() -> void:
	var board_view_script: GDScript = preload("res://scripts/ui/board_view.gd")
	assert_eq(board_view_script.GRID_SIZE, 8)


func _check_layout(screen: Vector2, expect_full_width: bool = true) -> void:
	var holder := Control.new()
	holder.size = screen
	tree.root.add_child(holder)
	var main: Control = load(GAME_SCENE).instantiate()
	holder.add_child(main)

	# Los contenedores colocan a sus hijos en el siguiente frame.
	await tree.process_frame
	await tree.process_frame

	var top: Rect2 = (main.get_node("Margin/Layout/TopBar") as Control).get_global_rect()
	var hud: Rect2 = (main.get_node("Margin/Layout/Hud") as Control).get_global_rect()
	var board: Rect2 = (main.get_node("Margin/Layout/BoardArea/BoardView") as Control).get_global_rect()
	var tray: Rect2 = (main.get_node("Margin/Layout/TrayArea") as Control).get_global_rect()
	var label: String = "%dx%d" % [screen.x, screen.y]

	assert_almost_eq(board.size.x, board.size.y, 0.5, label + " tablero cuadrado")
	assert_true(board.size.x > 0.0, label + " tablero visible")
	assert_true(top.end.y <= hud.position.y, label + " cabecera encima de la puntuación")
	assert_true(hud.end.y <= board.position.y, label + " puntuación encima del tablero")
	assert_true(board.end.y <= tray.position.y, label + " bandeja debajo del tablero")
	assert_true(top.position.y >= 0.0 and tray.end.y <= screen.y, label + " todo cabe en vertical")
	assert_true(board.position.x >= 0.0 and board.end.x <= screen.x, label + " todo cabe en horizontal")
	if expect_full_width:
		assert_true(board.size.x >= screen.x * 0.85, label + " tablero ocupa casi todo el ancho")

	holder.free()
