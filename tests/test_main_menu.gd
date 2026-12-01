## Tests del menú principal, la navegación entre pantallas, la pausa y el
## cambio de estilo dentro de la partida (specs main-menu, app-shell y
## art-styles). Usan la escena real main.tscn, que es la que abre la app.
extends "res://tests/base_test_case.gd"

const MAIN_SCENE: String = "res://scenes/main.tscn"

var _holder: Control
var _main: Main


# --- Arranque y contenido del menú --------------------------------------

func test_la_app_abre_el_menu() -> void:
	await _open()
	assert_true(_main.current_screen is MenuController, "primera pantalla: menú")
	assert_eq(_main.get_child_count(), 1, "solo hay una pantalla")
	_close()


func test_el_proyecto_arranca_con_main_tscn() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), MAIN_SCENE)
	assert_true(ProjectSettings.has_setting("autoload/StyleManager"), "StyleManager es autoload")


func test_contenido_del_menu() -> void:
	await _open()
	var menu := _menu()
	var logo := menu.get_node("Center/Box/Logo") as MenuLogo
	assert_true(logo != null, "el nombre se muestra con el logo de bloques")
	assert_eq(logo.text, "RompeBloques")
	assert_eq(logo.letter_count(), "RompeBloques".length(), "una letra por bloque")
	assert_eq(logo.get_index(), 0, "el logo va arriba del todo")
	assert_eq(menu.best_label.text, "0", "el récord es solo el número")
	assert_eq((menu.get_node("%BestIcon") as IconView).icon_id, "crown", "con la corona delante")
	assert_eq(menu.play_button.text, "Jugar")
	assert_eq(menu.swatches().size(), 5, "5 estilos en el selector")
	_close()


func test_leyenda_desde_el_menu() -> void:
	# El botón "Leyenda" solo se ve con el modo fantasía (change 13).
	StyleManager.reset()
	SaveService.fantasy_enabled = true
	SaveService.save_profile()
	await _open()
	var menu := _menu()
	assert_true(menu.legend_button.visible, "con fantasía se ve el botón")
	assert_false(menu.legend.visible, "cerrada al principio")
	menu.legend_button.pressed.emit()
	assert_true(menu.legend.visible, "el botón Leyenda la abre")
	assert_eq(menu.legend.rows.size(), 14, "las 14 casillas especiales")
	for id in menu.legend.rows:
		assert_true(FantasyLegend.entry(id)[1].length() > 0, "%s tiene explicación" % id)
	menu.legend.close_button.pressed.emit()
	assert_false(menu.legend.visible, "Cerrar la oculta")
	assert_true(_main.current_screen is MenuController, "se sigue en el menú")
	_close()


func test_fondo_animado_en_el_menu() -> void:
	await _open()
	var rain := _menu().get_node("Rain") as BlockRain
	assert_true(rain != null, "hay lluvia de bloques")
	assert_eq(rain.get_index(), 1, "entre el fondo y el contenido")
	assert_eq(rain.mouse_filter, Control.MOUSE_FILTER_IGNORE, "no intercepta toques")
	assert_true(rain.is_processing(), "se anima mientras el menú está en pantalla")
	assert_eq(rain.field.drops.size(), RainField.COUNT)
	var before: Vector2 = rain.field.drops[0].position
	for i in 5:
		await tree.process_frame
	assert_true(rain.field.drops[0].position != before, "los bloques se mueven")
	_close()


func test_la_lluvia_no_corre_durante_la_partida() -> void:
	await _play()
	var rains: Array = _holder.find_children("*", "", true, false).filter(
		func(node: Node) -> bool: return node is BlockRain)
	assert_eq(rains.size(), 0, "el menú (y su lluvia) se libera al jugar")
	_close()


func test_entrada_completa_solo_al_abrir_la_app() -> void:
	await _open()
	assert_true(_menu().intro, "al abrir la app, entrada completa")
	assert_true(_menu().logo.drop[MenuLogo.LETTERS - 1] < 0.0, "la última letra aún está cayendo")
	await _play_from_menu()
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	assert_false(_menu().intro, "al volver de una partida, solo fundido")
	for i in MenuLogo.LETTERS:
		assert_eq(_menu().logo.drop[i], 0.0, "el logo no vuelve a caer")
	assert_true(_menu().modulate.a < 1.0, "el menú aparece con un fundido")
	await tree.create_timer(MenuController.RETURN_FADE + 0.1).timeout
	assert_eq(_menu().modulate.a, 1.0, "el fundido termina")
	_close()


