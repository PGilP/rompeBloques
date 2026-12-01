## Texto que aparece sobre el tablero, sube un poco y se desvanece solo.
## Se usa para los puntos ganados, el combo y "¡Tablero limpio!".
class_name FloatingText
extends Label

## Duración total de la animación.
const DURATION: float = 0.8
## Cuántos píxeles sube mientras dura.
const RISE: float = 90.0
## Desplazamiento de la sombra dura que sustituye al contorno en Pixel art.
const PIXEL_SHADOW: int = 4


## Muestra "message" centrado en "center" con el color indicado.
## Si "max_width" es mayor que 0 y el texto es más ancho, se reduce la letra
## para que quepa (los nombres de estilo largos, por ejemplo).
## Hay que llamarla después de añadir el nodo a la escena.
func pop(message: String, color: Color, center: Vector2, max_width: float = 0.0) -> void:
	var style: ArtStyle = StyleManager.current
	# Pixel art pone los textos en mayúsculas; el contorno depende del estilo.
	text = style.format_text(message)
	add_theme_color_override("font_color", color)
	if style.painter == ArtStyle.Painter.PIXEL:
		# La letra de píxeles es de mapa de bits y Godot no le dibuja contorno.
		# En su lugar, una sombra dura desplazada, que además pega con el estilo.
		add_theme_constant_override("outline_size", 0)
		add_theme_color_override("font_shadow_color", style.outline_color)
		add_theme_constant_override("shadow_offset_x", PIXEL_SHADOW)
		add_theme_constant_override("shadow_offset_y", PIXEL_SHADOW)
	else:
		add_theme_color_override("font_outline_color", style.outline_color)
	# Ajusta el tamaño de la etiqueta al texto para poder centrarla.
	reset_size()
	if max_width > 0.0 and size.x > max_width:
		var font_size: int = get_theme_font_size("font_size")
		add_theme_font_size_override("font_size", int(font_size * max_width / size.x))
		reset_size()
	position = center - size / 2.0

	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y - RISE, DURATION) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	# El desvanecido empieza un poco más tarde para que dé tiempo a leerlo.
	tween.tween_property(self, "modulate:a", 0.0, DURATION * 0.6).set_delay(DURATION * 0.4)
	tween.chain().tween_callback(queue_free)
