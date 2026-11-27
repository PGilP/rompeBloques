## Vibración del móvil al eliminar líneas.
##
## Es presentación (habla con el dispositivo), por eso vive en scripts/ui/ y no
## en scripts/logic/. game_controller.gd conecta la señal lines_cleared de
## GameState a on_lines_cleared. Esa señal se emite UNA sola vez por colocación
## y solo si se elimina al menos una fila o columna, así que "una vibración por
## colocación, sin importar cuántas líneas" sale de la propia señal.
class_name Haptics
extends RefCounted

## Duración de la vibración en milisegundos. Empezó en 40, pero en el móvil se
## notaba poco y se subió a 80. Se nota sin molestar y queda por
## debajo del máximo de 100 ms que pide la spec. Si en el móvil se nota poco,
## se puede subir (sin pasar de 100).
const DURATION_MS: int = 80

## La función que vibra de verdad. Es un Callable (una función guardada en una
## variable) para poder sustituirla: los tests ponen una que solo cuenta
## llamadas y así nunca se vibra de verdad ni hace falta un móvil.
## Por defecto llama a _vibrate_device.
var vibrate_fn: Callable = _vibrate_device


## Se conecta a GameState.lines_cleared. Los parámetros (filas y columnas
## eliminadas) no se usan: la vibración es igual con una línea o con varias.
func on_lines_cleared(_rows: Array[int], _cols: Array[int]) -> void:
	vibrate_fn.call()


## Datos de Android cacheados (se resuelven una sola vez, en la primera vibración).
var _android_ready: bool = false  # ya se intentó resolver (haya salido bien o no)
var _vibrator: JavaObject = null  # el servicio Vibrator del sistema
var _effect: JavaObject = null  # el VibrationEffect (80 ms, intensidad por defecto)
var _attributes: JavaObject = null  # VibrationAttributes con categoría MEDIA (Android 13+)


## Vibración real.
##
## En Android NO se usa Input.vibrate_handheld: esa función marca la vibración
## con la categoría TOUCH ("vibración al tocar") y, si el jugador la tiene
## desactivada en los ajustes del móvil, Android la ignora aunque el juego tenga
## el permiso. Por eso se llama directamente al servicio Vibrator de Android con
## la categoría MEDIA (la de juegos y vídeo), que no depende de ese ajuste.
##
## En el resto de plataformas (y en Android si algo falla) se usa
## Input.vibrate_handheld, que ya se adapta a cada una:
##   - Web: usa navigator.vibrate si el navegador lo admite.
##   - Escritorio (PC): no hace nada y no da errores.
func _vibrate_device() -> void:
	if _vibrate_android():
		return
	Input.vibrate_handheld(DURATION_MS)


## Intenta vibrar con el Vibrator de Android. Devuelve true si lo logró y false
## si hay que usar el respaldo (no es Android o falta algo).
## GDScript no tiene try/catch, así que se comprueba cada paso contra null.
func _vibrate_android() -> bool:
	if not OS.has_feature("android"):
		return false
	if not _android_ready:
		_android_ready = true
		_resolve_android()
	if _vibrator == null or _effect == null:
		return false
	if _attributes != null:
		_vibrator.vibrate(_effect, _attributes)
	else:
		# Android 12 o anterior: no existe VibrationAttributes. Sin categoría,
		# esas versiones no aplican el ajuste de "vibración al tocar" igual.
		_vibrator.vibrate(_effect)
	return true


## Prepara los objetos de Java necesarios. Si algo falla, los deja en null y
## _vibrate_android devolverá false (se usará el respaldo).
## Dos herramientas de Godot permiten hablar con la API de Android desde GDScript:
##   - El singleton "AndroidRuntime" da acceso a la actividad y al contexto de la app.
##   - JavaClassWrapper.wrap("clase.java") devuelve un JavaClass: sus métodos
##     estáticos se llaman directamente. Los objetos de Java (JavaObject) se
##     usan igual: objeto.metodo(argumentos).
func _resolve_android() -> void:
	if not Engine.has_singleton("AndroidRuntime"):
		return
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	if runtime == null:
		return
	var context: JavaObject = runtime.getApplicationContext()
	if context == null:
		return
	# "vibrator" es el nombre del servicio (Context.VIBRATOR_SERVICE).
	var vibrator: JavaObject = context.getSystemService("vibrator")
	if vibrator == null:
		return
	var effect_class: JavaClass = JavaClassWrapper.wrap("android.os.VibrationEffect")
	if effect_class == null:
		return
	# -1 es VibrationEffect.DEFAULT_AMPLITUDE (la intensidad por defecto).
	var effect: JavaObject = effect_class.createOneShot(DURATION_MS, -1)
	if effect == null:
		return
	_vibrator = vibrator
	_effect = effect
	# Categoría MEDIA (19 = VibrationAttributes.USAGE_MEDIA). Hace falta ponerla
	# a mano: si la vibración no lleva categoría, Android 13+ trata las cortas
	# (menos de 1 s) como TOUCH y vuelve a anularlas con la "vibración al tocar"
	# desactivada. VibrationAttributes existe desde Android 13; en versiones
	# anteriores queda en null y se vibra sin categoría.
	var attributes_class: JavaClass = JavaClassWrapper.wrap("android.os.VibrationAttributes")
	if attributes_class != null:
		_attributes = attributes_class.createForUsage(19)
