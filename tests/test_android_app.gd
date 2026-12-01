## Tests del comportamiento Android (spec android-app): botón atrás en las
## cuatro pantallas, zona segura y configuración del proyecto. No hace falta un
## móvil: handle_back() es lo que main.gd llama al recibir el aviso de atrás, y
## la zona segura se calcula con una función pura.
extends "res://tests/base_test_case.gd"

const MAIN_SCENE: String = "res://scenes/main.tscn"

var _holder: Control
var _main: Main


# --- Configuración -----------------------------------------------------------

func test_atras_no_cierra_la_app_automaticamente() -> void:
	assert_false(ProjectSettings.get_setting("application/config/quit_on_go_back"),
			"quit_on_go_back desactivado")


func test_orientacion_vertical() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/handheld/orientation"), 1)


func test_preset_android() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load("res://export_presets.cfg"), OK)
	var found: bool = false
	for section in cfg.get_sections():
		if cfg.get_value(section, "platform", "") == "Android":
			found = true
			var options: String = section + ".options"
			assert_eq(cfg.get_value(options, "package/name"), "RompeBloques")
			assert_true(cfg.get_value(options, "screen/immersive_mode"), "modo inmersivo")
			assert_true(FileAccess.file_exists(cfg.get_value(options, "launcher_icons/main_192x192")))
	assert_true(found, "existe el preset Android")


## Sin el permiso VIBRATE en el manifiesto, Android ignora la vibración sin dar
## ningún error: este test avisa si al reexportar se pierde.
func test_preset_android_tiene_el_permiso_de_vibracion() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load("res://export_presets.cfg"), OK)
	var found: bool = false
	for section in cfg.get_sections():
		if cfg.get_value(section, "platform", "") == "Android":
			found = true
			assert_true(cfg.get_value(section + ".options", "permissions/vibrate", false),
					"permissions/vibrate=true")
	assert_true(found, "existe el preset Android")


# --- Botón atrás -------------------------------------------------------------

func test_atras_en_el_menu_no_lo_gestiona() -> void:
	await _open()
	assert_true(_main.current_screen is MenuController)
	# false = main.gd cerraría la app.
	assert_false(_main.handle_back(), "el menú no gestiona atrás")
	assert_true(_main.current_screen is MenuController, "sigue en el menú")
	_close()


func test_atras_con_la_leyenda_abierta_la_cierra() -> void:
	await _open()
	var menu: MenuController = _main.current_screen
	menu.legend.open()
	assert_true(_main.handle_back(), "en el menú, atrás cierra la leyenda")
	assert_false(menu.legend.visible)
	assert_true(_main.current_screen is MenuController, "la app no se cierra")
	_main.show_game(false)
	await tree.process_frame
	await tree.process_frame
	var game: GameController = _main.current_screen
	game.pause_game()
	game.legend.open()
	assert_true(_main.handle_back())
	assert_false(game.legend.visible, "en la pausa, atrás cierra la leyenda")
	assert_true(game.pause_layer.visible, "la pausa sigue abierta")
	game.resume_game()
	_close()


func test_atras_en_partida_abre_la_pausa() -> void:
	await _open_game()
	var game: GameController = _main.current_screen
	assert_true(_main.handle_back(), "la partida lo gestiona")
	assert_true(game.pause_layer.visible, "pausa abierta")
	assert_true(tree.paused, "el juego está parado")
	assert_true(_main.current_screen is GameController, "la app no se cierra ni cambia de pantalla")
	_close()


func test_atras_en_pausa_la_cierra() -> void:
	await _open_game()
	var game: GameController = _main.current_screen
	game.pause_game()
	assert_true(_main.handle_back())
	assert_false(game.pause_layer.visible, "pausa cerrada")
	assert_false(tree.paused, "la partida sigue")
	_close()


func test_atras_en_fin_de_partida_lleva_al_menu() -> void:
	await _open_game()
	var game: GameController = _main.current_screen
	game.state.game_over.emit(10, 10, false)
	assert_true(game.game_over_layer.visible, "fin de partida visible")
	assert_true(_main.handle_back())
	await tree.process_frame
	assert_true(_main.current_screen is MenuController, "vuelve al menú")
	_close()


# --- Zona segura -------------------------------------------------------------

