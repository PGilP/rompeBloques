## Test mínimo para comprobar que el ejecutor de tests funciona.
extends "res://tests/base_test_case.gd"


func test_el_ejecutor_funciona() -> void:
	assert_eq(1 + 1, 2)
	assert_true(true)
