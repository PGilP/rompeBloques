## Controlador del menú principal: nombre, récord, botón Jugar, interruptores
## "Girar piezas" y "Modo fantasía" y selector del estilo con el que empiezan
## las partidas.
##
## Los dos interruptores eligen el modo de las partidas nuevas y se combinan
## libremente (clásico, con giro, fantasía y fantasía con giro). Su posición se
## guarda en el perfil (SaveService.rotation_enabled y fantasy_enabled) y el
## récord mostrado es siempre el de la combinación marcada.
##
## Solo muestra y avisa: no sabe cómo se arranca una partida. Cuando se pulsa
## "Jugar" o "Continuar" emite una señal y quien lo instanció (main.gd) cambia
## de pantalla.
class_name MenuController
extends Control

## El jugador pulsó "Jugar".
signal play_pressed
## El jugador pulsó "Continuar" (solo existe si hay una partida guardada).
signal continue_pressed

## Animación de entrada al abrir la app: cada letra del logo tarda LETTER_FALL
## segundos en caer y empieza LETTER_DELAY segundos después de la anterior.
const LETTER_DELAY: float = 0.05
const LETTER_FALL: float = 0.35
## Duración total de la entrada (la última letra es la que más tarda).
const INTRO_DURATION: float = LETTER_DELAY * (MenuLogo.LETTERS - 1) + LETTER_FALL
## Desde qué altura (píxeles por encima de su sitio) caen las letras.
const LETTER_DROP: float = 700.0
## Fundido del resto del contenido en la entrada: retraso y duración.
const CONTENT_FADE_DELAY: float = 0.2
const CONTENT_FADE: float = 0.3
## Fundido breve al volver al menú desde una partida.
const RETURN_FADE: float = 0.2
## "Respiración" del botón Jugar: escala máxima y duración de un ciclo completo.
const BREATH_SCALE: float = 1.04
const BREATH_PERIOD: float = 1.2

@onready var logo: MenuLogo = %Logo
@onready var best_label: Label = %BestLabel
@onready var continue_button: Button = %ContinueButton
@onready var play_button: Button = %PlayButton
@onready var rotation_switch: CheckButton = %RotationSwitch
@onready var fantasy_switch: CheckButton = %FantasySwitch
@onready var legend_button: Button = %LegendButton

## Leyenda del modo fantasía (se crea por código en _ready).
var legend: FantasyLegend
@onready var style_grid: GridContainer = %StyleGrid
## Título del selector, con el nombre del estilo elegido (las muestras ya no
## llevan el nombre debajo, para que quepan las 5 en una fila).
@onready var style_caption: Label = %StyleCaption

## Récord a mostrar (el de la combinación marcada en los interruptores). Lo
## fija main.gd antes de añadir la pantalla al árbol, y cambia al moverlos.
var best: int = 0
## Si hay partida guardada. También lo fija main.gd antes de añadir la pantalla.
var has_saved_game: bool = false
## true solo la primera vez que se abre el menú en esta sesión de la app: hace
## la entrada completa (logo que cae). Lo fija main.gd, como "best".
var intro: bool = false

var _swatches: Array[StyleSwatch] = []


func _ready() -> void:
	# Al abrir el menú se ve el estilo seleccionado (la partida pudo haber
	# cambiado el estilo al vaciar el tablero).
	StyleManager.apply_selected()
	best_label.text = str(best)
	play_button.pressed.connect(play_pressed.emit)
	# El interruptor arranca como se dejó la última vez. set_pressed_no_signal
	# lo cambia sin emitir "toggled", para no guardar el perfil al abrir.
	rotation_switch.set_pressed_no_signal(SaveService.rotation_enabled)
	rotation_switch.toggled.connect(_on_rotation_toggled)
	fantasy_switch.set_pressed_no_signal(SaveService.fantasy_enabled)
	fantasy_switch.toggled.connect(_on_fantasy_toggled)
	# La leyenda va encima de todo el menú y se abre con su botón.
	legend = FantasyLegend.new()
	add_child(legend)
	legend_button.pressed.connect(legend.open)
	# La leyenda solo habla de las casillas del modo fantasía, así que su botón
	# solo se ve con ese modo activado. Como "Continuar", oculto no deja hueco.
	legend_button.visible = SaveService.fantasy_enabled
	# El botón "Continuar" está oculto salvo que haya una partida guardada.
	# Un nodo oculto no ocupa sitio en el VBoxContainer, así que el resto del
	# menú no deja ningún hueco.
	continue_button.visible = has_saved_game
	continue_button.pressed.connect(continue_pressed.emit)

	# Una casilla por estilo, en el orden del catálogo.
	for style in StyleManager.all_styles():
		var swatch := StyleSwatch.new()
		swatch.style = style
		swatch.chosen.connect(_on_style_chosen)
		style_grid.add_child(swatch)
		_swatches.append(swatch)
	# El título se rehace al cambiar de estilo: cambia el nombre y, en Pixel
	# art, pasa a mayúsculas.
	StyleManager.style_changed.connect(_update_caption.unbind(1))
	_update_caption()

	_play_entrance()
	_start_breathing()


