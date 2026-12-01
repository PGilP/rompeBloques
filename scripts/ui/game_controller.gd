## Controlador de la pantalla de juego: conecta la lógica con las vistas.
##
## Va en el nodo raíz de game.tscn. Crea el GameState, se lo pasa a las
## vistas y conecta las señales:
##   - GameState avisa de cambios  -> las vistas se repintan.
##   - La bandeja avisa de un soltar -> se pide a GameState que coloque.
##   - Si una colocación vacía el tablero -> StyleManager cambia de estilo.
## Así ni la lógica conoce a las vistas ni las vistas cambian las reglas.
class_name GameController
extends Control

## El jugador quiere volver al menú (desde la pausa o el fin de partida).
## Quien instancia esta pantalla (main.gd) se suscribe y hace el cambio.
signal menu_requested

## Margen mínimo alrededor del contenido (igual que en game.tscn).
const BASE_MARGIN: int = 24
## Aparición de las tarjetas de pausa y fin de partida: duración y escala de
## partida del zoom.
const CARD_TIME: float = 0.2
const CARD_START_SCALE: float = 0.9
## Lo que tarda la puntuación final en contar desde 0 en el fin de partida.
const FINAL_COUNT_TIME: float = 0.8

# @onready: la variable se rellena justo antes de _ready(), cuando los nodos
# hijos ya existen. "$Ruta/Al/Nodo" busca un nodo hijo por su ruta.
@onready var board_view: BoardView = $Margin/Layout/BoardArea/BoardView
@onready var tray_view: TrayView = $Margin/Layout/TrayArea/TrayView
@onready var hud_view: HudView = $Margin/Layout/Hud
@onready var effects_layer: EffectsLayer = $EffectsLayer
@onready var transition: StyleTransition = $TransitionLayer
@onready var game_over_layer: Control = $GameOverLayer
@onready var play_again_button: Button = %PlayAgainButton
@onready var game_over_card: Control = %GameOverCard
@onready var final_crown: IconView = %FinalCrown
@onready var final_score_label: Label = %FinalScoreLabel
@onready var final_best_label: Label = %FinalBestLabel
@onready var new_best_label: Label = %NewBestLabel
@onready var game_over_menu_button: Button = %MenuButton
@onready var pause_button: Button = %PauseButton
@onready var pause_layer: Control = %PauseLayer
@onready var resume_button: Button = %ResumeButton
@onready var exit_button: Button = %ExitButton
@onready var first_time_layer: FirstTimeLayer = %FirstTimeLayer
@onready var legend_button: Button = %LegendButton
@onready var pause_card: Control = %PauseCard
@onready var pause_score_label: Label = %PauseScoreLabel

## Leyenda del modo fantasía, encima de la pausa (se crea en _ready).
var legend: FantasyLegend

## Modo de la partida nueva: false = clásico, true = con giro. Lo fija main.gd
## (desde el interruptor del menú) antes de añadir la pantalla al árbol. Al
## continuar una partida guardada no se usa: manda el modo de la partida.
var rotation_enabled: bool = false

## Modo fantasía de la partida nueva (desde el otro interruptor del menú). Al
## continuar no se usa: manda el modo de la partida guardada.
var fantasy_enabled: bool = false

## true = al abrir la pantalla se restaura la partida guardada ("Continuar").
## false = partida nueva ("Jugar"). Lo fija main.gd antes de añadirla al árbol.
var resume_saved: bool = false

var state: GameState

## Vibración al eliminar líneas. Es público para que los tests puedan
## sustituir su vibrate_fn por un contador.
var haptics: Haptics = Haptics.new()


