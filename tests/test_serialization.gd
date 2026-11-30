## Tests de la serialización (spec persistence): convertir la partida y los
## estilos en datos y restaurarlos, y rechazar datos inválidos sin tocar nada.
## No usan disco: trabajan solo con diccionarios.
extends "res://tests/base_test_case.gd"


## Una partida a medias: piezas colocadas, puntos, racha y un hueco de bandeja usado.
func _mid_game() -> GameState:
	var state := GameState.new()
	state.new_game()
	state.board.set_cell(0, 0, PieceCatalog.Family.T)
	state.board.set_cell(5, 3, PieceCatalog.Family.SZ)
	state.board.set_cell(7, 7, PieceCatalog.Family.L)
	state.tray.assign(["t_up", "", "square2"])
	state.score.score = 345
	state.score.best = 900
	state.score.streak = 2
	state.score.misses = 1
	state.score.best_at_start = 800
	return state


func _snapshot(state: GameState) -> Dictionary:
	var data: Dictionary = state.to_dict()
	data["best"] = state.score.best
	data["is_over"] = state.is_over
	return data


# --- 1.1 Guardar y restaurar ------------------------------------------------

func test_guardar_y_restaurar_da_un_estado_identico() -> void:
	var original := _mid_game()
	# Pasa por JSON de verdad: así se comprueba también que los números que
	# vuelven como decimales (5.0) se aceptan.
	var json: String = JSON.stringify(original.to_dict())
	var parsed: Variant = JSON.parse_string(json)

	var restored := GameState.new()
	restored.score.best = 900   # el récord viene del perfil, no de la partida
	assert_true(restored.from_dict(parsed))
	assert_eq(_snapshot(restored), _snapshot(original))
	assert_eq(restored.board.cells, original.board.cells)
	assert_eq(restored.tray, original.tray)
	assert_eq(restored.score.score, 345)
	assert_eq(restored.score.streak, 2)
	assert_eq(restored.score.misses, 1)


func test_el_diccionario_solo_tiene_datos_simples() -> void:
	var data: Dictionary = _mid_game().to_dict()
	assert_eq(data["version"], GameState.SAVE_VERSION)
	assert_eq((data["board"] as Array).size(), 64)
	assert_eq(data["tray"], ["t_up", "", "square2"])
	assert_eq(data["score"], 345)


func test_restaurar_emite_las_senales_para_repintar() -> void:
	var state := GameState.new()
	var events: Array[String] = []
	state.board_changed.connect(func() -> void: events.append("board"))
	state.tray_changed.connect(func() -> void: events.append("tray"))
	state.score_changed.connect(func(_s: int, _b: int, _k: int) -> void: events.append("score"))
	assert_true(state.from_dict(_mid_game().to_dict()))
	assert_eq(events, ["board", "tray", "score"] as Array[String])


func test_score_model_guarda_y_restaura() -> void:
	var a := ScoreModel.new()
	a.score = 10
	a.streak = 3
	a.misses = 2
	a.best_at_start = 5
	var b := ScoreModel.new()
	assert_true(b.from_dict(a.to_dict()))
	assert_eq(b.to_dict(), a.to_dict())
	assert_eq(b.best, 10, "el récord nunca queda por debajo de la puntuación")


# --- 1.2 Validación ----------------------------------------------------------

func _assert_rejected(data: Dictionary, message: String) -> void:
	var state := _mid_game()
	var before: Dictionary = _snapshot(state)
	assert_false(state.from_dict(data), message)
	assert_eq(_snapshot(state), before, message + ": el estado no cambia")


func test_datos_invalidos_se_rechazan_sin_modificar_el_estado() -> void:
	var good: Dictionary = JSON.parse_string(JSON.stringify(_mid_game().to_dict()))

	var d := good.duplicate(true)
	d["version"] = 99
	_assert_rejected(d, "versión desconocida")

	d = good.duplicate(true)
	d.erase("version")
	_assert_rejected(d, "sin versión")

	d = good.duplicate(true)
	d["board"].pop_back()
	_assert_rejected(d, "63 celdas")

	d = good.duplicate(true)
	d["board"][10] = 9
	_assert_rejected(d, "celda con valor 9")

	d = good.duplicate(true)
	d["board"][10] = -1
	_assert_rejected(d, "celda negativa")

	d = good.duplicate(true)
	d["board"][10] = "x"
	_assert_rejected(d, "celda que no es número")

	d = good.duplicate(true)
	d["board"][10] = 1.5
	_assert_rejected(d, "celda decimal")

	d = good.duplicate(true)
	d["board"] = "no es una lista"
	_assert_rejected(d, "tablero que no es lista")

	d = good.duplicate(true)
	d["tray"] = ["t_up", "square2"]
	_assert_rejected(d, "bandeja de 2 huecos")

	d = good.duplicate(true)
	d["tray"] = ["t_up", "", "pieza_inventada"]
	_assert_rejected(d, "pieza inexistente")

	d = good.duplicate(true)
	d["tray"] = ["t_up", 3, ""]
	_assert_rejected(d, "hueco que no es texto")

	d = good.duplicate(true)
	d["tray"] = ["", "", ""]
	_assert_rejected(d, "bandeja totalmente vacía")

	d = good.duplicate(true)
	d["score"] = -5
	_assert_rejected(d, "puntuación negativa")

	d = good.duplicate(true)
	d["streak"] = "3"
	_assert_rejected(d, "racha como texto")

	d = good.duplicate(true)
	d.erase("misses")
	_assert_rejected(d, "faltan los fallos")

	d = good.duplicate(true)
	d["score"] = 1e30
	_assert_rejected(d, "número desorbitado")