## El botón Jugar crece y decrece suavemente en bucle para invitar a pulsarlo.
## "scale" en un Control solo cambia cómo se dibuja: el VBoxContainer sigue
## colocando a todos como si midiera lo mismo, así que nada se mueve.
## pivot_offset es el punto desde el que crece: el centro del botón.
func _start_breathing() -> void:
	play_button.resized.connect(_center_play_pivot)
	_center_play_pivot()
	var tween := create_tween().set_loops()   # set_loops() sin número = para siempre
	tween.tween_property(play_button, "scale", Vector2.ONE * BREATH_SCALE, BREATH_PERIOD / 2.0) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(play_button, "scale", Vector2.ONE, BREATH_PERIOD / 2.0) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _center_play_pivot() -> void:
	play_button.pivot_offset = play_button.size / 2.0


## Animación al aparecer el menú. Un Tween cambia propiedades poco a poco
## (aquí, la transparencia y la caída de las letras). Solo toca cómo se ve,
## nunca "disabled" ni "mouse_filter": un botón transparente sigue recibiendo
## toques, así que se puede pulsar "Jugar" antes de que termine.
## create_tween() ata el Tween a este nodo: si el menú se libera, se para solo.
func _play_entrance() -> void:
	var tween := create_tween()
	if not intro:
		# Vuelta desde una partida: solo un fundido breve de todo el menú.
		modulate.a = 0.0
		tween.tween_property(self, "modulate:a", 1.0, RETURN_FADE)
		return
	# Primera vez: las animaciones van en paralelo, cada una con su retraso.
	tween.set_parallel(true)
	for i in MenuLogo.LETTERS:
		logo.set_drop(i, -LETTER_DROP)
		# tween_method llama a la función con el valor intermedio en cada frame.
		# TRANS_BACK + EASE_OUT pasa un poco del final y vuelve: el rebote.
		tween.tween_method(func(value: float) -> void: logo.set_drop(i, value),
			-LETTER_DROP, 0.0, LETTER_FALL) \
			.set_delay(LETTER_DELAY * i) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# El resto del contenido (récord, botones y selector) aparece con un fundido.
	for child in logo.get_parent().get_children():
		if child == logo:
			continue
		var item := child as CanvasItem
		item.modulate.a = 0.0
		tween.tween_property(item, "modulate:a", 1.0, CONTENT_FADE).set_delay(CONTENT_FADE_DELAY)


## Casillas del selector (los tests las usan para tocarlas).
func swatches() -> Array[StyleSwatch]:
	return _swatches


## Se ha tocado una casilla. select_start rechaza los estilos bloqueados, así
## que tocar un candado no cambia nada.
func _on_style_chosen(style_id: String) -> void:
	if StyleManager.select_start(style_id):
		for swatch in _swatches:
			swatch.refresh()
		_update_caption()


## Pone en el título del selector el nombre del estilo elegido para empezar.
func _update_caption() -> void:
	var name_text: String = StyleManager.selected_start.display_name
	style_caption.text = StyleManager.current.format_text("Estilo inicial: %s" % name_text)


## Se ha movido el interruptor "Girar piezas": se guarda en el perfil y se
## muestra el récord de la combinación elegida. No afecta a la partida
## guardada: "Continuar" la reanuda en el modo en que se empezó.
func _on_rotation_toggled(enabled: bool) -> void:
	SaveService.rotation_enabled = enabled
	_mode_changed()


## Se ha movido el interruptor "Modo fantasía" (igual que el de giro).
func _on_fantasy_toggled(enabled: bool) -> void:
	SaveService.fantasy_enabled = enabled
	# El botón "Leyenda" aparece o desaparece al momento con el interruptor.
	legend_button.visible = enabled
	_mode_changed()


## Guarda el perfil y muestra el récord de la combinación de modos marcada.
func _mode_changed() -> void:
	SaveService.save_profile()
	best = SaveService.best_for(SaveService.rotation_enabled, SaveService.fantasy_enabled)
	best_label.text = str(best)


## Botón atrás de Android (o Esc en el PC): si la leyenda está abierta, la
## cierra. Si no, en el menú no hay nada que cerrar ni volver, así que
## devolvemos false = "no lo gestiono" y main.gd cierra la app.
func handle_back() -> bool:
	if legend.visible:
		legend.close()
		return true
	return false


## Aparta el contenido del notch y las esquinas redondeadas. El fondo
## (Background) no se toca: sigue ocupando toda la pantalla. insets =
## (izquierda, arriba, derecha, abajo) en px. Lo llama main.gd.
func apply_safe_insets(insets: Vector4) -> void:
	var center: Control = $Center
	# Los offsets mueven los bordes del CenterContainer hacia dentro; el
	# contenido se centra en lo que queda.
	center.offset_left = insets.x
	center.offset_top = insets.y
	center.offset_right = -insets.z
	center.offset_bottom = -insets.w