func _ready() -> void:
	state = GameState.new()
	state.rotation_enabled = rotation_enabled
	state.fantasy_enabled = fantasy_enabled
	# Cada combinación de modos tiene su récord; se usa el de la partida.
	state.score.best = SaveService.best_for(rotation_enabled, fantasy_enabled)
	# SaveService vigila la partida: la guarda tras cada colocación y la borra
	# al terminar.
	SaveService.attach(state)

	board_view.board = state.board
	tray_view.state = state
	tray_view.board_view = board_view
	# Al soltar una pieza, la bandeja llama directamente a place_from_tray.
	# Si devuelve false (jugada inválida), la bandeja devuelve la pieza a su hueco.
	tray_view.place_piece = state.place_from_tray
	effects_layer.board_view = board_view

	state.board_changed.connect(board_view.queue_redraw)
	# Al cambiar el tablero, la bandeja revisa qué piezas caben (atenuado).
	state.board_changed.connect(tray_view.refresh)
	state.tray_changed.connect(tray_view.refresh)
	state.score_changed.connect(hud_view.show_score)
	state.placed.connect(effects_layer.play_placement)
	# lines_cleared se emite una sola vez por colocación y solo si hay líneas:
	# justo cuando toca vibrar (una vez, sin importar cuántas líneas sean).
	state.lines_cleared.connect(haptics.on_lines_cleared)
	# Esta conexión va después de la de los efectos: así los efectos de la
	# colocación se crean con los colores del estilo que había.
	state.placed.connect(_on_placed)
	state.game_over.connect(_on_game_over)
	# El tamaño de las piezas de la bandeja depende del tamaño del tablero.
	board_view.resized.connect(tray_view.refresh)
	play_again_button.pressed.connect(start_new_game)
	game_over_menu_button.pressed.connect(_on_menu_pressed)
	pause_button.pressed.connect(pause_game)
	resume_button.pressed.connect(resume_game)
	exit_button.pressed.connect(_on_menu_pressed)
	# Cuando un estilo se desbloquea por primera vez, se avisa con un texto.
	StyleManager.style_unlocked.connect(effects_layer.show_new_style)
	# Modo fantasía: cada vez que cambian el tablero o la bandeja se mira si ha
	# aparecido algo por primera vez (CONNECT_DEFERRED: se mira al final del
	# frame, cuando la jugada ya está entera).
	state.board_changed.connect(_check_first_time, CONNECT_DEFERRED)
	state.tray_changed.connect(_check_first_time, CONNECT_DEFERRED)
	first_time_layer.all_closed.connect(_on_cards_closed)
	# La leyenda es hija de la capa de pausa: se ve encima de ella y funciona
	# con el juego parado. Al cerrarla, la pausa sigue abierta debajo.
	legend = FantasyLegend.new()
	pause_layer.add_child(legend)
	legend_button.pressed.connect(legend.open)
	# Las tarjetas crecen desde su centro en la animación de aparición.
	pause_card.resized.connect(func() -> void: pause_card.pivot_offset = pause_card.size / 2.0)
	game_over_card.resized.connect(func() -> void: game_over_card.pivot_offset = game_over_card.size / 2.0)

	# Antes de cargar se pone el récord del clásico: las partidas guardadas
	# antes de existir el modo con giro (las únicas a las que les pueden faltar
	# datos que se rellenan con el récord) son siempre del modo clásico.
	if resume_saved:
		state.score.best = SaveService.best_for(false)
	if resume_saved and SaveService.load_game(state):
		# Partida restaurada en el modo en que se empezó, sea cual sea el
		# interruptor del menú. Ya se sabe su modo: se pone el récord de ese
		# modo (nunca por debajo de los puntos) y se avisa al marcador.
		var saved_best: int = SaveService.best_for(state.rotation_enabled, state.fantasy_enabled)
		state.score.best = maxi(saved_best, state.score.score)
		# La puntuación guardada se pone de golpe: no se "gana" al continuar.
		# Si ya igualaba el récord guardado, se batió: la corona sale ya.
		hud_view.jump_to(state.score.score)
		hud_view.begin(saved_best, state.score.score)
		state.score_changed.emit(state.score.score, state.score.best, state.score.streak)
		tray_view.enabled = true
		_sync_fantasy()
	else:
		# Si no se ha podido continuar, la partida nueva usa el modo y el
		# récord elegidos en el menú.
		state.rotation_enabled = rotation_enabled
		state.fantasy_enabled = fantasy_enabled
		state.score.best = SaveService.best_for(rotation_enabled, fantasy_enabled)
		# Sin partida guardada (o dañada): se empieza una nueva.
		start_new_game()


