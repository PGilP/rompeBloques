## Clase base de todos los tests.
##
## Cada archivo tests/test_*.gd extiende esta clase y define funciones cuyo
## nombre empieza por "test_". El ejecutor (run_tests.gd) crea un objeto nuevo
## para cada test, lo ejecuta y mira si se ha anotado algún fallo.
##
## Ejemplo:
##     extends "res://tests/base_test_case.gd"
##
##     func test_suma() -> void:
##         assert_eq(2 + 2, 4)
##
## Extendemos por ruta (y no por class_name) para que los tests funcionen
## aunque Godot todavía no haya registrado las clases globales del proyecto.
extends RefCounted

## Mensajes de las comprobaciones que han fallado en este test.
var failures: Array[String] = []

## Árbol de escenas, por si un test necesita añadir nodos o esperar frames
## (por ejemplo: await tree.process_frame). Lo rellena el ejecutor.
var tree: SceneTree


## Falla si la condición no es verdadera.
func assert_true(condition: bool, message: String = "") -> void:
	if not condition:
		_fail("se esperaba verdadero", message)


## Falla si la condición no es falsa.
func assert_false(condition: bool, message: String = "") -> void:
	if condition:
		_fail("se esperaba falso", message)


## Falla si los dos valores no son iguales.
func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if actual != expected:
		_fail("se esperaba %s pero se obtuvo %s" % [str(expected), str(actual)], message)


## Falla si dos números decimales se diferencian en más de "tolerance".
## Los decimales casi nunca son exactos, así que no conviene compararlos con ==.
func assert_almost_eq(actual: float, expected: float, tolerance: float, message: String = "") -> void:
	if absf(actual - expected) > tolerance:
		_fail("se esperaba %s ± %s pero se obtuvo %s" % [expected, tolerance, actual], message)


func _fail(reason: String, message: String) -> void:
	failures.append(reason if message.is_empty() else "%s: %s" % [message, reason])
