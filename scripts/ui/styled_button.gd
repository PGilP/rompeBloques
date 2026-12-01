## Botón que usa los colores del estilo actual (fondo con el acento y texto
## oscuro o claro según lo que contraste).
##
## Puede llevar un icono dibujado (icon_id, ver IconPainter.ICONS) a la
## izquierda del texto, del mismo color que el texto. Sin texto, el icono va
## solo y centrado (así es el botón de pausa).
class_name StyledButton
extends Button

## Tamaño del icono respecto al tamaño de la letra, y hueco entre icono y texto.
const ICON_SCALE: float = 1.1
const ICON_GAP: float = 14.0
## Botón sin texto: parte del lado del botón que ocupa el icono.
const ICON_ONLY_FILL: float = 0.6

## Icono del botón; vacío = sin icono (como antes).
@export var icon_id: String = "":
	set(value):
		icon_id = value
		if is_inside_tree():
			_apply()

## Botón secundario: en vez de relleno, un contorno y el texto del color del
## botón, sobre un fondo casi transparente. Sirve para que el botón principal
## (por ejemplo "Jugar") destaque sobre los demás ("Continuar", "Leyenda").
@export var secondary: bool = false:
	set(value):
		secondary = value
		if is_inside_tree():
			_apply()

## Opacidad del fondo de un botón secundario: normal, con el ratón encima y pulsado.
const SECONDARY_FILL: float = 0.12
const SECONDARY_HOVER_FILL: float = 0.22
const SECONDARY_PRESSED_FILL: float = 0.32
## Grosor del contorno de un botón secundario.
const SECONDARY_BORDER: int = 4
## Contraste mínimo (WCAG) del texto de un botón con lo que tiene detrás.
const MIN_CONTRAST: float = 3.0

## Texto original, para pasarlo a mayúsculas en los estilos que lo piden.
var _base_text: String = ""
## Color del texto (y del icono) con el estilo actual.
var _label_color: Color = Color.WHITE


func _ready() -> void:
	_base_text = text
	StyleManager.style_changed.connect(_apply.unbind(1))
	_apply()


func _apply() -> void:
	var style: ArtStyle = StyleManager.current
	text = style.format_text(_base_text)
	var radius: int = 0 if style.painter == ArtStyle.Painter.PIXEL else 28
	# Cada estilo tiene su color de botón (distinto del acento, ver ArtStyle).
	var base: Color = style.button_color
	# El secundario va sobre el fondo de la pantalla: usa el color del botón,
	# retocado para que se lea sobre ese fondo. El principal escribe con un
	# color que contraste con su relleno.
	if secondary:
		base = secondary_color_for(style)
	_label_color = base if secondary else label_color_for(base)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box := StyleBoxFlat.new()
		box.set_corner_radius_all(radius)
		if secondary:
			_style_secondary(box, state, base)
		else:
			box.bg_color = base
			if state == "hover":
				box.bg_color = base.lightened(0.15)
			elif state == "pressed":
				box.bg_color = base.darkened(0.2)
			elif state == "disabled":
				box.bg_color = base.darkened(0.5)
		if state == "focus":
			box.bg_color = Color(0, 0, 0, 0)
			box.set_border_width_all(3)
			box.border_color = style.text_color
		# Con icono y texto, el texto se corre a la derecha para dejarle sitio:
		# un margen a la izquierda del contenido del tamaño del icono.
		if _has_icon_and_text():
			box.content_margin_left = _icon_size() + ICON_GAP
		add_theme_stylebox_override(state, box)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		add_theme_color_override(color_name, _label_color)
	queue_redraw()


## Fondo casi transparente y contorno del color del botón. Al pasar el ratón o
## pulsar, el fondo se vuelve un poco más opaco para que se note el toque.
func _style_secondary(box: StyleBoxFlat, state: String, base: Color) -> void:
	var fill: float = SECONDARY_FILL
	if state == "hover":
		fill = SECONDARY_HOVER_FILL
	elif state == "pressed":
		fill = SECONDARY_PRESSED_FILL
	box.bg_color = Color(base, fill)
	box.set_border_width_all(SECONDARY_BORDER)
	box.border_color = base if state != "disabled" else base.darkened(0.5)


## Color de un botón secundario con ese estilo: el color de botón, aclarado
## (fondos oscuros) u oscurecido (fondos claros) poco a poco hasta que se lee
## bien sobre las dos partes del degradado del fondo.
static func secondary_color_for(style: ArtStyle) -> Color:
	var color: Color = style.button_color
	var dark_background: bool = (relative_luminance(style.bg_top) + relative_luminance(style.bg_bottom)) / 2.0 < 0.3
	for i in 10:
		if minf(contrast(color, style.bg_top), contrast(color, style.bg_bottom)) >= MIN_CONTRAST:
			break
		color = color.lightened(0.1) if dark_background else color.darkened(0.1)
	return color


## Luminancia relativa de un color según las pautas de accesibilidad WCAG
## (cada canal se pasa de sRGB a lineal antes de mezclarlos).
static func relative_luminance(c: Color) -> float:
	var channels: Array[float] = []
	for v in [c.r, c.g, c.b]:
		channels.append(v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]


## Contraste WCAG entre dos colores: de 1 (iguales) a 21 (negro y blanco).
static func contrast(a: Color, b: Color) -> float:
	var la: float = relative_luminance(a)
	var lb: float = relative_luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## Color del texto sobre un botón relleno de ese color: oscuro sobre fondos
## claros y blanco sobre fondos oscuros. Es estática para poder usarla en los
## tests sin crear un botón.
static func label_color_for(base: Color) -> Color:
	return Color("1a1a24") if base.get_luminance() > 0.45 else Color.WHITE


## Dibuja el icono encima de lo que pinta el propio botón (fondo y texto).
func _draw() -> void:
	if icon_id.is_empty():
		return
	var side: float = _icon_size()
	var icon_rect: Rect2
	if text.is_empty():
		# Solo icono: ocupa buena parte del botón (no depende de la letra).
		side = minf(size.x, size.y) * ICON_ONLY_FILL
		icon_rect = Rect2((size - Vector2(side, side)) / 2.0, Vector2(side, side))
	else:
		# El texto va centrado en lo que queda tras el margen izquierdo; el
		# icono se pone justo a su izquierda, centrado en vertical.
		var font: Font = get_theme_font("font")
		var text_width: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size()).x
		var margin: float = side + ICON_GAP
		var text_left: float = margin + (size.x - margin - text_width) / 2.0
		icon_rect = Rect2(Vector2(text_left - ICON_GAP - side, (size.y - side) / 2.0), Vector2(side, side))
	IconPainter.draw_icon(self, icon_rect, icon_id, StyleManager.current, _label_color)


func _has_icon_and_text() -> bool:
	return not icon_id.is_empty() and not _base_text.is_empty()


func _font_size() -> int:
	return get_theme_font_size("font_size")


func _icon_size() -> float:
	return _font_size() * ICON_SCALE