func test_la_entrada_dura_menos_de_1s() -> void:
	assert_eq(MenuLogo.LETTERS, "RompeBloques".length())
	assert_true(MenuController.INTRO_DURATION < 1.0, "duración: %s s" % MenuController.INTRO_DURATION)
	assert_true(MenuController.CONTENT_FADE_DELAY + MenuController.CONTENT_FADE <= MenuController.INTRO_DURATION)
	await _open()
	await tree.create_timer(MenuController.INTRO_DURATION + 0.1).timeout
	var menu := _menu()
	for i in MenuLogo.LETTERS:
		assert_almost_eq(menu.logo.drop[i], 0.0, 0.01, "letra %d en su sitio" % i)
	assert_eq(menu.play_button.modulate.a, 1.0, "contenido visible")
	_close()


func test_pulsar_jugar_durante_la_entrada() -> void:
	await _open()
	var menu := _menu()
	assert_true(menu.play_button.modulate.a < 1.0, "la entrada aún no ha terminado")
	assert_false(menu.play_button.disabled)
	# Clic real sobre el centro del botón, enviado al viewport como lo haría
	# el ratón o un dedo (pulsar y soltar).
	var center: Vector2 = menu.play_button.get_global_rect().get_center()
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		event.position = center
		event.global_position = center
		tree.root.push_input(event, true)
	await tree.process_frame
	await tree.process_frame
	assert_true(_main.current_screen is GameController, "empieza la partida sin esperar a la animación")
	_close()


func test_jugar_respira_sin_mover_el_menu() -> void:
	await _open()
	var menu := _menu()
	var box: Control = menu.logo.get_parent()
	var positions: Array[Vector2] = []
	for child in box.get_children():
		positions.append((child as Control).position)
	# A los ~0,3 s del ciclo el botón ya está más grande que en reposo.
	await tree.create_timer(MenuController.BREATH_PERIOD / 4.0).timeout
	assert_true(menu.play_button.scale.x > 1.0, "el botón crece")
	assert_true(menu.play_button.scale.x <= MenuController.BREATH_SCALE + 0.001, "solo un poco")
	assert_eq(menu.play_button.pivot_offset, menu.play_button.size / 2.0, "crece desde el centro")
	for i in box.get_child_count():
		assert_eq((box.get_child(i) as Control).position, positions[i], "nada se mueve")
	_close()


func test_brillo_solo_en_el_estilo_seleccionado() -> void:
	await _open()
	StyleManager.rotation.unlock("wood")
	var swatches := _menu().swatches()
	assert_true(swatches[0].glow_active(), "Neón, seleccionado, late")
	for i in range(1, 5):
		assert_false(swatches[i].glow_active(), "estilo %d no late" % i)
	var start: float = swatches[0].glow_level()
	await tree.create_timer(StyleSwatch.GLOW_PERIOD / 4.0).timeout
	assert_true(swatches[0].glow_level() != start, "el brillo cambia con el tiempo")
	_tap(swatches[3])   # Madera
	assert_true(swatches[3].glow_active(), "el brillo pasa a Madera")
	assert_false(swatches[0].glow_active(), "Neón deja de brillar")
	_close()


func test_candado_en_los_bloqueados() -> void:
	await _open()
	var swatches := _menu().swatches()
	assert_false(swatches[0].is_locked(), "Neón desbloqueado")
	assert_true(swatches[0].is_selected(), "Neón seleccionado al principio")
	for i in range(1, 5):
		assert_true(swatches[i].is_locked(), "estilo %d bloqueado" % i)
	_close()


func test_seleccionar_desbloqueado_cambia_el_fondo() -> void:
	await _open()
	StyleManager.rotation.unlock("wood")
	var swatches := _menu().swatches()
	_tap(swatches[3])   # Madera
	assert_eq(StyleManager.selected_start.id, "wood")
	assert_eq(StyleManager.current.id, "wood", "el fondo del menú usa el estilo elegido")
	assert_true(swatches[3].is_selected())
	assert_false(swatches[0].is_selected())
	_close()


