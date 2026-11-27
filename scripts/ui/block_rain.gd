## Fondo animado del menú: bloques sueltos y tenues que caen despacio.
##
## Va en menu.tscn entre el fondo (Background) y el contenido (Center), a
## pantalla completa. Cada frame mueve la lluvia (RainField) y se repinta. Los
## bloques se dibujan con BlockPainter, así que tienen el aspecto del estilo
## seleccionado y cambian solos cuando cambia (se repinta en cada frame).
##
## Cuando el menú desaparece, Godot libera este nodo (main.gd borra la pantalla
## anterior al empezar una partida), así que la animación no gasta batería
## mientras se juega. Además, si el nodo deja de ser visible, deja de procesar.
class_name BlockRain
extends Control

## Opacidad de los bloques: muy baja, para que no compitan con el contenido.
const ALPHA: float = 0.18

var field: RainField = RainField.new()

## Si los bloques ya se repartieron por la pantalla.
var _seeded: bool = false


func _ready() -> void:
	# Es decoración: los toques lo atraviesan hasta los botones.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_seed)
	_seed()
	# visibility_changed avisa al mostrar u ocultar el nodo (o un padre).
	visibility_changed.connect(_update_processing)
	_update_processing()


## Reparte los bloques por la pantalla la primera vez que el nodo tiene un
## tamaño real (al crearse puede medir 0 hasta que su padre lo coloca).
func _seed() -> void:
	if not _seeded and size.x > 0.0 and size.y > 0.0:
		field.setup(size)
		_seeded = true


## Solo se anima mientras se ve.
func _update_processing() -> void:
	set_process(is_visible_in_tree())


func _process(delta: float) -> void:
	_seed()
	field.step(delta, size)
	queue_redraw()


func _draw() -> void:
	var style: ArtStyle = StyleManager.current
	for drop in field.drops:
		# draw_set_transform mueve y gira el "lápiz": el bloque se dibuja
		# centrado en el origen y Godot lo coloca en su sitio con su giro.
		draw_set_transform(drop.position, drop.angle)
		var half := drop.size / 2.0
		BlockPainter.draw_family_block(self, Rect2(-half, -half, drop.size, drop.size),
			drop.family, style, ALPHA)
	draw_set_transform(Vector2.ZERO)
