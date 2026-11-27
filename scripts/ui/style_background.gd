## Fondo de pantalla que se pinta con el estilo actual.
##
## Sustituye al ColorRect de color fijo: es un Control que ocupa toda la
## pantalla y dibuja el degradado y la decoración del estilo (ver
## BlockPainter.draw_background). Se repinta solo cuando el estilo cambia.
class_name StyleBackground
extends Control


func _ready() -> void:
	# El fondo no debe interceptar toques: los botones de encima deben recibirlos.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Una señal es un aviso. Aquí nos suscribimos a "style_changed": cada vez
	# que StyleManager lo emite, Godot ejecuta queue_redraw() y vuelve a
	# llamar a _draw() con el estilo nuevo. El parámetro del aviso (el estilo)
	# se ignora con unbind(1) porque queue_redraw() no recibe argumentos.
	StyleManager.style_changed.connect(queue_redraw.unbind(1))
	resized.connect(queue_redraw)


func _draw() -> void:
	BlockPainter.draw_background(self, Rect2(Vector2.ZERO, size), StyleManager.current)
