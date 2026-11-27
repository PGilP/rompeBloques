## Marcador de la parte superior: récord, puntuación y racha.
##
## Solo muestra números: no calcula nada. El controlador llama a
## show_score() cada vez que GameState emite score_changed.
class_name HudView
extends HBoxContainer

# "%Nombre" busca un nodo marcado como "nombre único" en la escena
# (clic derecho en el nodo > "Acceso como nombre único" en el editor).
# Así el script no depende de la ruta exacta del nodo.
@onready var best_value: Label = %BestValue
@onready var score_value: Label = %ScoreValue
@onready var streak_value: Label = %StreakValue

## La racha solo se muestra a partir de este valor.
const MIN_VISIBLE_STREAK: int = 2


func show_score(score: int, best: int, streak: int) -> void:
	score_value.text = str(score)
	best_value.text = str(best)
	streak_value.text = "x%d" % streak
	# Con "modulate" transparente la etiqueta sigue ocupando su sitio, así el
	# marcador no se recoloca cada vez que aparece o desaparece la racha.
	streak_value.modulate.a = 1.0 if streak >= MIN_VISIBLE_STREAK else 0.0
