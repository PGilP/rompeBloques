## Interruptor (CheckButton) que usa los colores del estilo actual, igual que
## StyledButton con los botones.
##
## El dibujo del interruptor de Godot son dos imágenes del tema ("checked" y
## "unchecked") en gris y blanco, que en los estilos de fondo claro apenas se
## ven. Por eso aquí se dibujan por código con los colores del estilo:
##   - Activado:    pista con el color de acento y bola que contrasta con él.
##   - Desactivado: pista del color del texto, medio transparente, y bola del
##                  color del texto.
## En Píxel las formas son cuadradas y el texto va en mayúsculas.
class_name StyledSwitch
extends CheckButton

## Tamaño del dibujo del interruptor, en píxeles (ancho x alto).
const SWITCH_SIZE: Vector2i = Vector2i(84, 44)
## Margen entre el borde de la pista y la bola, en píxeles.
const KNOB_MARGIN: float = 5.0

## Texto original, para pasarlo a mayúsculas en los estilos que lo piden.
var _base_text: String = ""


func _ready() -> void:
	_base_text = text
	StyleManager.style_changed.connect(_apply.unbind(1))
	_apply()


func _apply() -> void:
	var style: ArtStyle = StyleManager.current
	text = style.format_text(_base_text)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color",
			"font_hover_pressed_color", "font_focus_color"]:
		add_theme_color_override(color_name, style.text_color)
	# Sin fondo ni recuadro de foco: solo el texto y el interruptor.
	for state in ["normal", "hover", "pressed", "hover_pressed", "focus"]:
		add_theme_stylebox_override(state, StyleBoxEmpty.new())

	var square: bool = style.painter == ArtStyle.Painter.PIXEL
	var accent: Color = style.accent_color
	# Mismo criterio que StyledButton: bola oscura sobre acentos claros y
	# blanca sobre acentos oscuros.
	var knob_on: Color = Color("1a1a24") if accent.get_luminance() > 0.45 else Color.WHITE
	var track_off := Color(style.text_color, 0.35)
	var on := make_switch_texture(accent, knob_on, true, square)
	var off := make_switch_texture(track_off, style.text_color, false, square)
	add_theme_icon_override("checked", on)
	add_theme_icon_override("unchecked", off)
	add_theme_icon_override("checked_disabled", on)
	add_theme_icon_override("unchecked_disabled", off)


## Dibuja el interruptor en una imagen: una pista alargada y una bola a la
## derecha (activado) o a la izquierda (desactivado). Cada píxel se pinta
## según su distancia al borde de la forma; en el borde se mezcla un poco para
## que no se vea dentado. "square" = formas cuadradas (estilo Píxel).
static func make_switch_texture(track: Color, knob: Color, is_on: bool, square: bool) -> ImageTexture:
	var image := Image.create_empty(SWITCH_SIZE.x, SWITCH_SIZE.y, false, Image.FORMAT_RGBA8)
	var size := Vector2(SWITCH_SIZE)
	var track_radius: float = 0.0 if square else size.y / 2.0
	var knob_half: float = size.y / 2.0 - KNOB_MARGIN
	var knob_radius: float = 0.0 if square else knob_half
	var knob_x: float = size.x - size.y / 2.0 if is_on else size.y / 2.0
	var knob_center := Vector2(knob_x, size.y / 2.0)
	for y in SWITCH_SIZE.y:
		for x in SWITCH_SIZE.x:
			var p := Vector2(x, y) + Vector2(0.5, 0.5)   # centro del píxel
			var color := Color(track, track.a * _coverage(_box_distance(p, size / 2.0, size / 2.0, track_radius)))
			var knob_alpha: float = _coverage(_box_distance(p, knob_center, Vector2(knob_half, knob_half), knob_radius))
			# La bola va encima de la pista.
			color = color.blend(Color(knob, knob.a * knob_alpha))
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


## Distancia del punto "p" al borde de un rectángulo de esquinas redondeadas
## (negativa dentro, positiva fuera). "half" es la mitad de su tamaño.
static func _box_distance(p: Vector2, center: Vector2, half: Vector2, radius: float) -> float:
	var q: Vector2 = (p - center).abs() - (half - Vector2(radius, radius))
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - radius


## Cuánto cubre la forma un píxel según su distancia al borde: 1 dentro, 0
## fuera y una transición de un píxel en el borde.
static func _coverage(distance: float) -> float:
	return clampf(0.5 - distance, 0.0, 1.0)