func test_modo_con_giro_se_guarda_y_restaura() -> void:
	var original := _mid_game()
	original.rotation_enabled = true
	original.rotate_tray_piece(0)   # t_up -> t_right
	var parsed: Variant = JSON.parse_string(JSON.stringify(original.to_dict()))

	var restored := GameState.new()
	assert_true(restored.from_dict(parsed))
	assert_true(restored.rotation_enabled, "sigue en el modo con giro")
	assert_eq(restored.tray, ["t_right", "", "square2"] as Array[String], "pieza girada")


func test_modo_clasico_se_guarda_y_restaura() -> void:
	var restored := GameState.new()
	restored.rotation_enabled = true
	assert_true(restored.from_dict(_mid_game().to_dict()))
	assert_false(restored.rotation_enabled)


func test_partida_sin_modo_carga_en_el_clasico() -> void:
	var data: Dictionary = _mid_game().to_dict()
	data.erase("rotation")   # partida guardada antes del modo con giro
	var restored := GameState.new()
	restored.rotation_enabled = true
	assert_true(restored.from_dict(data))
	assert_false(restored.rotation_enabled)


func test_modo_que_no_es_booleano_se_rechaza() -> void:
	var data: Dictionary = _mid_game().to_dict()
	data["rotation"] = "sí"
	_assert_rejected(data, "modo como texto")
	data["rotation"] = 1
	_assert_rejected(data, "modo como número")


# --- Modo fantasía (change 11) -----------------------------------------------

## Partida de fantasía a medias, con un poco de todo.
func _fantasy_mid_game() -> GameState:
	var state := GameState.new()
	state.fantasy_enabled = true
	state.fantasy_seed = 123
	state.new_game()
	state.tray.assign(["t_up", "", "line3_h"])
	var f := state.fantasy
	f.add_creature(state.board, Vector2i(1, 1), FantasyState.GOLEM)
	f.creatures[Vector2i(1, 1)]["hits"] = 1   # agrietado
	f.add_creature(state.board, Vector2i(5, 2), FantasyState.CLOCK, 2)
	f.add_creature(state.board, Vector2i(6, 6), FantasyState.SLIME)
	f.add_creature(state.board, Vector2i(6, 7), FantasyState.SLIME)
	f.add_creature(state.board, Vector2i(0, 7), FantasyState.CHEST, 0, true)
	f.add_stone(state.board, Vector2i(3, 4))
	state.board.set_cell(2, 2, PieceCatalog.Family.T)
	f.runes[Vector2i(2, 2)] = FantasyState.FIRE
	f.tray_runes[2] = {"cell": Vector2i(0, 0), "type": FantasyState.CROSS}
	f.spell = FantasyState.BOMB
	f.placements = 17
	f.frost_left = 2
	f.turns_to_spawn = 3
	f.since_chest = 1
	f.slime_timer = 2
	f.pick_index(10)   # mueve el azar para que no esté en su estado inicial
	return state


func test_partida_de_fantasia_se_guarda_y_restaura() -> void:
	var original := _fantasy_mid_game()
	var parsed: Variant = JSON.parse_string(JSON.stringify(original.to_dict()))
	var restored := GameState.new()
	assert_true(restored.from_dict(parsed))
	assert_true(restored.fantasy_enabled, "sigue siendo de fantasía")
	assert_eq(restored.to_dict(), original.to_dict(), "estado idéntico")
	assert_eq(restored.fantasy.creatures[Vector2i(1, 1)]["hits"], 1, "Golem agrietado")
	assert_eq(restored.fantasy.creatures[Vector2i(5, 2)]["count"], 2, "Reloj en 2")
	assert_eq(restored.fantasy.spell, FantasyState.BOMB, "Bomba en el hueco")
	# El azar sigue igual: las próximas decisiones coinciden.
	var next_original: Array[int] = []
	var next_restored: Array[int] = []
	for i in 10:
		next_original.append(original.fantasy.pick_index(64))
		next_restored.append(restored.fantasy.pick_index(64))
	assert_eq(next_restored, next_original)


