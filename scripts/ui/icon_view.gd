## Un icono de la interfaz (corona, pausa...) dibujado con el estilo actual.
##
## Se puede poner en una escena (nodo Control con este script) o crear por
## código con IconView.new(). Ocupa su tamaño mínimo (custom_minimum_size) y
## dibuja el icono centrado. Al cambiar de estilo se vuelve a dibujar solo.
class_name IconView
extends Control

## Qué icono dibuja (ver IconPainter.ICONS). Al cambiarlo se repinta.
@export var icon_id: String = "crown":
	set(value):
		icon_id = value
		queue_redraw()

## Color del icono. Con alfa 0 (lo normal) se usa el del estilo
## (IconPainter.default_color): dorado para la corona y el de los textos para
## el resto.
@export var color: Color = Color(0, 0, 0, 0):
	set(value):
		color = value
		queue_redraw()

## Veces que se ha dibujado (para los tests: así se sabe que se repinta).
var draw_count: int = 0


func _ready() -> void:
	# Un icono no recoge toques: los deja pasar al botón o a lo que haya debajo.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Godot guarda lo dibujado: al cambiar de estilo hay que volver a pintar.
	StyleManager.style_changed.connect(_on_style_changed)


func _on_style_changed(_style: ArtStyle) -> void:
	queue_redraw()


func _draw() -> void:
	draw_count += 1
	var style: ArtStyle = StyleManager.current
	var ink: Color = color if color.a > 0.0 else IconPainter.default_color(icon_id, style)
	IconPainter.draw_icon(self, Rect2(Vector2.ZERO, size), icon_id, style, ink)