func test_tocar_un_bloqueado_no_cambia_nada() -> void:
	await _open()
	_tap(_menu().swatches()[2])   # Pixel, bloqueado
	assert_eq(StyleManager.selected_start.id, "neon")
	assert_eq(StyleManager.current.id, "neon")
	_close()


func test_el_menu_muestra_el_record() -> void:
	await _open()
	SaveService.bests["classic"] = 1234
	_main.show_menu()
	await tree.process_frame
	assert_eq(_menu().best_label.text, "1234")
	_close()


# --- Interruptor "Girar piezas" -----------------------------------------

func test_el_interruptor_arranca_como_en_el_perfil() -> void:
	StyleManager.reset()
	SaveService.bests["classic"] = 2000
	SaveService.bests["rotation"] = 700
	SaveService.rotation_enabled = true
	SaveService.save_profile()
	await _open()
	assert_true(_menu().rotation_switch.button_pressed, "activado como se dejó")
	assert_eq(_menu().best_label.text, "700", "récord del modo con giro")
	_close()


func test_el_interruptor_arranca_apagado_sin_perfil() -> void:
	await _open()
	assert_true(_menu().rotation_switch.visible)
	assert_false(_menu().rotation_switch.button_pressed)
	_close()


func test_cambiar_el_interruptor_cambia_el_record_y_lo_guarda() -> void:
	StyleManager.reset()
	SaveService.bests["classic"] = 2000
	SaveService.bests["rotation"] = 700
	SaveService.save_profile()
	await _open()
	assert_eq(_menu().best_label.text, "2000")
	_menu().rotation_switch.button_pressed = true   # emite "toggled", como al tocarlo
	assert_eq(_menu().best_label.text, "700", "récord del modo con giro")
	assert_true(SaveService.read_json(SaveService.profile_path())["rotation_enabled"], "guardado en el perfil")
	_menu().rotation_switch.button_pressed = false
	assert_eq(_menu().best_label.text, "2000", "récord del clásico")
	assert_false(SaveService.read_json(SaveService.profile_path())["rotation_enabled"])
	_close()


func test_jugar_con_el_interruptor_activado_empieza_con_giro() -> void:
	await _open()
	_menu().rotation_switch.button_pressed = true
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_true(_game().state.rotation_enabled, "partida con giro")
	_close()


func test_jugar_con_el_interruptor_apagado_empieza_en_clasico() -> void:
	await _open()
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_false(_game().state.rotation_enabled, "partida clásica")
	_close()


# --- Interruptor "Modo fantasía" (change 11) ------------------------------------

func test_el_interruptor_de_fantasia_arranca_como_en_el_perfil() -> void:
	StyleManager.reset()
	SaveService.fantasy_enabled = true
	SaveService.save_profile()
	await _open()
	assert_true(_menu().fantasy_switch.visible)
	assert_true(_menu().fantasy_switch.button_pressed)
	_close()


# --- Menú que cabe y botones principal/secundarios (change 14) -------------------

func test_jugar_principal_y_los_demas_secundarios() -> void:
	await _open()
	var menu := _menu()
	assert_false((menu.play_button as StyledButton).secondary, "Jugar es el principal")
	assert_true((menu.continue_button as StyledButton).secondary, "Continuar es secundario")
	assert_true((menu.legend_button as StyledButton).secondary, "Leyenda es secundario")
	_close()


func test_el_menu_cabe_en_9_16_con_todo_visible() -> void:
	await _check_menu_fits("")


## Pixel art tiene una letra más ancha y el título más largo es el de
## "Minimalista pastel" (change 15).
func test_el_menu_cabe_en_9_16_en_pixel_art() -> void:
	await _check_menu_fits("pixel")