func test_partida_sin_fantasia_carga_sin_capa() -> void:
	var restored := GameState.new()
	restored.fantasy_enabled = true
	assert_true(restored.from_dict(_mid_game().to_dict()))
	assert_false(restored.fantasy_enabled)
	assert_eq(restored.fantasy, null)
	assert_false(_mid_game().to_dict().has("fantasy"), "sin fantasía no se guarda la capa")


func test_capa_de_fantasia_danada_se_rechaza() -> void:
	var good: Dictionary = JSON.parse_string(JSON.stringify(_fantasy_mid_game().to_dict()))
	var cases: Array = [
		["no es un diccionario", func(d: Dictionary) -> void: d["fantasy"] = "x"],
		["criatura desconocida", func(d: Dictionary) -> void: d["fantasy"]["creatures"][0]["type"] = "dragon"],
		["criatura fuera del tablero", func(d: Dictionary) -> void: d["fantasy"]["creatures"][0]["x"] = 9],
		["golpes de más", func(d: Dictionary) -> void: d["fantasy"]["creatures"][0]["hits"] = 2],
		["criatura en una celda vacía", func(d: Dictionary) -> void: d["board"][d["fantasy"]["creatures"][0]["y"] * 8 + d["fantasy"]["creatures"][0]["x"]] = 0],
		["runa desconocida", func(d: Dictionary) -> void: d["fantasy"]["runes"][0]["type"] = "hielo"],
		["runa fuera de su pieza", func(d: Dictionary) -> void: d["fantasy"]["tray_runes"][2]["y"] = 2],
		["hechizo desconocido", func(d: Dictionary) -> void: d["fantasy"]["spell"] = "meteoro"],
		["colocaciones negativas", func(d: Dictionary) -> void: d["fantasy"]["placements"] = -1],
		["semilla que no es texto", func(d: Dictionary) -> void: d["fantasy"]["seed"] = 5],
	]
	for case in cases:
		var d: Dictionary = good.duplicate(true)
		case[1].call(d)
		_assert_rejected(d, case[0])


func test_un_diccionario_vacio_se_rechaza() -> void:
	_assert_rejected({}, "vacío")


func test_un_dato_valido_sigue_aceptandose_tras_los_rechazos() -> void:
	var state := GameState.new()
	assert_false(state.from_dict({"version": 1}))
	assert_true(state.from_dict(_mid_game().to_dict()))


# --- 1.3 StyleManager --------------------------------------------------------

func test_estilos_guardan_y_restauran() -> void:
	StyleManager.reset()
	StyleManager.rotation.unlock("wood")
	StyleManager.rotation.unlock("jelly")
	StyleManager.select_start("wood")
	StyleManager.set_current_by_id("jelly")
	var data: Dictionary = JSON.parse_string(JSON.stringify(StyleManager.to_dict()))

	StyleManager.reset()
	assert_true(StyleManager.from_dict(data))
	assert_true(StyleManager.is_unlocked("wood"))
	assert_true(StyleManager.is_unlocked("jelly"))
	assert_false(StyleManager.is_unlocked("pixel"))
	assert_eq(StyleManager.selected_start.id, "wood")
	assert_eq(StyleManager.current.id, "jelly")
	StyleManager.reset()


func test_estilo_inexistente_se_rechaza() -> void:
	StyleManager.reset()
	var before: Dictionary = StyleManager.to_dict()
	assert_false(StyleManager.from_dict({"unlocked": ["neon", "fantasma"], "selected_start": "neon"}))
	assert_false(StyleManager.from_dict({"unlocked": ["neon"], "selected_start": "fantasma"}))
	assert_false(StyleManager.from_dict({"unlocked": ["neon"], "selected_start": "neon", "current": "fantasma"}))
	assert_eq(StyleManager.to_dict(), before, "no cambia nada")
	assert_false(StyleManager.set_current_by_id("fantasma"))
	StyleManager.reset()


func test_estilo_elegido_debe_estar_desbloqueado() -> void:
	StyleManager.reset()
	assert_false(StyleManager.from_dict({"unlocked": ["neon"], "selected_start": "wood"}))
	assert_false(StyleManager.from_dict({"unlocked": [], "selected_start": "neon"}))
	assert_false(StyleManager.from_dict({"unlocked": "neon", "selected_start": "neon"}))
	assert_false(StyleManager.from_dict({"unlocked": [4], "selected_start": "neon"}))
	assert_eq(StyleManager.selected_start.id, "neon")
	assert_false(StyleManager.is_unlocked("wood"))
	StyleManager.reset()
