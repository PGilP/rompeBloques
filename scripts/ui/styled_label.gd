## Etiqueta cuyo color sigue al estilo actual.
##
## En el editor se elige su "role" (qué papel tiene el texto) y el script se
## encarga de usar el color correspondiente del estilo y de repintarse cuando
## el estilo cambia. Así la escena no tiene colores fijos.
class_name StyledLabel
extends Label

## Papel del texto: decide qué color del estilo usa.
enum Role { TEXT, ACCENT, HIGHLIGHT, LIGHT }

@export var role: Role = Role.TEXT
## Si es true, el texto escrito en el editor se pasa a mayúsculas en los
## estilos que lo piden (Pixel art). Úsalo en títulos y rótulos fijos, no en
## números ni en textos que cambia el código.
@export var follow_uppercase: bool = false

## Texto original, sin transformar.
var _base_text: String = ""


func _ready() -> void:
	_base_text = text
	StyleManager.style_changed.connect(_apply.unbind(1))
	_apply()


func _apply() -> void:
	var style: ArtStyle = StyleManager.current
	var color: Color = style.text_color
	if role == Role.ACCENT:
		color = style.accent_color
	elif role == Role.HIGHLIGHT:
		color = style.highlight_color
	elif role == Role.LIGHT:
		# Texto claro fijo, para las capas con fondo oscuro (pausa, fin de partida).
		color = Color.WHITE
	add_theme_color_override("font_color", color)
	if follow_uppercase:
		text = style.format_text(_base_text)
