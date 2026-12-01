## Marcador: el récord de la cabecera (con la corona) y la puntuación con la
## racha, que van justo encima del tablero.
##
## Solo muestra números: no calcula nada. El controlador llama a
## show_score() cada vez que GameState emite score_changed.
##
## Al ganar puntos, el número no cambia de golpe: sube contando hasta el
## nuevo valor y da un salto, mayor cuantos más puntos se han ganado.
class_name HudView
extends VBoxContainer

## La racha solo se muestra a partir de este valor.
const MIN_VISIBLE_STREAK: int = 2
## Lo que tarda en contar hasta la nueva puntuación (segundos).
const COUNT_TIME: float = 0.35
## Salto: la escala crece 1 punto por cada POP_POINTS puntos ganados, hasta
## un máximo de POP_MAX (+0.35 = un 35 % más grande).
const POP_POINTS: float = 400.0
const POP_MIN: float = 0.06
const POP_MAX: float = 0.35
## Lo que dura el salto (ida y vuelta).
const POP_TIME: float = 0.25

# "%Nombre" busca un nodo marcado como "nombre único" en la escena
# (clic derecho en el nodo > "Acceso como nombre único" en el editor).
# Así el script no depende de la ruta exacta del nodo.
@onready var best_value: Label = %BestValue
@onready var score_value: Label = %ScoreValue
@onready var streak_value: Label = %StreakValue
## Corona de la cabecera (junto al récord) y la de junto a la puntuación, que
## solo se ve tras batir el récord.
@onready var best_icon: IconView = %BestIcon
@onready var score_crown: IconView = %ScoreCrown

## Récord que había al empezar la partida. Batirlo (si era mayor que 0) saca
## la corona junto a la puntuación.
var best_at_start: int = 0
## true en cuanto la partida ha batido el récord (la corona ya está fuera).
var crowned: bool = false

## Puntuación a la que se va (la de verdad) y la que se ve ahora mismo
## (mientras cuenta, un valor intermedio).
var target_score: int = 0
var shown_score: int = 0
## Escala máxima del último salto (para los tests).
var last_pop_scale: float = 1.0

var _count_tween: Tween
var _pop_tween: Tween


func _ready() -> void:
	# El salto crece desde el centro del número (y las coronas, del suyo).
	score_value.resized.connect(_center_pivot)
	_center_pivot()
	score_crown.pivot_offset = score_crown.custom_minimum_size / 2.0
	best_icon.pivot_offset = best_icon.custom_minimum_size / 2.0


## Empieza a seguir una partida: "best_before" es el récord que había antes de
## jugarla. Al continuar una partida guardada no se sabe cuál era, así que se
## usa el récord guardado: si la puntuación ya lo iguala (y no es 0), es que se
## batió y la corona sale desde el principio, sin destello.
func begin(best_before: int, score: int = 0) -> void:
	best_at_start = best_before
	crowned = score > 0 and score >= best_before
	score_crown.modulate.a = 1.0 if crowned else 0.0
	score_crown.scale = Vector2.ONE


func show_score(score: int, best: int, streak: int) -> void:
	best_value.text = str(best)
	streak_value.text = "x%d" % streak
	# Con "modulate" transparente la etiqueta sigue ocupando su sitio, así el
	# marcador no se recoloca cada vez que aparece o desaparece la racha.
	streak_value.modulate.a = 1.0 if streak >= MIN_VISIBLE_STREAK else 0.0
	if score > target_score:
		_count_to(score, score - target_score)
	elif score < target_score:
		# La puntuación solo baja al empezar una partida nueva: sin animación.
		jump_to(score)
	if not crowned and best_at_start > 0 and score > best_at_start:
		_crown()


## Se acaba de batir el récord: aparece la corona junto a la puntuación (cae
## un poco grande y se asienta) y la de la cabecera destella una vez.
func _crown() -> void:
	crowned = true
	var tween := create_tween().set_parallel(true)
	score_crown.scale = Vector2.ONE * 1.6
	tween.tween_property(score_crown, "modulate:a", 1.0, 0.2)
	tween.tween_property(score_crown, "scale", Vector2.ONE, 0.35) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# Destello: más brillo y un poco más grande, y vuelta a la normalidad.
	# Un "modulate" por encima de 1 aclara el dibujo.
	best_icon.modulate = Color(1.8, 1.8, 1.8)
	best_icon.scale = Vector2.ONE * 1.3
	tween.tween_property(best_icon, "modulate", Color.WHITE, 0.5)
	tween.tween_property(best_icon, "scale", Vector2.ONE, 0.5) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Pone la puntuación de golpe, sin contar ni saltar (al empezar una partida
## o al continuar una guardada).
func jump_to(score: int) -> void:
	if _count_tween != null:
		_count_tween.kill()
	target_score = score
	_set_shown(score)


## Cuenta desde lo que se ve ahora hasta "score" y da el salto. Si ya estaba
## contando, se para y sigue desde el valor que se ve: nunca retrocede.
func _count_to(score: int, gained: int) -> void:
	target_score = score
	if _count_tween != null:
		_count_tween.kill()
	_count_tween = create_tween()
	# tween_method llama a _set_shown con los valores intermedios.
	_count_tween.tween_method(_set_shown, shown_score, score, COUNT_TIME)
	_pop(gained)


func _pop(gained: int) -> void:
	last_pop_scale = 1.0 + clampf(gained / POP_POINTS, POP_MIN, POP_MAX)
	if _pop_tween != null:
		_pop_tween.kill()
	_pop_tween = create_tween()
	_pop_tween.tween_property(score_value, "scale", Vector2.ONE * last_pop_scale, POP_TIME * 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pop_tween.tween_property(score_value, "scale", Vector2.ONE, POP_TIME * 0.6) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _set_shown(value: int) -> void:
	shown_score = value
	score_value.text = str(value)


func _center_pivot() -> void:
	score_value.pivot_offset = score_value.size / 2.0