## Abre el menú con todo visible (partida guardada, fantasía y un notch) y
## comprueba que todo cabe. Con "style_id", se ve con ese estilo y con
## "Minimalista pastel" como estilo elegido (el nombre más largo).
func _check_menu_fits(style_id: String) -> void:
	StyleManager.reset()
	SaveService.fantasy_enabled = true
	SaveService.save_profile()
	await _open()
	var menu := _menu()
	if not style_id.is_empty():
		StyleManager.rotation.unlock("pastel")
		StyleManager.select_start("pastel")
		StyleManager.set_current_by_id(style_id)
		assert_eq(menu.style_caption.text, "ESTILO INICIAL: MINIMALISTA PASTEL")
	# Como si hubiera partida guardada, y con un notch arriba y barra abajo.
	menu.continue_button.visible = true
	menu.apply_safe_insets(Vector4(0.0, 100.0, 0.0, 40.0))
	await tree.process_frame
	await tree.process_frame
	var center: Control = menu.get_node("Center")
	assert_eq(center.size.y, 1280.0 - 140.0, "el contenedor ocupa la zona segura")
	var area: Rect2 = center.get_global_rect()
	var box: Control = menu.get_node("Center/Box")
	for child in box.get_children():
		var item := child as Control
		if item.visible:
			assert_true(area.encloses(item.get_global_rect()), "%s cabe entero" % item.name)
	var row_y: float = menu.swatches()[0].global_position.y
	for swatch in menu.swatches():
		assert_true(area.encloses(swatch.get_global_rect()), "%s cabe entera" % swatch.style.id)
		assert_eq(swatch.global_position.y, row_y, "%s en la misma fila" % swatch.style.id)
	_close()


func test_titulo_del_selector_con_el_estilo_elegido() -> void:
	await _open()
	var menu := _menu()
	assert_eq(menu.style_caption.text, "Estilo inicial: Neón", "al abrir")
	StyleManager.rotation.unlock("wood")
	_tap(menu.swatches()[3])   # Madera
	assert_eq(menu.style_caption.text, "Estilo inicial: Madera", "tras elegir Madera")
	StyleManager.rotation.unlock("pixel")
	_tap(menu.swatches()[2])   # Pixel art: el título pasa a mayúsculas
	assert_eq(menu.style_caption.text, "ESTILO INICIAL: PIXEL ART RETRO", "en Pixel art, en mayúsculas")
	_close()


# --- Botón "Leyenda" solo con el modo fantasía (change 13) -----------------------

func test_sin_fantasia_no_se_ve_la_leyenda() -> void:
	StyleManager.reset()
	SaveService.fantasy_enabled = false
	SaveService.save_profile()
	await _open()
	assert_false(_menu().legend_button.visible, "sin fantasía el botón está oculto")
	_close()


func test_el_interruptor_muestra_y_oculta_la_leyenda() -> void:
	StyleManager.reset()
	SaveService.fantasy_enabled = false
	SaveService.save_profile()
	await _open()
	_menu().fantasy_switch.button_pressed = true
	assert_true(_menu().legend_button.visible, "al activar la fantasía aparece")
	_menu().fantasy_switch.button_pressed = false
	assert_false(_menu().legend_button.visible, "al apagarla desaparece")
	_close()


func test_los_cuatro_records_segun_los_interruptores() -> void:
	StyleManager.reset()
	SaveService.bests = {"classic": 100, "rotation": 200, "fantasy": 300, "fantasy_rotation": 400}
	SaveService.save_profile()
	await _open()
	assert_eq(_menu().best_label.text, "100", "clásico")
	_menu().fantasy_switch.button_pressed = true
	assert_eq(_menu().best_label.text, "300", "fantasía")
	_menu().rotation_switch.button_pressed = true
	assert_eq(_menu().best_label.text, "400", "fantasía con giro")
	_menu().fantasy_switch.button_pressed = false
	assert_eq(_menu().best_label.text, "200", "con giro")
	assert_false(SaveService.read_json(SaveService.profile_path())["fantasy_enabled"], "guardado en el perfil")
	_close()


func test_jugar_con_fantasia_abre_una_partida_de_fantasia() -> void:
	await _open()
	_menu().fantasy_switch.button_pressed = true
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_true(_game().state.fantasy_enabled)
	assert_true(_game().state.fantasy != null, "con capa de fantasía")
	_close()


func test_jugar_sin_fantasia_no_tiene_capa() -> void:
	await _open()
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_eq(_game().state.fantasy, null)
	_close()


