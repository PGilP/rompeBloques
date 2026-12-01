## Panel (tarjetas de pausa y fin de partida, leyenda...) cuyo fondo usa el
## color de panel del estilo.
##
## Un PanelContainer dibuja su fondo con un "StyleBox" (la caja de fondo del
## tema). Aquí lo sustituimos por uno propio con el color del estilo actual.
class_name StyledPanel
extends PanelContainer

## Margen entre el borde del panel y su contenido (las tarjetas usan más).
@export var padding: int = 16


func _ready() -> void:
	StyleManager.style_changed.connect(_apply.unbind(1))
	_apply()


func _apply() -> void:
	var style: ArtStyle = StyleManager.current
	var box := StyleBoxFlat.new()
	box.bg_color = style.panel_color
	box.set_content_margin_all(padding)
	# Pixel art tiene esquinas rectas; el resto, redondeadas.
	box.set_corner_radius_all(0 if style.painter == ArtStyle.Painter.PIXEL else 24)
	add_theme_stylebox_override("panel", box)
