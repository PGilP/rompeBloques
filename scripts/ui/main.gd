## Contenedor principal de la aplicación: muestra el menú o la partida.
##
## main.tscn es la escena que arranca con F5. No dibuja nada por sí misma:
## instancia scenes/menu.tscn o scenes/game.tscn, y cuando una de ellas pide
## cambiar de pantalla (con una señal) libera la actual y crea la otra.
## Al arrancar carga el perfil guardado (SaveService). Los récords (uno por
## modo) y el interruptor "Girar piezas" viven solo en SaveService: el menú y
## la partida se los piden a él, para no tener varias copias.
class_name Main
extends Control

const MenuScene: PackedScene = preload("res://scenes/menu.tscn")
const GameScene: PackedScene = preload("res://scenes/game.tscn")

## Pantalla que se está mostrando ahora (menú o juego).
var current_screen: Control

## Si ya se ha mostrado el menú con su animación de entrada en esta sesión.
var _intro_played: bool = false

## Zona segura simulada (en píxeles de la ventana) para probar el notch en el PC.
## Vacía = sin simular. En una compilación de depuración, F9 la activa y desactiva.
var simulated_safe_area: Rect2i = Rect2i()

## Márgenes de la zona segura (izquierda, arriba, derecha, abajo) en px del viewport.
var safe_insets: Vector4 = Vector4(0.0, SafeArea.MIN_TOP, 0.0, 0.0)


func _ready() -> void:
	# Si cambia el tamaño de la ventana (o se gira la pantalla), se recalcula la zona segura.
	get_viewport().size_changed.connect(update_safe_area)
	# Lee profile.json y current_game.json (lo dañado se ignora sin fallar).
	SaveService.load_all()
	show_menu()


func show_menu() -> void:
	var menu: MenuController = MenuScene.instantiate()
	# Récord de la combinación marcada en los interruptores del menú.
	menu.best = SaveService.best_for(SaveService.rotation_enabled, SaveService.fantasy_enabled)
	# La entrada completa (el logo que cae) solo al abrir la app; al volver de
	# una partida el menú aparece con un fundido breve.
	menu.intro = not _intro_played
	_intro_played = true
	# "Continuar" solo aparece si hay una partida guardada válida.
	menu.has_saved_game = SaveService.has_saved_game()
	menu.play_pressed.connect(show_game.bind(false))
	menu.continue_pressed.connect(show_game.bind(true))
	_switch_to(menu)


## resume = true restaura la partida guardada ("Continuar"); false empieza una
## nueva y descarta la guardada ("Jugar").
func show_game(resume: bool = false) -> void:
	var game: GameController = GameScene.instantiate()
	# Una partida nueva se juega en los modos de los interruptores. Al
	# continuar, la partida guardada trae sus propios modos y no se usan.
	game.rotation_enabled = SaveService.rotation_enabled
	game.fantasy_enabled = SaveService.fantasy_enabled
	game.resume_saved = resume
	game.menu_requested.connect(_on_menu_requested)
	_switch_to(game)


## Antes de salir de la partida, apuntamos el récord que se alcanzó en el
## récord de su modo.
func _on_menu_requested() -> void:
	if current_screen is GameController:
		var game_state: GameState = (current_screen as GameController).state
		SaveService.update_best(game_state.score.best, game_state.rotation_enabled, game_state.fantasy_enabled)
	show_menu()


## Libera la pantalla anterior y pone la nueva.
func _switch_to(screen: Control) -> void:
	if current_screen != null:
		# Se quita ya del árbol (aunque se borre al final del frame) para que
		# nunca haya dos pantallas a la vez.
		remove_child(current_screen)
		current_screen.queue_free()
	current_screen = screen
	add_child(screen)
	update_safe_area()


# --- Botón atrás de Android ---------------------------------------------------

## Android avisa con NOTIFICATION_WM_GO_BACK_REQUEST cuando el jugador pulsa el
## botón (o hace el gesto) de atrás. Como en project.godot está desactivado
## "quit_on_go_back", Godot NO cierra la app solo: nos toca decidir a nosotros.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		go_back()


## Atrás: primero lo intenta la pantalla activa; si no lo gestiona (el menú),
## se cierra la app. Devuelve true si la pantalla lo gestionó.
func go_back() -> bool:
	if handle_back():
		return true
	quit_app()
	return false


## Envía "atrás" a la pantalla activa. Devuelve true si la pantalla lo gestionó
## (pausa, reanudar, volver al menú) y false si no (el menú). Separado de
## go_back() para poder probarlo sin cerrar la app.
func handle_back() -> bool:
	if current_screen != null and current_screen.has_method("handle_back"):
		return current_screen.handle_back()
	return false


## Cierra la app guardando antes. get_tree().quit() no genera
## NOTIFICATION_WM_CLOSE_REQUEST, así que el guardado se pide a mano.
func quit_app() -> void:
	SaveService.save_now()
	get_tree().quit()


## En el PC no existe el botón atrás: Esc lo simula (solo en compilaciones de
## depuración, no en la exportación web de release). F9 simula un notch.
func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or OS.has_feature("mobile"):
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_ESCAPE:
		go_back()
	elif key.keycode == KEY_F9:
		if simulated_safe_area.size == Vector2i.ZERO:
			# Muesca de 8 % arriba y barra de gestos de 3 % abajo.
			var size: Vector2i = DisplayServer.window_get_size()
			var top: int = int(size.y * 0.08)
			simulated_safe_area = Rect2i(0, top, size.x, size.y - top - int(size.y * 0.03))
		else:
			simulated_safe_area = Rect2i()
		update_safe_area()


# --- Zona segura (notch y esquinas redondeadas) ---------------------------------

## Lee la zona segura, calcula los márgenes y se los pasa a la pantalla activa.
## Las pantallas dibujan su fondo a pantalla completa (por detrás del notch) y
## solo apartan el contenido (marcador, botones, tablero) de las zonas tapadas.
func update_safe_area() -> void:
	var safe := Rect2i()
	var screen_size: Vector2i = DisplayServer.window_get_size()
	if simulated_safe_area.size != Vector2i.ZERO:
		safe = simulated_safe_area
	elif OS.has_feature("mobile"):
		# Solo en móvil: en el PC esta función devuelve el área útil del monitor,
		# que no tiene nada que ver con la ventana del juego.
		safe = DisplayServer.get_display_safe_area()
		screen_size = DisplayServer.screen_get_size()
	safe_insets = SafeArea.compute_margins(safe, screen_size, get_viewport().get_visible_rect().size)
	if current_screen != null and current_screen.has_method("apply_safe_insets"):
		current_screen.apply_safe_insets(safe_insets)
