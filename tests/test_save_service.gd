## Tests de SaveService (spec persistence): escritura segura, perfil, partida
## guardada, datos dañados y autoguardado.
##
## El ejecutor (run_tests.gd) ya apunta SaveService a una carpeta temporal y la
## vacía antes de cada test, así que aquí nunca se toca el perfil real.
extends "res://tests/base_test_case.gd"


func _write_raw(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


## Partida a medias con un hueco de bandeja ya usado.
func _mid_game() -> GameState:
	var state := GameState.new()
	state.new_game()
	state.board.set_cell(1, 1, PieceCatalog.Family.SQUARE)
	state.board.set_cell(2, 1, PieceCatalog.Family.SQUARE)
	state.tray.assign(["l5_a", "", "dot"])
	state.score.score = 120
	state.score.best = 500
	state.score.streak = 1
	state.score.misses = 2
	return state


func test_los_tests_no_usan_la_carpeta_real() -> void:
	assert_true(SaveService.base_dir != "user://", "carpeta de pruebas: %s" % SaveService.base_dir)
	assert_true(SaveService.base_dir.contains("_tests"))


# --- 2.1 Escritura y lectura segura ------------------------------------------

func test_escribe_lee_y_obtiene_los_mismos_datos() -> void:
	var data: Dictionary = {"a": 1, "lista": [1, 2, 3], "texto": "hola ñ"}
	var path: String = SaveService.base_dir.path_join("prueba.json")
	assert_true(SaveService.write_json(path, data))
	var read: Variant = SaveService.read_json(path)
	assert_true(read is Dictionary)
	assert_eq(read["texto"], "hola ñ")
	assert_eq((read["lista"] as Array).size(), 3)
	assert_eq(int(read["a"]), 1)


func test_escritura_segura_no_deja_tmp_y_sobrescribe() -> void:
	var path: String = SaveService.base_dir.path_join("prueba.json")
	assert_true(SaveService.write_json(path, {"v": 1}))
	assert_true(SaveService.write_json(path, {"v": 2}))
	assert_eq(int(SaveService.read_json(path)["v"]), 2)
	assert_false(FileAccess.file_exists(path + ".tmp"), "el .tmp se renombra, no se queda")


func test_si_solo_queda_el_tmp_se_recupera() -> void:
	# Simula que la app murió justo entre borrar el archivo viejo y renombrar
	# el .tmp: solo queda el .tmp, completo. Al leer se debe recuperar.
	var path: String = SaveService.base_dir.path_join("prueba.json")
	SaveService.write_json(path, {"v": 1})
	DirAccess.remove_absolute(path)
	_write_raw(path + ".tmp", "{\"v\": 2}")
	var read: Variant = SaveService.read_json(path)
	assert_true(read is Dictionary)
	assert_eq(int(read["v"]), 2)
	assert_true(FileAccess.file_exists(path), "el .tmp pasa a ser el archivo definitivo")
	assert_false(FileAccess.file_exists(path + ".tmp"))


func test_un_tmp_a_medias_no_estropea_el_archivo_bueno() -> void:
	# Simula que la app murió a mitad de escritura: queda un .tmp roto junto al
	# archivo anterior, que sigue siendo legible.
	var path: String = SaveService.base_dir.path_join("prueba.json")
	SaveService.write_json(path, {"v": 1})
	_write_raw(path + ".tmp", "{\"v\": 2, ")
	assert_eq(int(SaveService.read_json(path)["v"]), 1)


func test_leer_archivos_inexistentes_o_danados_da_null() -> void:
	var dir: String = SaveService.base_dir
	assert_eq(SaveService.read_json(dir.path_join("no_existe.json")), null)
	_write_raw(dir.path_join("basura.json"), "esto {no} es json")
	assert_eq(SaveService.read_json(dir.path_join("basura.json")), null)
	_write_raw(dir.path_join("lista.json"), "[1, 2, 3]")
	assert_eq(SaveService.read_json(dir.path_join("lista.json")), null, "JSON válido pero no es un objeto")
	_write_raw(dir.path_join("vacio.json"), "")
	assert_eq(SaveService.read_json(dir.path_join("vacio.json")), null)


# --- Perfil -------------------------------------------------------------------

func test_perfil_se_guarda_y_se_restaura() -> void:
	StyleManager.reset()
	StyleManager.rotation.unlock("wood")
	StyleManager.select_start("wood")
	SaveService.bests["classic"] = 2400
	assert_true(SaveService.save_profile())

	# "Reabrir la app": todo vuelve al estado inicial y se carga del disco.
	StyleManager.reset()
	SaveService.bests["classic"] = 0
	assert_true(SaveService.load_profile())
	assert_eq(SaveService.bests["classic"], 2400)
	assert_true(StyleManager.is_unlocked("wood"))
	assert_eq(StyleManager.selected_start.id, "wood")
	StyleManager.reset()


func test_el_perfil_se_guarda_solo_al_cambiar_estilos_o_record() -> void:
	StyleManager.reset()
	assert_false(FileAccess.file_exists(SaveService.profile_path()))
	StyleManager.advance_style()   # desbloquea un estilo
	assert_true(FileAccess.file_exists(SaveService.profile_path()), "desbloqueo guardado")
	var unlocked: String = StyleManager.current.id
	assert_true(unlocked in SaveService.read_json(SaveService.profile_path())["unlocked"])

	SaveService.update_best(777)
	assert_eq(int(SaveService.read_json(SaveService.profile_path())["bests"]["classic"]), 777)
	SaveService.update_best(100)
	assert_eq(SaveService.bests["classic"], 777, "un récord menor no lo sustituye")

	StyleManager.rotation.unlock("jelly")
	StyleManager.select_start("jelly")
	assert_eq(SaveService.read_json(SaveService.profile_path())["selected_start"], "jelly")
	StyleManager.reset()


func test_perfil_danado_da_record_0_y_solo_neon() -> void:
	StyleManager.reset()
	_write_raw(SaveService.profile_path(), "{ roto")
	assert_false(SaveService.load_profile())
	assert_eq(SaveService.bests["classic"], 0)
	assert_true(StyleManager.is_unlocked("neon"))
	assert_false(StyleManager.is_unlocked("wood"))


func test_perfil_con_estilos_invalidos_no_se_aplica_a_medias() -> void:
	StyleManager.reset()
	SaveService.write_json(SaveService.profile_path(), {
		"version": 1, "best": 5000, "unlocked": ["neon", "fantasma"], "selected_start": "neon"})
	assert_false(SaveService.load_profile())
	assert_eq(SaveService.bests["classic"], 0, "el récord tampoco se aplica")
	SaveService.write_json(SaveService.profile_path(), {
		"version": 1, "best": -3, "unlocked": ["neon"], "selected_start": "neon"})
	assert_false(SaveService.load_profile())
	SaveService.write_json(SaveService.profile_path(), {
		"version": 2, "best": 3, "unlocked": ["neon"], "selected_start": "neon"})
	assert_false(SaveService.load_profile(), "versión desconocida")


# --- Récords por combinación de modos (change 11) ------------------------------

func test_perfil_anterior_al_modo_fantasia() -> void:
	# El perfil del HONOR antes del modo fantasía: récords sueltos.
	StyleManager.reset()
	SaveService.write_json(SaveService.profile_path(), {"version": 1, "best": 46343,
		"best_rotation": 41393, "rotation_enabled": true, "unlocked": ["neon", "pastel", "wood"],
		"selected_start": "wood"})
	assert_true(SaveService.load_profile())
	assert_eq(SaveService.best_for(false, false), 46343, "clásico")
	assert_eq(SaveService.best_for(true, false), 41393, "con giro")
	assert_eq(SaveService.best_for(false, true), 0, "fantasía")
	assert_eq(SaveService.best_for(true, true), 0, "fantasía con giro")
	# Al volver a guardar, el perfil queda en el formato nuevo.
	assert_true(SaveService.save_profile())
	var saved: Dictionary = SaveService.read_json(SaveService.profile_path())
	assert_false(saved.has("best"), "ya no se escribe el campo suelto")
	assert_eq(int(saved["bests"]["rotation"]), 41393)
	StyleManager.reset()


func test_los_cuatro_records_se_guardan_y_restauran() -> void:
	StyleManager.reset()
	SaveService.bests = {"classic": 100, "rotation": 200, "fantasy": 300, "fantasy_rotation": 400}
	assert_true(SaveService.save_profile())
	SaveService.bests = SaveService._empty_bests()
	assert_true(SaveService.load_profile())
	assert_eq(SaveService.bests, {"classic": 100, "rotation": 200, "fantasy": 300, "fantasy_rotation": 400})
	StyleManager.reset()


func test_update_best_solo_toca_su_combinacion() -> void:
	StyleManager.reset()
	SaveService.update_best(500, false, true)
	assert_eq(SaveService.best_for(false, true), 500, "fantasía")
	assert_eq(SaveService.best_for(true, true), 0, "fantasía con giro no cambia")
	assert_eq(SaveService.best_for(false, false), 0, "clásico no cambia")
	SaveService.update_best(300, false, true)
	assert_eq(SaveService.best_for(false, true), 500, "uno menor no lo sustituye")
	SaveService.update_best(700, true, true)
	assert_eq(SaveService.best_for(true, true), 700)
	var saved: Dictionary = SaveService.read_json(SaveService.profile_path())
	assert_eq(int(saved["bests"]["fantasy"]), 500)
	assert_eq(int(saved["bests"]["fantasy_rotation"]), 700)


func test_records_invalidos_invalidan_el_perfil() -> void:
	for bad in [{"bests": {"classic": -1}}, {"bests": {"fantasy": "mucho"}}, {"bests": [1, 2]},
			{"best": -3}]:
		StyleManager.reset()
		var data: Dictionary = {"version": 1, "unlocked": ["neon", "wood"], "selected_start": "wood"}
		data.merge(bad, true)
		SaveService.write_json(SaveService.profile_path(), data)
		assert_false(SaveService.load_profile(), str(bad))
		assert_eq(SaveService.bests, SaveService._empty_bests(), str(bad) + ": récords a 0")
		assert_false(StyleManager.is_unlocked("wood"), str(bad) + ": solo Neón")
	StyleManager.reset()


func test_interruptor_de_fantasia_y_tarjetas_vistas_se_guardan() -> void:
	StyleManager.reset()
	SaveService.fantasy_enabled = true
	SaveService.fantasy_seen.assign(["golem", "bomb"])
	assert_true(SaveService.save_profile())
	SaveService.fantasy_enabled = false
	SaveService.fantasy_seen.clear()
	assert_true(SaveService.load_profile())
	assert_true(SaveService.fantasy_enabled)
	assert_eq(SaveService.fantasy_seen, ["golem", "bomb"] as Array[String])
	StyleManager.reset()


func test_perfil_sin_datos_de_fantasia() -> void:
	StyleManager.reset()
	SaveService.write_json(SaveService.profile_path(), {"version": 1, "best": 10,
		"unlocked": ["neon"], "selected_start": "neon"})
	assert_true(SaveService.load_profile())
	assert_false(SaveService.fantasy_enabled, "interruptor apagado")
	assert_eq(SaveService.fantasy_seen, [] as Array[String], "ninguna tarjeta vista")


func test_datos_de_fantasia_invalidos_invalidan_el_perfil() -> void:
	for bad in [{"fantasy_enabled": "sí"}, {"fantasy_enabled": 1}, {"fantasy_seen": "golem"},
			{"fantasy_seen": ["golem", 3]}]:
		StyleManager.reset()
		var data: Dictionary = {"version": 1, "bests": {"classic": 50}, "unlocked": ["neon", "wood"],
			"selected_start": "wood", "rotation_enabled": true, "fantasy_enabled": true,
			"fantasy_seen": ["golem"]}
		data.merge(bad, true)
		SaveService.write_json(SaveService.profile_path(), data)
		assert_false(SaveService.load_profile(), str(bad))
		assert_eq(SaveService.bests, SaveService._empty_bests(), str(bad) + ": récords a 0")
		assert_false(StyleManager.is_unlocked("wood"), str(bad) + ": solo Neón")
		assert_false(SaveService.rotation_enabled, str(bad) + ": giro apagado")
		assert_false(SaveService.fantasy_enabled, str(bad) + ": fantasía apagada")
		assert_eq(SaveService.fantasy_seen, [] as Array[String], str(bad) + ": ninguna tarjeta")
	StyleManager.reset()


func test_perfil_anterior_al_modo_con_giro() -> void:
	StyleManager.reset()
	SaveService.write_json(SaveService.profile_path(), {
		"version": 1, "best": 959, "unlocked": ["neon"], "selected_start": "neon"})
	assert_true(SaveService.load_profile())
	assert_eq(SaveService.best_for(false), 959, "récord del clásico")
	assert_eq(SaveService.best_for(true), 0, "récord con giro")
	assert_false(SaveService.rotation_enabled, "interruptor apagado")


func test_records_por_modo_e_interruptor_se_guardan_y_restauran() -> void:
	StyleManager.reset()
	SaveService.bests["classic"] = 2000
	SaveService.bests["rotation"] = 1200
	SaveService.rotation_enabled = true
	assert_true(SaveService.save_profile())

	SaveService.bests["classic"] = 0
	SaveService.bests["rotation"] = 0
	SaveService.rotation_enabled = false
	assert_true(SaveService.load_profile())
	assert_eq(SaveService.bests["classic"], 2000)
	assert_eq(SaveService.bests["rotation"], 1200)
	assert_true(SaveService.rotation_enabled)
	StyleManager.reset()


func test_update_best_solo_toca_el_record_de_su_modo() -> void:
	StyleManager.reset()
	SaveService.bests["classic"] = 2000
	SaveService.bests["rotation"] = 500
	SaveService.update_best(900, true)
	assert_eq(SaveService.bests["rotation"], 900, "sube el récord con giro")
	assert_eq(SaveService.bests["classic"], 2000, "el clásico no cambia")
	SaveService.update_best(800, true)
	assert_eq(SaveService.bests["rotation"], 900, "uno menor no lo sustituye")
	SaveService.update_best(2100, false)
	assert_eq(SaveService.bests["classic"], 2100)
	assert_eq(SaveService.bests["rotation"], 900)
	var saved: Dictionary = SaveService.read_json(SaveService.profile_path())
	assert_eq(int(saved["bests"]["classic"]), 2100)
	assert_eq(int(saved["bests"]["rotation"]), 900)


func test_datos_de_giro_invalidos_invalidan_el_perfil() -> void:
	for bad in [{"best_rotation": -1}, {"best_rotation": "mucho"}, {"rotation_enabled": "sí"},
			{"rotation_enabled": 1}]:
		StyleManager.reset()
		var data: Dictionary = {"version": 1, "best": 3000, "unlocked": ["neon", "wood"],
			"selected_start": "wood", "best_rotation": 40, "rotation_enabled": true}
		data.merge(bad, true)
		SaveService.write_json(SaveService.profile_path(), data)
		assert_false(SaveService.load_profile(), str(bad))
		assert_eq(SaveService.bests["classic"], 0, str(bad) + ": récord clásico a 0")
		assert_eq(SaveService.bests["rotation"], 0, str(bad) + ": récord con giro a 0")
		assert_false(SaveService.rotation_enabled, str(bad) + ": interruptor apagado")
		assert_false(StyleManager.is_unlocked("wood"), str(bad) + ": solo Neón")
	StyleManager.reset()


# --- Partida guardada ----------------------------------------------------------

func test_partida_se_guarda_y_se_restaura_con_su_estilo() -> void:
	StyleManager.reset()
	StyleManager.rotation.unlock("pixel")
	StyleManager.set_current_by_id("pixel")
	var original := _mid_game()
	assert_true(SaveService.save_game(original))
	assert_true(SaveService.has_saved_game())

	StyleManager.reset()
	var restored := GameState.new()
	restored.score.best = 500
	assert_true(SaveService.load_game(restored))
	assert_eq(restored.board.cells, original.board.cells)
	assert_eq(restored.tray, original.tray)
	assert_eq(restored.score.to_dict(), original.score.to_dict())
	assert_eq(StyleManager.current.id, "pixel", "vuelve el estilo de la partida")
	assert_eq(StyleManager.selected_start.id, "neon", "el elegido en el menú no cambia")
	StyleManager.reset()


func test_partida_terminada_no_se_guarda() -> void:
	var state := _mid_game()
	state.is_over = true
	assert_false(SaveService.save_game(state))
	assert_false(FileAccess.file_exists(SaveService.game_path()))


func test_estilo_desconocido_en_la_partida_se_rechaza() -> void:
	var data: Dictionary = _mid_game().to_dict()
	data["style"] = "fantasma"
	SaveService.write_json(SaveService.game_path(), data)
	var state := GameState.new()
	assert_false(SaveService.load_game(state))
	assert_true(state.board.is_empty(), "no se aplica nada")
	data.erase("style")
	SaveService.write_json(SaveService.game_path(), data)
	assert_false(SaveService.load_game(state), "sin estilo también se rechaza")


func test_partida_danada_se_borra_al_cargar_y_conserva_el_perfil() -> void:
	StyleManager.reset()
	SaveService.bests["classic"] = 900
	StyleManager.rotation.unlock("wood")
	StyleManager.select_start("wood")
	SaveService.save_profile()
	_write_raw(SaveService.game_path(), "{\"version\": 1, \"board\": [")

	StyleManager.reset()
	SaveService.load_all()
	assert_false(SaveService.has_saved_game())
	assert_false(FileAccess.file_exists(SaveService.game_path()), "el archivo dañado se borra")
	assert_eq(SaveService.bests["classic"], 900, "el récord se conserva")
	assert_true(StyleManager.is_unlocked("wood"))
	StyleManager.reset()


func test_partida_valida_se_detecta_al_arrancar() -> void:
	SaveService.save_game(_mid_game())
	# "Reabrir la app": se pierde lo que había en memoria y se vuelve a leer.
	SaveService.use_test_directory(SaveService.base_dir)   # vacía la carpeta...
	assert_false(SaveService.has_saved_game(), "...y sin archivo no hay partida")
	SaveService.save_game(_mid_game())
	SaveService.load_all()
	assert_true(SaveService.has_saved_game())
	assert_true(FileAccess.file_exists(SaveService.game_path()), "una partida válida no se borra")


func test_borrar_la_partida() -> void:
	SaveService.save_game(_mid_game())
	assert_true(FileAccess.file_exists(SaveService.game_path()))
	SaveService.delete_game()
	assert_false(FileAccess.file_exists(SaveService.game_path()))
	assert_false(SaveService.has_saved_game())


# --- Autoguardado ------------------------------------------------------------

func test_guarda_tras_cada_colocacion_con_la_bandeja_ya_actualizada() -> void:
	var state := GameState.new()
	state.new_game()
	SaveService.attach(state)
	assert_true(state.place_from_tray(0, Vector2i(2, 2)))
	var saved: Variant = SaveService.read_json(SaveService.game_path())
	assert_true(saved != null, "se ha guardado")
	assert_eq(saved["tray"][0], "", "el hueco usado ya está vacío en lo guardado")
	assert_true(SaveService.has_saved_game())

	var restored := GameState.new()
	assert_true(SaveService.load_game(restored))
	assert_eq(restored.board.cells, state.board.cells)
	assert_eq(restored.tray, state.tray)
	SaveService.detach()


func test_el_record_nuevo_se_guarda_en_el_perfil() -> void:
	var state := GameState.new()
	state.new_game()
	SaveService.attach(state)
	state.place_from_tray(0, Vector2i(2, 2))
	assert_true(SaveService.bests["classic"] > 0)
	assert_eq(int(SaveService.read_json(SaveService.profile_path())["bests"]["classic"]), SaveService.bests["classic"])
	SaveService.detach()


func test_segundo_plano_y_cierre_guardan_la_partida() -> void:
	var state := _mid_game()
	SaveService.attach(state)
	assert_false(FileAccess.file_exists(SaveService.game_path()))
	SaveService.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_true(FileAccess.file_exists(SaveService.game_path()), "app en segundo plano")
	SaveService.delete_game()
	SaveService.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	assert_true(FileAccess.file_exists(SaveService.game_path()), "cierre de ventana")
	var restored := GameState.new()
	assert_true(SaveService.load_game(restored))
	assert_eq(restored.board.cells, state.board.cells)
	SaveService.detach()


func test_sin_partida_en_juego_las_notificaciones_no_crean_partida() -> void:
	SaveService.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert_false(FileAccess.file_exists(SaveService.game_path()))


func test_fin_de_partida_borra_la_guardada() -> void:
	var state := GameState.new()
	state.new_game()
	SaveService.attach(state)
	state.place_from_tray(0, Vector2i(2, 2))
	assert_true(FileAccess.file_exists(SaveService.game_path()))
	# Tablero casi lleno (con huecos sueltos en la diagonal, sin líneas posibles)
	# y una bandeja a la que solo le queda una pieza que no cabe.
	state.board.cells.fill(PieceCatalog.Family.SQUARE)
	for i in 8:
		state.board.set_cell(i, i, BoardModel.EMPTY)
	state.board.set_cell(1, 0, BoardModel.EMPTY)
	state.board.set_cell(0, 1, BoardModel.EMPTY)
	state.tray.assign(["dot", "square3", ""])
	state.place_from_tray(0, Vector2i(0, 0))
	assert_true(state.is_over)
	assert_false(FileAccess.file_exists(SaveService.game_path()), "partida borrada")
	assert_false(SaveService.has_saved_game())
	SaveService.detach()
