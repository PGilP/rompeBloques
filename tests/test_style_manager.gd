## Tests del catálogo de estilos y de StyleManager (spec art-styles):
## 5 estilos distinguibles, desbloqueo, selección y cambio al azar.
extends "res://tests/base_test_case.gd"

const EXPECTED_NAMES: Array[String] = [
	"Neón", "Minimalista pastel", "Pixel art retro", "Madera", "Gominolas"]


func _sm() -> Node:
	StyleManager.reset()
	return StyleManager


func test_catalogo_de_5_estilos() -> void:
	var sm := _sm()
	var styles: Array[ArtStyle] = sm.all_styles()
	assert_eq(styles.size(), 5)
	for i in 5:
		assert_eq(styles[i].display_name, EXPECTED_NAMES[i])
		assert_eq(styles[i].family_colors.size(), 7, "%s tiene 7 familias" % styles[i].id)


func test_cada_estilo_usa_un_pintor_distinto() -> void:
	var painters: Dictionary = {}
	for style in _sm().all_styles():
		painters[style.painter] = true
	assert_eq(painters.size(), 5, "5 pintores distintos: los estilos se distinguen")


func test_familias_se_distinguen_entre_si_y_de_la_celda_vacia() -> void:
	for style in _sm().all_styles():
		var colors: Array[Color] = [style.empty_cell_color]
		for family in range(1, 8):
			colors.append(style.family_color(family))
		for i in colors.size():
			for j in range(i + 1, colors.size()):
				var a: Color = colors[i]
				var b: Color = colors[j]
				var distance: float = absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)
				assert_true(distance > 0.35, "%s: colores %d y %d demasiado parecidos (%.2f)" % [style.id, i, j, distance])


func test_solo_neon_desbloqueado_al_principio() -> void:
	var sm := _sm()
	assert_true(sm.is_unlocked("neon"))
	for id in ["pastel", "pixel", "wood", "jelly"]:
		assert_false(sm.is_unlocked(id), id)
	assert_eq(sm.current.id, "neon")
	assert_eq(sm.selected_start.id, "neon")


func test_vaciar_cambia_a_otro_y_desbloquea() -> void:
	var sm := _sm()
	var unlocked_events: Array[String] = []
	sm.style_unlocked.connect(func(style: ArtStyle) -> void: unlocked_events.append(style.id))
	var before: String = sm.current.id
	sm.advance_style()
	assert_true(sm.current.id != before, "cambia de estilo")
	assert_true(sm.is_unlocked(sm.current.id), "el nuevo queda desbloqueado")
	assert_eq(unlocked_events, [sm.current.id] as Array[String], "aviso la primera vez")


func test_aviso_solo_la_primera_vez_y_nunca_repite() -> void:
	var sm := _sm()
	sm.rng.seed = 5
	var unlocked_events: Array[String] = []
	sm.style_unlocked.connect(func(style: ArtStyle) -> void: unlocked_events.append(style.id))
	for i in 300:
		var before: String = sm.current.id
		sm.advance_style()
		assert_true(sm.current.id != before, "no repite el estilo (vuelta %d)" % i)
	assert_eq(unlocked_events.size(), 4, "un aviso por cada estilo nuevo, ni uno más")
	assert_false("neon" in unlocked_events, "Neón ya estaba desbloqueado")


func test_seleccionar_estilo() -> void:
	var sm := _sm()
	assert_false(sm.select_start("wood"), "bloqueado: no se puede")
	assert_eq(sm.selected_start.id, "neon")
	sm.rotation.unlock("wood")
	assert_true(sm.select_start("wood"))
	assert_eq(sm.selected_start.id, "wood")
	assert_eq(sm.current.id, "wood", "el fondo cambia al seleccionar")
	assert_false(sm.select_start("no_existe"))


func test_apply_selected_restaura_el_elegido() -> void:
	var sm := _sm()
	sm.rotation.unlock("jelly")
	sm.select_start("jelly")
	sm.advance_style()
	assert_true(sm.current.id != "jelly")
	sm.apply_selected()
	assert_eq(sm.current.id, "jelly")


