## Efecto del modo fantasía: un anillo que crece y se desvanece sobre una
## celda. Marca dónde pasa algo (una runa que se activa, una criatura que
## aparece, un hechizo que cae...). Se borra solo al terminar.
##
## Se crea por código (no tiene escena): PulseRing.new() y se configuran
## color y radius antes de añadirlo al árbol.
class_name PulseRing
extends Node2D

## Duración del efecto en segundos.
const LIFETIME: float = 0.3

## Color del anillo.
var color: Color = Color.WHITE
## Radio inicial en píxeles (al final mide el doble).
var radius: float = 30.0


func _ready() -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2(2.0, 2.0), LIFETIME).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, LIFETIME)
	tween.chain().tween_callback(queue_free)


func _draw() -> void:
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, color, 4.0, true)