## Si la pantalla se cierra estando en pausa, hay que reanudar el árbol:
## la pausa es global y el menú no debe heredarla.
func _exit_tree() -> void:
	if get_tree() != null:
		get_tree().paused = false
	SaveService.detach()


func start_new_game() -> void:
	game_over_layer.hide()
	tray_view.enabled = true
	# Empezar de cero descarta la partida guardada ("Jugar").
	SaveService.delete_game()
	# Cada partida empieza con el estilo elegido en el menú (aunque la
	# anterior hubiera cambiado de estilo al vaciar el tablero).
	StyleManager.apply_selected()
	state.new_game()
	# El marcador apunta el récord de antes de jugar: batirlo saca la corona.
	hud_view.begin(state.score.best)
	_sync_fantasy()


## Busca en la partida criaturas, hechizos y runas que el jugador aún no ha
## visto nunca, y les saca su tarjeta. Se apuntan como vistas en el perfil en
## cuanto salen, para que no se repitan (ni en esta partida ni en otras).
func _check_first_time() -> void:
	if state.fantasy == null or state.is_over:
		return
	var present: Array[String] = []
	for cell in state.fantasy.creatures:
		present.append(state.fantasy.creatures[cell]["type"])
	if not state.fantasy.spell.is_empty():
		present.append(state.fantasy.spell)
	for cell in state.fantasy.runes:
		present.append(state.fantasy.runes[cell])
	for slot_rune in state.fantasy.tray_runes:
		if not slot_rune.is_empty():
			present.append(slot_rune["type"])
	var shown_any: bool = false
	for id in present:
		if id in SaveService.fantasy_seen:
			continue
		SaveService.fantasy_seen.append(id)
		first_time_layer.show_card(id)
		shown_any = true
	if shown_any:
		SaveService.save_profile()
		# Mientras haya tarjetas, la bandeja no responde.
		tray_view.enabled = false


## Se han cerrado las tarjetas: la bandeja vuelve a responder (si la partida sigue).
func _on_cards_closed() -> void:
	tray_view.enabled = not state.is_over


## Pasa a las vistas la capa de fantasía de la partida (o null si no es de
## fantasía). Hace falta tras empezar o continuar una partida, porque la capa
## se crea de nuevo en cada partida.
func _sync_fantasy() -> void:
	board_view.fantasy = state.fantasy
	# El botón "Leyenda" de la pausa solo tiene sentido en fantasía.
	legend_button.visible = state.fantasy != null


## Detiene la partida y muestra la tarjeta de pausa con la puntuación.
func pause_game() -> void:
	# paused = true congela todos los nodos salvo los de proceso "Always"
	# (la capa de pausa), de modo que ni se arrastran piezas ni corren tweens.
	get_tree().paused = true
	pause_score_label.text = str(state.score.score)
	_show_card(pause_layer, pause_card)


## Muestra una capa (pausa o fin de partida) con su tarjeta apareciendo con un
## fundido y un pequeño zoom desde CARD_START_SCALE. El Tween se crea desde la
## propia capa: así corre aunque el juego esté en pausa si la capa es "Always".
func _show_card(layer: Control, card: Control) -> void:
	layer.show()
	layer.modulate.a = 0.0
	card.scale = Vector2.ONE * CARD_START_SCALE
	var tween := layer.create_tween().set_parallel(true)
	tween.tween_property(layer, "modulate:a", 1.0, CARD_TIME)
	tween.tween_property(card, "scale", Vector2.ONE, CARD_TIME) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func resume_game() -> void:
	pause_layer.hide()
	get_tree().paused = false


