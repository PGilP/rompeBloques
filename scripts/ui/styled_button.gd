## Botón que usa los colores del estilo actual (fondo con el acento y texto
## oscuro o claro según lo que contraste).
class_name StyledButton
extends Button

## Texto original, para pasarlo a mayúsculas en los estilos que lo piden.
var _base_text: String = ""


func _ready() -> void:
	_base_text = text
	StyleManager.style_changed.connect(_apply.unbind(1))
	_apply()


func _apply() -> void:
	var style: ArtStyle = StyleManager.current
	text = style.format_text(_base_text)
	var radius: int = 0 if style.painter == ArtStyle.Painter.PIXEL else 28
	var base: Color = style.accent_color
	# Un texto oscuro sobre fondos claros y claro sobre fondos oscuros.
	var label_color: Color = Color("1a1a24") if base.get_luminance() > 0.45 else Color.WHITE
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box := StyleBoxFlat.new()
		box.set_corner_radius_all(radius)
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
		add_theme_stylebox_override(state, box)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		add_theme_color_override(color_name, label_color)