func test_el_interruptor_sigue_al_estilo() -> void:
	await _open()
	StyleManager.rotation.unlock("pixel")
	StyleManager.set_current_by_id("pixel")
	var switch := _menu().rotation_switch
	assert_eq(switch.text, "GIRAR PIEZAS", "mayúsculas en Píxel")
	assert_eq(switch.get_theme_color("font_color"), StyleManager.current.text_color)
	StyleManager.set_current_by_id("neon")
	assert_eq(switch.text, "Girar piezas")
	assert_eq(switch.get_theme_color("font_color"), StyleManager.current.text_color)
	_close()


# --- Menú -> partida ----------------------------------------------------

func test_jugar_empieza_partida_nueva_con_el_estilo_elegido() -> void:
	await _open()
	StyleManager.rotation.unlock("jelly")
	_tap(_menu().swatches()[4])
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_true(_main.current_screen is GameController, "se muestra la partida")
	assert_eq(_main.get_child_count(), 1, "el menú se ha liberado")
	assert_eq(StyleManager.current.id, "jelly", "la partida empieza con Gominolas")
	assert_true(_game().state.board.is_empty(), "partida nueva")
	assert_eq(_game().state.score.score, 0)
	_close()


# --- Pausa ---------------------------------------------------------------

func test_pausa_y_seguir_jugando_deja_todo_igual() -> void:
	await _play()
	_game().state.place_from_tray(0, Vector2i(2, 2))
	var board_before: Array = _game().state.board.cells.duplicate()
	var tray_before: Array = _game().state.tray.duplicate()
	var score_before: int = _game().state.score.score

	_game().pause_button.pressed.emit()
	assert_true(tree.paused, "el árbol está en pausa")
	assert_true(_game().pause_layer.visible, "se ve la capa de pausa")
	assert_eq(_game().pause_layer.process_mode, Node.PROCESS_MODE_ALWAYS, "la capa de pausa sigue activa")
	assert_false(_game().tray_view.can_process(), "la bandeja no procesa entradas en pausa")

	_game().resume_button.pressed.emit()
	assert_false(tree.paused)
	assert_false(_game().pause_layer.visible)
	assert_eq(_game().state.board.cells, board_before)
	assert_eq(_game().state.tray, tray_before)
	assert_eq(_game().state.score.score, score_before)
	_close()


func test_tarjeta_de_pausa() -> void:
	await _play()
	_game().state.score.score = 5678
	_game().pause_button.pressed.emit()
	assert_eq(_game().pause_score_label.text, "5678", "la tarjeta muestra la puntuación")
	assert_true(_game().pause_card is StyledPanel, "la pausa es una tarjeta")
	assert_eq(_game().resume_button.icon_id, "play")
	assert_eq(_game().legend_button.icon_id, "book")
	assert_eq(_game().exit_button.icon_id, "home")
	assert_true(_game().pause_layer.modulate.a < 1.0, "aparece con un fundido")
	# La animación corre con el juego en pausa y termina.
	await tree.create_timer(GameController.CARD_TIME + 0.15).timeout
	assert_true(tree.paused, "el juego sigue en pausa")
	assert_eq(_game().pause_layer.modulate.a, 1.0, "el fundido termina")
	assert_eq(_game().pause_card.scale, Vector2.ONE, "el zoom termina")
	_game().resume_button.pressed.emit()
	_close()


func test_salir_al_menu_desde_la_pausa() -> void:
	await _play()
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	assert_false(tree.paused, "el menú no hereda la pausa")
	assert_true(_main.current_screen is MenuController)
	assert_eq(_main.get_child_count(), 1)
	_close()


func test_el_record_sobrevive_al_volver_al_menu() -> void:
	await _play()
	_game().state.place_from_tray(0, Vector2i(0, 0))
	var best: int = _game().state.score.best
	assert_true(best > 0)
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	assert_eq(_menu().best_label.text, str(best))
	# Y la partida siguiente arranca con ese récord.
	_menu().play_button.pressed.emit()
	await tree.process_frame
	assert_eq(_game().state.score.best, best)
	_close()


# --- Fin de partida ------------------------------------------------------

func test_boton_menu_en_fin_de_partida_con_record_actualizado() -> void:
	await _play()
	_end_game_with_one_point()
	assert_true(_game().game_over_layer.visible)
	_game().game_over_menu_button.pressed.emit()
	await tree.process_frame
	assert_true(_main.current_screen is MenuController)
	assert_eq(_menu().best_label.text, "1", "récord actualizado")
	_close()


