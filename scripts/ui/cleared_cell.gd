## Efecto de una celda eliminada: el bloque se encoge y se desvanece
## mientras suelta unas partículas de su color. Se borra solo al terminar.
##
## Es un nodo independiente del tablero: cuando aparece, la celda ya está
## vacía en la lógica, así que el jugador puede seguir jugando mientras
## dura la animación.
class_name ClearedCell
extends Node2D

## Tiempo que tarda el bloque en encogerse y desaparecer.
const SHRINK_TIME: float = 0.35
## Vida total del efecto (incluidas las partículas). Debe ser ≤ 0,5 s.
const LIFETIME: float = 0.5

## Familia de color del bloque eliminado.
var family: int = 1
## Tamaño del bloque en píxeles.
var block_size: Vector2 = Vector2(80, 80)

@onready var particles: CPUParticles2D = $Particles


func _ready() -> void:
	particles.color = StyleManager.current.family_color(family)
	particles.emitting = true

	# El bloque se dibuja centrado en la posición del nodo, así al reducir
	# la escala se encoge hacia su centro. Usamos self_modulate (y no
	# modulate) para desvanecer solo el bloque y no las partículas.
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2.ZERO, SHRINK_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "self_modulate:a", 0.0, SHRINK_TIME)

	# Al acabar el tiempo de vida, el nodo se borra a sí mismo.
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)


func _draw() -> void:
	BlockPainter.draw_family_block(self, Rect2(-block_size / 2.0, block_size), family, StyleManager.current)
