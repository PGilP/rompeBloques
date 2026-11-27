## Tests de RainField: la lluvia de bloques del fondo del menú
## (spec main-menu, "Fondo animado del menú").
extends "res://tests/base_test_case.gd"

const AREA := Vector2(720, 1280)


func test_numero_de_bloques_constante() -> void:
	var field := RainField.new(1)
	field.setup(AREA)
	assert_eq(field.drops.size(), RainField.COUNT)
	# Diez minutos simulados: muchos bloques se reciclan y siguen siendo 12.
	for i in 600 * 60:
		field.step(1.0 / 60.0, AREA)
	assert_eq(field.drops.size(), RainField.COUNT)


func test_todos_los_bloques_bajan() -> void:
	var field := RainField.new(2)
	field.setup(AREA)
	# Se suben todos arriba para que ninguno se recicle en este paso.
	for drop in field.drops:
		drop.position.y = 100.0
	field.step(0.5, AREA)
	for drop in field.drops:
		assert_true(drop.position.y > 100.0, "cada bloque baja")
		assert_true(drop.position.y - 100.0 >= RainField.MIN_SPEED * 0.5 - 0.001, "a su velocidad")


func test_el_que_sale_por_abajo_reaparece_arriba() -> void:
	var field := RainField.new(3)
	field.setup(AREA)
	var drop: RainField.Drop = field.drops[0]
	drop.position.y = AREA.y + drop.size + 1.0
	field.step(0.0, AREA)
	assert_true(drop.position.y < 0.0, "vuelve a entrar por encima del borde superior")
	assert_true(drop.position.x >= 0.0 and drop.position.x <= AREA.x, "dentro del ancho")
	assert_true(drop.family >= 1 and drop.family <= 7, "familia válida")


func test_misma_semilla_misma_lluvia() -> void:
	var a := RainField.new(42)
	var b := RainField.new(42)
	a.setup(AREA)
	b.setup(AREA)
	for i in 300:
		a.step(1.0 / 60.0, AREA)
		b.step(1.0 / 60.0, AREA)
	for i in RainField.COUNT:
		assert_eq(a.drops[i].position, b.drops[i].position)
		assert_eq(a.drops[i].family, b.drops[i].family)


func test_tamanos_y_velocidades_dentro_de_los_limites() -> void:
	var field := RainField.new(7)
	field.setup(AREA)
	for drop in field.drops:
		assert_true(drop.size >= RainField.MIN_SIZE and drop.size <= RainField.MAX_SIZE)
		assert_true(drop.speed >= RainField.MIN_SPEED and drop.speed <= RainField.MAX_SPEED)