func test_cambio_de_estilo_emite_style_changed() -> void:
	var sm := _sm()
	var count: Array[int] = [0]
	sm.style_changed.connect(func(_style: ArtStyle) -> void: count[0] += 1)
	sm.advance_style()
	assert_eq(count[0], 1)


func test_mayusculas_solo_en_pixel() -> void:
	var sm := _sm()
	for style in sm.all_styles():
		var expected: String = "ABC" if style.id == "pixel" else "abc"
		assert_eq(style.format_text("abc"), expected, style.id)


func test_pintores_dibujan_sin_errores() -> void:
	# Dibuja cada elemento de cada estilo sobre un nodo real: si algún pintor
	# usara algo mal, el ejecutor de tests lo contaría como error de ejecución.
	var canvas := Control.new()
	canvas.size = Vector2(200, 200)
	tree.root.add_child(canvas)
	var drawn: Array[int] = [0]
	canvas.draw.connect(func() -> void:
		for style in StyleManager.all_styles():
			var rect := Rect2(10, 10, 60, 60)
			BlockPainter.draw_background(canvas, Rect2(0, 0, 200, 200), style)
			BlockPainter.draw_board(canvas, Rect2(5, 5, 190, 190), style, 8.0)
			BlockPainter.draw_empty_cell(canvas, rect, style)
			for family in range(1, 8):
				BlockPainter.draw_family_block(canvas, rect, family, style)
				BlockPainter.draw_family_block(canvas, rect, family, style, 0.35)
			drawn[0] += 1)
	canvas.queue_redraw()
	await tree.process_frame
	await tree.process_frame
	assert_eq(drawn[0], 5, "se dibujaron los 5 estilos")
	canvas.free()


func test_dibujos_de_fantasia_sin_errores() -> void:
	# Criaturas, piedra, hechizos y runas en cada estilo, sobre un nodo real.
	var canvas := Control.new()
	canvas.size = Vector2(200, 200)
	tree.root.add_child(canvas)
	var drawn: Array[int] = [0]
	canvas.draw.connect(func() -> void:
		var rect := Rect2(10, 10, 60, 60)
		for style in StyleManager.all_styles():
			for type in FantasyState.CREATURE_TYPES:
				for hits in 2:
					FantasyPainter.draw_creature(canvas, rect, {"type": type, "hits": hits, "count": 3, "mimic": hits == 1}, style)
			FantasyPainter.draw_stone(canvas, rect, 0, style)
			FantasyPainter.draw_stone(canvas, rect, 1, style)
			for spell in FantasyState.SPELL_TYPES:
				FantasyPainter.draw_spell(canvas, rect, spell, false, style)
				FantasyPainter.draw_spell(canvas, rect, spell, true, style)
			for rune in FantasyState.RUNE_TYPES:
				FantasyPainter.draw_rune(canvas, rect, rune, style)
			BlockPainter.draw_family_block(canvas, rect, PieceCatalog.Family.NEUTRAL, style)
			drawn[0] += 1)
	canvas.queue_redraw()
	await tree.process_frame
	await tree.process_frame
	assert_eq(drawn[0], 5, "se dibujó todo en los 5 estilos")
	canvas.free()


func test_iconos_sin_errores() -> void:
	# Los 6 iconos en cada estilo, a dos tamaños (botón y cabecera).
	var canvas := Control.new()
	canvas.size = Vector2(200, 200)
	tree.root.add_child(canvas)
	var drawn: Array[int] = [0]
	canvas.draw.connect(func() -> void:
		for style in StyleManager.all_styles():
			for id in IconPainter.ICONS:
				for side in [32.0, 96.0]:
					IconPainter.draw_icon(canvas, Rect2(10, 10, side, side), id, style,
						IconPainter.default_color(id, style))
			drawn[0] += 1)
	canvas.queue_redraw()
	await tree.process_frame
	await tree.process_frame
	assert_eq(drawn[0], 5, "los 6 iconos se dibujan en los 5 estilos")
	assert_eq(IconPainter.ICONS.size(), 6)
	canvas.free()