func _on_menu_pressed() -> void:
	# Al salir al menú se guarda la partida (si no ha terminado) para "Continuar".
	SaveService.save_game(state)
	get_tree().paused = false
	menu_requested.emit()


## Una colocación ha dejado el tablero vacío: cambio de estilo con transición.
func _on_placed(result: Dictionary) -> void:
	if not result["board_empty"]:
		return
	transition.capture()           # foto de lo que se ve ahora...
	StyleManager.advance_style()   # ...cambia el estilo (y desbloquea)...
	transition.play()              # ...y la foto se desvanece sobre el nuevo.


## Tarjeta de fin de partida: la puntuación cuenta desde 0 hasta la final y,
## si es nuevo récord, la corona cae sobre el récord con un destello.
func _on_game_over(score: int, best: int, is_new_best: bool) -> void:
	tray_view.enabled = false
	final_best_label.text = str(best)
	new_best_label.visible = is_new_best
	final_crown.modulate = Color.WHITE
	final_crown.scale = Vector2.ONE
	_show_card(game_over_layer, game_over_card)
	var tween := game_over_layer.create_tween()
	final_score_label.text = "0"
	# tween_method llama a la función con los valores intermedios (enteros).
	tween.tween_method(func(value: int) -> void: final_score_label.text = str(value),
		0, score, FINAL_COUNT_TIME).set_delay(CARD_TIME)
	if is_new_best:
		# La corona cae grande y brillante (modulate por encima de 1 aclara)
		# y se asienta con un rebote cuando la puntuación termina de contar.
		final_crown.pivot_offset = final_crown.custom_minimum_size / 2.0
		final_crown.scale = Vector2.ONE * 2.5
		final_crown.modulate = Color(1, 1, 1, 0)
		# Va a la vez que la cuenta (otro Tween), justo tras aparecer la tarjeta.
		var crown_tween := game_over_layer.create_tween()
		crown_tween.tween_interval(CARD_TIME)
		crown_tween.tween_property(final_crown, "modulate", Color(2, 2, 2, 1), 0.15)
		crown_tween.tween_property(final_crown, "scale", Vector2.ONE, 0.45) \
			.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		crown_tween.tween_property(final_crown, "modulate", Color.WHITE, 0.3)


## Botón atrás de Android (o Esc en el PC). Devuelve true si lo gestiona:
##   - fin de partida -> vuelve al menú
##   - leyenda abierta -> la cierra (la pausa sigue abierta)
##   - pausa abierta  -> la cierra y la partida sigue
##   - partida        -> abre la pausa (la app no se cierra)
func handle_back() -> bool:
	if game_over_layer.visible:
		_on_menu_pressed()
	elif legend.visible:
		legend.close()
	elif pause_layer.visible:
		resume_game()
	else:
		pause_game()
	return true


## Aparta el marcador, el tablero y la bandeja del notch y las esquinas
## redondeadas. Los márgenes base de game.tscn (24 px) son un mínimo: solo
## crecen si la zona segura lo exige. El fondo no se toca. insets =
## (izquierda, arriba, derecha, abajo) en px. Lo llama main.gd.
func apply_safe_insets(insets: Vector4) -> void:
	var margin: MarginContainer = $Margin
	margin.add_theme_constant_override("margin_left", maxi(BASE_MARGIN, ceili(insets.x)))
	margin.add_theme_constant_override("margin_top", maxi(BASE_MARGIN, ceili(insets.y)))
	margin.add_theme_constant_override("margin_right", maxi(BASE_MARGIN, ceili(insets.z)))
	margin.add_theme_constant_override("margin_bottom", maxi(BASE_MARGIN, ceili(insets.w)))
