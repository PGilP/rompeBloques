## SaveService: guarda y carga el perfil del jugador y la partida en curso.
##
## Es un autoload (como StyleManager): Godot lo crea al arrancar y se puede usar
## desde cualquier script escribiendo SaveService. Se registra en project.godot
## DESPUÉS de StyleManager porque lo necesita.
##
## Maneja dos archivos JSON dentro de "user://":
##   - profile.json       -> récords (clásico y con giro), interruptor "Girar
##                           piezas", estilos desbloqueados y estilo elegido.
##   - current_game.json  -> la partida a medias (tablero, bandeja, puntos...).
## Están separados a propósito: si uno se daña, el otro sigue funcionando.
##
## "user://" es la carpeta de datos privada de la app, la única donde se puede
## escribir en cualquier plataforma (el proyecto en "res://" es de solo lectura
## en el móvil). En Windows es %APPDATA%\Godot\app_userdata\RompeBloques\; en la
## versión web Godot la guarda en el almacenamiento del navegador (IndexedDB).
##
## No tiene class_name: el nombre global ya es "SaveService" (el del autoload).
extends Node

## Versión del formato del perfil (ver GameState.SAVE_VERSION para la partida).
const SAVE_VERSION: int = 1
const PROFILE_FILE: String = "profile.json"
const GAME_FILE: String = "current_game.json"

## Carpeta donde se guardan los archivos. Los tests la cambian a una carpeta
## temporal con use_test_directory() para no tocar nunca el perfil real.
var base_dir: String = "user://"

## Récord del modo clásico. En el JSON se sigue llamando "best", como antes de
## existir el modo con giro: así los perfiles antiguos se leen sin cambios.
var best: int = 0

## Récord del modo con giro.
var best_rotation: int = 0

## Posición del interruptor "Girar piezas" del menú (true = modo con giro).
var rotation_enabled: bool = false

## ¿Hay una partida guardada y válida? (la comprueba load_all y se mantiene al día)
var _has_saved_game: bool = false

## La partida que está en juego ahora (la registra GameController con attach()).
var _active_state: GameState


func _ready() -> void:
	# Cuando el jugador cambia el estilo elegido o se desbloquea uno, el perfil
	# se escribe solo. NO se lee nada del disco aquí: lo hace main.gd con
	# load_all(), para que los tests puedan elegir la carpeta antes.
	StyleManager.profile_changed.connect(save_profile)


# --- Rutas -------------------------------------------------------------------

func profile_path() -> String:
	return base_dir.path_join(PROFILE_FILE)


func game_path() -> String:
	return base_dir.path_join(GAME_FILE)


# --- Lectura y escritura segura de JSON ---------------------------------------

