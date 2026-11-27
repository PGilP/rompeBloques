## Ejecutor de tests sin interfaz gráfica (modo headless).
##
## Uso (desde la carpeta del proyecto):
##     C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd
##
## Busca todos los archivos tests/test_*.gd, ejecuta sus funciones test_* y
## termina con código de salida 0 si todo pasa o 1 si algo falla. El código de
## salida permite usarlo desde otros scripts.
##
## Extiende SceneTree porque, al lanzar Godot con --script, el script que se
## ejecuta tiene que ser el "árbol de escenas" principal del programa.
extends SceneTree

const TESTS_DIR: String = "res://tests/"
## Carpeta temporal donde los tests guardan sus archivos de prueba. Está dentro
## de user:// pero aparte: los archivos reales (profile.json y current_game.json)
## nunca se leen ni se tocan.
const TEST_SAVE_DIR: String = "user://_tests/"


## Cuenta los errores que Godot registra (por ejemplo, acceder a algo nulo).
## En GDScript un error de ejecución no detiene el programa: la función se
## corta y sigue todo lo demás. Sin este contador, un test que revienta a
## mitad parecería haber pasado.
class ErrorCounter extends Logger:
	var count: int = 0
	var last_message: String = ""
	# Godot puede registrar errores desde varios hilos; el Mutex evita que dos
	# hilos modifiquen el contador a la vez.
	var _mutex: Mutex = Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		_mutex.lock()
		count += 1
		last_message = "%s (%s:%d)" % [rationale if not rationale.is_empty() else code, file, line]
		_mutex.unlock()


## Godot llama a _initialize() al arrancar el árbol.
func _initialize() -> void:
	_run_all()


func _run_all() -> void:
	var errors := ErrorCounter.new()
	OS.add_logger(errors)

	# El autoload SaveService se busca por nombre: se redirige ANTES de ejecutar
	# nada para que ningún test (ni el autoguardado de la partida) llegue a los
	# archivos reales.
	var save_service: Node = root.get_node("SaveService")
	save_service.use_test_directory(TEST_SAVE_DIR)

	var passed: int = 0
	var failed: int = 0

	for path in _find_test_files():
		print("\n", path)
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			print("  ERROR  no se pudo cargar el archivo (¿error de sintaxis?)")
			failed += 1
			continue

		for method in script.get_script_method_list():
			var test_name: String = method["name"]
			if not test_name.begins_with("test_"):
				continue

			# Cada test empieza con la carpeta de guardado de pruebas vacía.
			save_service.use_test_directory(TEST_SAVE_DIR)

			# Un objeto nuevo por test para que no compartan estado.
			var test_case: Variant = script.new()
			test_case.tree = self
			var errors_before: int = errors.count

			# "await" permite que un test espere frames (es una corrutina).
			# Si el test no espera nada, el await termina al momento.
			await test_case.call(test_name)

			if errors.count > errors_before:
				test_case.failures.append("error de ejecución: " + errors.last_message)

			if test_case.failures.is_empty():
				passed += 1
				print("  OK     ", test_name)
			else:
				failed += 1
				print("  FALLO  ", test_name)
				for failure in test_case.failures:
					print("           - ", failure)

	# Se deja la carpeta de pruebas limpia y se borra.
	save_service.use_test_directory(TEST_SAVE_DIR)
	DirAccess.remove_absolute(TEST_SAVE_DIR)

	print("\n%d tests: %d correctos, %d fallidos" % [passed + failed, passed, failed])
	OS.remove_logger(errors)
	quit(1 if failed > 0 else 0)


## Devuelve las rutas de tests/test_*.gd ordenadas alfabéticamente.
func _find_test_files() -> Array[String]:
	var files: Array[String] = []
	for file_name in DirAccess.get_files_at(TESTS_DIR):
		if file_name.begins_with("test_") and file_name.ends_with(".gd"):
			files.append(TESTS_DIR + file_name)
	files.sort()
	return files