func test_zona_segura_con_notch() -> void:
	# Pantalla de 1080x2400 con 100 px de notch arriba y 50 abajo; el viewport
	# de diseño mide 720x1600 (factor 2/3).
	var m: Vector4 = SafeArea.compute_margins(Rect2i(0, 100, 1080, 2250), Vector2i(1080, 2400),
			Vector2(720, 1600))
	assert_almost_eq(m.x, 0.0, 0.01, "izquierda")
	assert_almost_eq(m.y, 100.0 * 2.0 / 3.0, 0.01, "arriba convertido a px de diseño")
	assert_almost_eq(m.z, 0.0, 0.01, "derecha")
	assert_almost_eq(m.w, 50.0 * 2.0 / 3.0, 0.01, "abajo")


func test_zona_segura_esquinas_laterales() -> void:
	var m: Vector4 = SafeArea.compute_margins(Rect2i(30, 90, 1020, 2280), Vector2i(1080, 2400),
			Vector2(720, 1600))
	assert_almost_eq(m.x, 20.0, 0.01)
	assert_almost_eq(m.z, 20.0, 0.01)


func test_zona_segura_minimo_16_arriba() -> void:
	# Sin muesca (zona segura = pantalla entera) arriba se aplica igualmente el mínimo.
	var m: Vector4 = SafeArea.compute_margins(Rect2i(0, 0, 1080, 2400), Vector2i(1080, 2400),
			Vector2(720, 1600))
	assert_eq(m.y, 16.0, "mínimo de 16 px")
	# Una muesca pequeña (3 px reales = 2 de diseño) tampoco baja de 16.
	m = SafeArea.compute_margins(Rect2i(0, 3, 1080, 2397), Vector2i(1080, 2400), Vector2(720, 1600))
	assert_eq(m.y, 16.0)


func test_zona_segura_vacia_o_invalida() -> void:
	# En PC/web puede venir vacía: no se inventan márgenes salvo el mínimo.
	var m: Vector4 = SafeArea.compute_margins(Rect2i(), Vector2i(1080, 2400), Vector2(720, 1600))
	assert_eq(m, Vector4(0.0, 16.0, 0.0, 0.0))
	m = SafeArea.compute_margins(Rect2i(0, 0, 10, 10), Vector2i.ZERO, Vector2(720, 1600))
	assert_eq(m, Vector4(0.0, 16.0, 0.0, 0.0))


func test_la_partida_baja_el_marcador_con_un_notch_simulado() -> void:
	await _open_game()
	var game: GameController = _main.current_screen
	await tree.process_frame
	var top: Control = game.get_node("Margin/Layout/TopBar")
	var before: float = top.get_global_rect().position.y
	# Notch de 120 px de diseño arriba.
	game.apply_safe_insets(Vector4(0.0, 120.0, 0.0, 0.0))
	await tree.process_frame
	await tree.process_frame
	var after: float = top.get_global_rect().position.y
	assert_true(after >= 120.0, "la cabecera queda por debajo del notch")
	assert_true(after > before, "la cabecera baja")
	var pause: Rect2 = game.pause_button.get_global_rect()
	assert_true(pause.position.y >= 120.0, "la pausa queda por debajo del notch")
	# Un toque en el centro de la pausa la abre.
	var touch := InputEventMouseButton.new()
	touch.button_index = MOUSE_BUTTON_LEFT
	touch.position = pause.get_center()
	touch.global_position = pause.get_center()
	touch.pressed = true
	tree.root.push_input(touch, true)
	var release: InputEventMouseButton = touch.duplicate()
	release.pressed = false
	tree.root.push_input(release, true)
	await tree.process_frame
	await tree.process_frame
	assert_true(game.pause_layer.visible, "la pausa se puede tocar")
	_close()


func test_el_menu_aparta_el_contenido_del_notch() -> void:
	await _open()
	var menu: MenuController = _main.current_screen
	menu.apply_safe_insets(Vector4(10.0, 120.0, 10.0, 40.0))
	assert_eq((menu.get_node("Center") as Control).offset_top, 120.0)
	assert_eq((menu.get_node("Center") as Control).offset_bottom, -40.0)
	_close()


# --- Utilidades --------------------------------------------------------------

func _open() -> void:
	_holder = Control.new()
	_holder.size = Vector2(720, 1280)
	tree.root.add_child(_holder)
	_main = load(MAIN_SCENE).instantiate()
	_holder.add_child(_main)
	await tree.process_frame
	await tree.process_frame


func _open_game() -> void:
	await _open()
	_main.show_game(false)
	await tree.process_frame
	await tree.process_frame


func _close() -> void:
	tree.paused = false
	_holder.free()