func test_jugar_otra_vez_usa_el_estilo_del_menu() -> void:
	await _open()
	StyleManager.rotation.unlock("pastel")
	_tap(_menu().swatches()[1])   # Pastel
	_menu().play_button.pressed.emit()
	await tree.process_frame
	# Durante la partida el estilo cambia a Madera...
	StyleManager.rotation.unlock("wood")
	StyleManager.select_start("pastel")
	StyleManager.current = StyleManager.get_style("wood")
	_end_game_with_one_point()
	# ...y al pulsar "Jugar otra vez" vuelve al elegido en el menú.
	(_game().get_node("%PlayAgainButton") as Button).pressed.emit()
	await tree.process_frame
	assert_eq(StyleManager.current.id, "pastel")
	assert_false(_game().game_over_layer.visible)
	_close()


# --- Cambio de estilo en la partida (3.1 y 3.2) --------------------------

func test_vaciar_el_tablero_cambia_el_estilo_sin_tocar_la_partida() -> void:
	await _play()
	var before: String = StyleManager.current.id
	_row_with_gap(_game().state.board, 4, 7)
	_game().state.tray.assign(["dot", "square3", "l4_b"])
	_game().state.tray_changed.emit()
	_game().state.place_from_tray(0, Vector2i(7, 4))
	assert_true(StyleManager.current.id != before, "el estilo cambia")
	assert_true(_game().state.board.is_empty(), "tablero vacío")
	assert_eq(_game().state.score.score, 581, "puntuación: 1 + 80 + 500, igual que sin estilos")
	assert_eq(_game().state.tray, ["", "square3", "l4_b"] as Array[String], "la bandeja no cambia")
	_close()


func test_aviso_de_nuevo_estilo_solo_la_primera_vez() -> void:
	await _play()
	_row_with_gap(_game().state.board, 4, 7)
	_game().state.tray.assign(["dot", "dot", "dot"])
	_game().state.place_from_tray(0, Vector2i(7, 4))
	var expected: String = StyleManager.current.format_text("¡Nuevo estilo: %s!" % StyleManager.current.display_name)
	assert_true(expected in _floating_texts(), "aviso del primer desbloqueo: %s" % [_floating_texts()])

	# Con todos los estilos ya desbloqueados, no hay aviso aunque cambie el estilo.
	for id in StyleManager.STYLE_IDS:
		StyleManager.rotation.unlock(id)
	await tree.create_timer(FloatingText.DURATION + 0.1).timeout
	_row_with_gap(_game().state.board, 4, 7)
	_game().state.place_from_tray(1, Vector2i(7, 4))
	var texts := _floating_texts()
	assert_true(texts.size() > 0, "hay textos de la colocación")
	for text in texts:
		assert_false(text.to_lower().begins_with("¡nuevo estilo"), "sin aviso repetido: %s" % [texts])
	_close()


func test_la_transicion_dura_menos_de_1s_y_no_bloquea() -> void:
	await _play()
	var transition: StyleTransition = _game().transition
	assert_true(StyleTransition.DURATION <= 1.0, "dura como máximo 1 s")
	assert_eq(transition.mouse_filter, Control.MOUSE_FILTER_IGNORE)

	# En headless no hay captura real: inyectamos una imagen para probar el desvanecido.
	transition._snapshot = ImageTexture.create_from_image(Image.create(4, 4, false, Image.FORMAT_RGBA8))
	transition.play()
	assert_true(transition.is_playing(), "el desvanecido está en marcha")
	assert_eq(transition._overlay.mouse_filter, Control.MOUSE_FILTER_IGNORE, "la foto no captura toques")
	# Mientras dura, se puede seguir colocando piezas.
	_game().state.tray.assign(["dot", "dot", "dot"])
	assert_true(_game().state.place_from_tray(0, Vector2i(1, 1)), "se puede jugar durante la transición")
	await tree.create_timer(StyleTransition.DURATION + 0.1).timeout
	assert_false(transition.is_playing(), "la foto desaparece")
	_close()