## Escribe "data" como JSON en "path" de forma segura. Primero escribe en
## "<archivo>.tmp" y solo cuando está completo lo renombra al nombre definitivo.
## Así, si el sistema mata la app a mitad de escritura, el archivo anterior
## sigue intacto en vez de quedar a medias y corrupto. Devuelve si tuvo éxito.
func write_json(path: String, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var tmp_path: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	# rename_absolute no siempre sobrescribe en todos los sistemas, así que si
	# ya existe una versión anterior se borra justo antes de renombrar.
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	return DirAccess.rename_absolute(tmp_path, path) == OK


## Recupera una escritura que se quedó a un paso de terminar. write_json borra
## el archivo viejo justo antes de renombrar el .tmp; si la app muere en ese
## instante, queda solo el .tmp. Como el archivo viejo solo se borra cuando el
## .tmp ya está escrito y cerrado, ese .tmp está completo y se puede usar.
## (Si estuviera a medias, por ejemplo en la primera escritura, no sería JSON
## válido y read_json lo trataría como "no hay datos", igual que antes.)
func _recover_tmp(path: String) -> void:
	var tmp_path: String = path + ".tmp"
	if not FileAccess.file_exists(path) and FileAccess.file_exists(tmp_path):
		DirAccess.rename_absolute(tmp_path, path)


## Lee un JSON y devuelve su Dictionary, o null si el archivo no existe, no se
## puede leer, no es JSON válido o no contiene un objeto. Nunca falla: un
## archivo dañado simplemente cuenta como "no hay datos".
func read_json(path: String) -> Variant:
	_recover_tmp(path)
	if not FileAccess.file_exists(path):
		return null
	var text: String = FileAccess.get_file_as_string(path)
	# Se usa un objeto JSON (y no JSON.parse_string) para recibir solo el código
	# de error sin que Godot escriba mensajes de error en la consola.
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		return null
	if typeof(json.data) != TYPE_DICTIONARY:
		return null
	return json.data


# --- Carga al arrancar -------------------------------------------------------

## Carga perfil y partida guardada. main.gd lo llama una vez al arrancar.
## Nunca falla: lo que esté dañado se ignora y se usan los valores por defecto.
func load_all() -> void:
	load_profile()
	_check_saved_game()


## Carga el perfil. Devuelve false (y deja los récords a 0, el interruptor de
## giro apagado y solo Neón) si no existe o es inválido. Se validan los récords
## y el interruptor ANTES de aplicar los estilos para que un perfil dañado no
## se aplique a medias.
##
## "best_rotation" y "rotation_enabled" son opcionales: los perfiles guardados
## antes de existir el modo con giro no los tienen, y se leen con 0 y false.
## Si están, tienen que ser válidos; si no, el perfil entero se descarta.
func load_profile() -> bool:
	best = 0
	best_rotation = 0
	rotation_enabled = false
	var data: Variant = read_json(profile_path())
	if data == null:
		return false
	var saved_best: int = ScoreModel.parse_count(data.get("best"))
	if ScoreModel.parse_count(data.get("version")) != SAVE_VERSION or saved_best < 0:
		return false
	var saved_best_rotation: int = ScoreModel.parse_count(data.get("best_rotation", 0))
	if saved_best_rotation < 0:
		return false
	var saved_rotation_enabled: Variant = data.get("rotation_enabled", false)
	if typeof(saved_rotation_enabled) != TYPE_BOOL:
		return false
	if not StyleManager.from_dict(data):
		return false
	best = saved_best
	best_rotation = saved_best_rotation
	rotation_enabled = saved_rotation_enabled
	# El menú se abre con el estilo elegido, no con el de la última partida.
	StyleManager.apply_selected()
	return true


## Mira si current_game.json es una partida válida. Si está dañada la borra,
## para no ofrecer "Continuar" sobre algo que fallaría después.
func _check_saved_game() -> void:
	_has_saved_game = false
	_recover_tmp(game_path())
	if not FileAccess.file_exists(game_path()):
		return
	# Se prueba a cargarla en un GameState de usar y tirar: si valida, es buena.
	var scratch: GameState = GameState.new()
	if _read_game_into(scratch, false):
		_has_saved_game = true
	else:
		delete_game()


# --- Perfil ------------------------------------------------------------------

## Escribe el perfil: récords, interruptor de giro, estilos desbloqueados y
## estilo elegido.
func save_profile() -> bool:
	var styles: Dictionary = StyleManager.to_dict()
	return write_json(profile_path(), {
		"version": SAVE_VERSION,
		"best": best,
		"best_rotation": best_rotation,
		"rotation_enabled": rotation_enabled,
		"unlocked": styles["unlocked"],
		"selected_start": styles["selected_start"],
	})


## Récord de un modo: rotation = false es el clásico y true el modo con giro.
func best_for(rotation: bool) -> int:
	return best_rotation if rotation else best


## Apunta un récord nuevo en el modo indicado (si es mayor que el guardado de
## ese modo) y guarda el perfil. El récord del otro modo no se toca.
func update_best(value: int, rotation: bool = false) -> void:
	if value <= best_for(rotation):
		return
	if rotation:
		best_rotation = value
	else:
		best = value
	save_profile()


# --- Partida en curso --------------------------------------------------------

func has_saved_game() -> bool:
	return _has_saved_game


## Guarda la partida y el estilo actual. Una partida terminada no se guarda.
func save_game(state: GameState) -> bool:
	if state.is_over:
		return false
	var data: Dictionary = state.to_dict()
	data["style"] = StyleManager.current.id
	if write_json(game_path(), data):
		_has_saved_game = true
		return true
	return false


## Restaura la partida guardada en "state" y pone el estilo que tenía.
## Devuelve false, sin cambiar nada, si no hay partida o es inválida.
func load_game(state: GameState) -> bool:
	return _read_game_into(state, true)


## Borra la partida guardada (fin de partida, o "Jugar" para empezar de cero).
func delete_game() -> void:
	DirAccess.remove_absolute(game_path())
	DirAccess.remove_absolute(game_path() + ".tmp")
	_has_saved_game = false


func _read_game_into(state: GameState, apply_style: bool) -> bool:
	var data: Variant = read_json(game_path())
	if data == null:
		return false
	# El estilo se comprueba antes de tocar el estado, para no restaurar a medias.
	var style_id: Variant = data.get("style")
	if typeof(style_id) != TYPE_STRING or StyleManager.get_style(style_id) == null:
		return false
	if not state.from_dict(data):
		return false
	if apply_style:
		StyleManager.set_current_by_id(style_id)
	return true


# --- Autoguardado durante la partida -----------------------------------------

## GameController llama a esto al crear la partida: a partir de aquí se guarda
## sola tras cada colocación y se borra al terminar.
func attach(state: GameState) -> void:
	detach()
	_active_state = state
	state.turn_finished.connect(_on_turn_finished)
	state.game_over.connect(_on_game_over)


## Deja de vigilar la partida (al salir de la pantalla de juego).
func detach() -> void:
	if _active_state == null:
		return
	_active_state.turn_finished.disconnect(_on_turn_finished)
	_active_state.game_over.disconnect(_on_game_over)
	_active_state = null


## Una colocación ha terminado de procesarse: es el momento de guardar.
## (No se usa la señal "placed": se emite antes de vaciar el hueco de la
## bandeja y se guardaría la pieza ya colocada como si siguiera ahí.)
func _on_turn_finished() -> void:
	update_best(_active_state.score.best, _active_state.rotation_enabled)
	save_game(_active_state)


## La partida ha terminado: se apunta el récord y se borra la partida guardada.
func _on_game_over(_score: int, game_best: int, _is_new_best: bool) -> void:
	update_best(game_best, _active_state.rotation_enabled)
	delete_game()


## Guarda ahora mismo todo lo que haya en juego.
func save_now() -> void:
	if _active_state != null:
		update_best(_active_state.score.best, _active_state.rotation_enabled)
		save_game(_active_state)
	save_profile()


# --- Notificaciones del sistema ----------------------------------------------

## Godot avisa a todos los nodos de ciertos eventos del sistema con
## _notification(). Los que nos importan:
##   - NOTIFICATION_APPLICATION_PAUSED: Android manda la app a segundo plano
##     (llamada, cambio de app...). Puede que el sistema la cierre después sin
##     más aviso, así que es el último momento seguro para guardar.
##   - NOTIFICATION_WM_CLOSE_REQUEST: se cierra la ventana en el PC.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_now()


# --- Solo para tests ---------------------------------------------------------

## Apunta el servicio a una carpeta temporal, la vacía y reinicia el estado en
## memoria. Los tests lo usan (el ejecutor lo llama antes de cada test) para no
## leer ni sobrescribir nunca el perfil real del jugador en "user://".
func use_test_directory(dir: String) -> void:
	detach()
	base_dir = dir
	best = 0
	best_rotation = 0
	rotation_enabled = false
	_has_saved_game = false
	DirAccess.make_dir_recursive_absolute(dir)
	for file_name in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(file_name))