func test_icon_view_se_repinta_al_cambiar_de_estilo() -> void:
	StyleManager.reset()
	var icon := IconView.new()
	icon.size = Vector2(64, 64)
	tree.root.add_child(icon)
	await tree.process_frame
	await tree.process_frame
	var before: int = icon.draw_count
	assert_true(before > 0, "se dibuja al aparecer")
	StyleManager.advance_style()
	await tree.process_frame
	await tree.process_frame
	assert_true(icon.draw_count > before, "al cambiar de estilo se vuelve a dibujar")
	icon.free()
	StyleManager.reset()


# --- Letra pixel (change 15) ------------------------------------------------------

const PIXEL_REQUIRED: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789ÁÉÍÓÚÜÑ¡!¿?:.,-+×%'()/ "


func test_letra_pixel_tiene_todos_los_caracteres() -> void:
	var font: FontFile = PixelFont.get_font()
	for character in PIXEL_REQUIRED:
		assert_true(font.has_char(character.unicode_at(0)), "tiene '%s'" % character)
	for character in "abcñáéíóú":
		assert_true(font.has_char(character.unicode_at(0)), "minúscula '%s'" % character)


func test_letra_pixel_avanza_lo_mismo_en_cada_letra() -> void:
	var font: FontFile = PixelFont.get_font()
	var one: float = font.get_string_size("A", HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x
	var two: float = font.get_string_size("AB", HORIZONTAL_ALIGNMENT_LEFT, -1, 72).x
	assert_true(one > 0.0, "la letra ocupa sitio")
	# Godot redondea cada avance a píxeles enteros: se admite 1,5 px de error.
	assert_almost_eq(two, one * 2.0, 1.5, "dos letras ocupan el doble")
	var expected: float = 72.0 * PixelFont.ADVANCE_COLS / (PixelFont.FIXED_SIZE / PixelFont.UNIT)
	assert_almost_eq(one, expected, 1.0, "se escala desde el tamaño fijo")


func test_la_letra_pixel_se_pone_y_se_quita_con_el_estilo() -> void:
	StyleManager.reset()
	var label := Label.new()
	tree.root.add_child(label)
	assert_false(label.get_theme_font("font") == PixelFont.get_font(), "en Neón, letra normal")
	StyleManager.set_current_by_id("pixel")
	assert_eq(label.get_theme_font("font"), PixelFont.get_font(), "en Pixel art, letra de píxeles")
	assert_eq(StyleManager.current_font(), PixelFont.get_font(), "también para dibujar a mano")
	StyleManager.set_current_by_id("neon")
	assert_false(label.get_theme_font("font") == PixelFont.get_font(), "al salir, vuelve la normal")
	assert_eq(StyleManager.current_font(), ThemeDB.fallback_font)
	label.free()
	StyleManager.reset()


func test_texto_flotante_en_pixel_lleva_sombra_y_no_contorno() -> void:
	StyleManager.reset()
	StyleManager.set_current_by_id("pixel")
	var text: FloatingText = load("res://scenes/effects/floating_text.tscn").instantiate()
	tree.root.add_child(text)
	text.pop("¡Tablero limpio!", Color.WHITE, Vector2(300, 300))
	assert_eq(text.get_theme_constant("outline_size"), 0, "sin contorno")
	assert_eq(text.get_theme_constant("shadow_offset_y"), FloatingText.PIXEL_SHADOW, "con sombra dura")
	assert_eq(text.get_theme_font("font"), PixelFont.get_font(), "con la letra de píxeles")
	assert_eq(text.text, "¡TABLERO LIMPIO!")
	text.free()
	StyleManager.reset()


# --- Color de botón de cada estilo (change 14) ----------------------------------

func test_neon_pixel_y_madera_tienen_botones_distintos() -> void:
	var sm := _sm()
	var colors: Array[Color] = []
	for id in ["neon", "pixel", "wood"]:
		var color: Color = sm.get_style(id).button_color
		assert_false(color in colors, "%s tiene un color de botón propio" % id)
		colors.append(color)
	assert_false(sm.get_style("neon").button_color == sm.get_style("neon").accent_color,
		"en Neón el botón ya no es el amarillo del acento")


func test_texto_de_los_botones_legible() -> void:
	for style in _sm().all_styles():
		var base: Color = style.button_color
		var ratio: float = StyledButton.contrast(base, StyledButton.label_color_for(base))
		assert_true(ratio >= 3.0, "%s: contraste %.2f >= 3" % [style.id, ratio])


func test_secundarios_legibles_sobre_el_fondo() -> void:
	for style in _sm().all_styles():
		var color: Color = StyledButton.secondary_color_for(style)
		for bg in [style.bg_top, style.bg_bottom]:
			var ratio: float = StyledButton.contrast(color, bg)
			assert_true(ratio >= 3.0, "%s: contraste %.2f >= 3 con el fondo" % [style.id, ratio])


func test_el_boton_usa_el_color_de_boton_del_estilo() -> void:
	StyleManager.reset()
	var button := StyledButton.new()
	button.text = "Jugar"
	tree.root.add_child(button)
	await tree.process_frame
	var box: StyleBoxFlat = button.get_theme_stylebox("normal")
	assert_eq(box.bg_color, StyleManager.get_style("neon").button_color, "Neón")
	StyleManager.set_current_by_id("wood")
	box = button.get_theme_stylebox("normal")
	assert_eq(box.bg_color, StyleManager.get_style("wood").button_color, "al cambiar a Madera")
	button.free()
	StyleManager.reset()


func test_boton_secundario() -> void:
	StyleManager.reset()
	var button := StyledButton.new()
	button.text = "Continuar"
	button.secondary = true
	tree.root.add_child(button)
	await tree.process_frame
	var base: Color = StyledButton.secondary_color_for(StyleManager.current)
	var box: StyleBoxFlat = button.get_theme_stylebox("normal")
	assert_true(box.bg_color.a < 0.2, "fondo casi transparente")
	assert_eq(box.border_width_left, StyledButton.SECONDARY_BORDER, "con contorno")
	assert_eq(box.border_color, base, "contorno del color del botón")
	assert_eq(button.get_theme_color("font_color"), base, "texto del color del botón")
	var pressed: Array[int] = [0]
	button.pressed.connect(func() -> void: pressed[0] += 1)
	button.pressed.emit()
	assert_eq(pressed[0], 1, "sigue emitiendo pressed")
	button.free()


func test_boton_con_icono() -> void:
	StyleManager.reset()
	var plain := StyledButton.new()
	plain.text = "Menú"
	var with_icon := StyledButton.new()
	with_icon.text = "Menú"
	with_icon.icon_id = "home"
	var only_icon := StyledButton.new()
	only_icon.icon_id = "pause"
	for button in [plain, with_icon, only_icon]:
		button.size = Vector2(300, 100)
		tree.root.add_child(button)
	await tree.process_frame
	await tree.process_frame
	# Sin icono: el contenido no tiene margen extra (se ve como antes).
	assert_eq(plain.get_theme_stylebox("normal").content_margin_left, -1.0, "sin icono, sin margen extra")
	# Con icono y texto: hueco a la izquierda para el icono.
	assert_true(with_icon.get_theme_stylebox("normal").content_margin_left > 0.0, "con icono, el texto deja sitio")
	assert_eq(only_icon.get_theme_stylebox("normal").content_margin_left, -1.0, "solo icono: va centrado")
	# Sigue siendo un botón normal.
	var pressed: Array[int] = [0]
	with_icon.pressed.connect(func() -> void: pressed[0] += 1)
	with_icon.pressed.emit()
	assert_eq(pressed[0], 1, "con icono sigue emitiendo pressed")
	for button in [plain, with_icon, only_icon]:
		button.free()