func test_estilo_cambia_a_mitad_de_partida_sin_alterar_nada() -> void:
	await _play()
	_game().state.place_from_tray(0, Vector2i(3, 3))
	var cells: Array = _game().state.board.cells.duplicate()
	var tray: Array = _game().state.tray.duplicate()
	var score: int = _game().state.score.score
	var streak: int = _game().state.score.streak
	StyleManager.advance_style()
	await tree.process_frame
	assert_eq(_game().state.board.cells, cells)
	assert_eq(_game().state.tray, tray)
	assert_eq(_game().state.score.score, score)
	assert_eq(_game().state.score.streak, streak)
	_close()


# --- 5.1 Recorrido completo ---------------------------------------------

func test_recorrido_completo_menu_vaciar_menu_elegir_jugar() -> void:
	await _open()
	# 1. Jugar desde el menú (solo Neón desbloqueado).
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_eq(StyleManager.current.id, "neon")

	# 2. Vaciar el tablero: cambia el estilo y queda desbloqueado.
	_row_with_gap(_game().state.board, 0, 7)
	_game().state.tray.assign(["dot", "dot", "dot"])
	_game().state.place_from_tray(0, Vector2i(7, 0))
	var unlocked_id: String = StyleManager.current.id
	assert_true(unlocked_id != "neon")
	assert_true(StyleManager.is_unlocked(unlocked_id))

	# 3. Volver al menú por la pausa.
	_game().pause_button.pressed.emit()
	_game().exit_button.pressed.emit()
	await tree.process_frame
	assert_true(_main.current_screen is MenuController)
	assert_eq(StyleManager.current.id, "neon", "el menú vuelve al estilo seleccionado")

	# 4. Elegir el estilo desbloqueado y empezar con él.
	var index: int = StyleManager.STYLE_IDS.find(unlocked_id)
	_tap(_menu().swatches()[index])
	assert_eq(StyleManager.selected_start.id, unlocked_id)
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	assert_eq(StyleManager.current.id, unlocked_id, "la partida empieza con el estilo desbloqueado")
	assert_true(_game().state.board.is_empty())
	_close()


# --- Ayudas -------------------------------------------------------------

## Abre main.tscn en una pantalla de 720x1280 con los estilos reiniciados.
func _open() -> void:
	StyleManager.reset()
	_holder = Control.new()
	_holder.size = Vector2(720, 1280)
	tree.root.add_child(_holder)
	_main = load(MAIN_SCENE).instantiate()
	_holder.add_child(_main)
	await tree.process_frame
	await tree.process_frame


## Abre main.tscn y pulsa Jugar.
func _play() -> void:
	await _open()
	await _play_from_menu()


## Pulsa "Jugar" en el menú que ya está abierto.
func _play_from_menu() -> void:
	_menu().play_button.pressed.emit()
	await tree.process_frame
	await tree.process_frame


func _close() -> void:
	tree.paused = false
	_holder.free()


func _menu() -> MenuController:
	return _main.current_screen as MenuController


func _game() -> GameController:
	return _main.current_screen as GameController


## Simula un clic izquierdo sobre una casilla del selector.
func _tap(swatch: StyleSwatch) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	swatch._gui_input(event)


## Llena la fila "y" salvo la columna "gap_x".
func _row_with_gap(board: BoardModel, y: int, gap_x: int) -> void:
	for x in 8:
		if x != gap_x:
			board.set_cell(x, y, PieceCatalog.Family.LINE)


## Textos flotantes visibles ahora mismo.
func _floating_texts() -> Array:
	var layer: EffectsLayer = _game().effects_layer
	var texts: Array = []
	for node in layer.get_children():
		if node is FloatingText and not node.is_queued_for_deletion():
			texts.append((node as FloatingText).text)
	return texts


## Deja la partida terminada con 1 punto (igual que test_gameplay_ui).
func _end_game_with_one_point() -> void:
	var board: BoardModel = _game().state.board
	board.cells.fill(PieceCatalog.Family.SQUARE)
	for i in 8:
		board.set_cell(i, i, BoardModel.EMPTY)
	board.set_cell(1, 0, BoardModel.EMPTY)
	board.set_cell(0, 1, BoardModel.EMPTY)
	_game().state.tray.assign(["dot", "square3", ""])
	_game().state.place_from_tray(0, Vector2i(0, 0))
