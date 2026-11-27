## Tests de la lógica de rotación de estilos (spec art-styles): elegir el
## siguiente al azar sin repetir y llevar la cuenta de los desbloqueos.
extends "res://tests/base_test_case.gd"

const IDS: Array[String] = ["neon", "pastel", "pixel", "wood", "jelly"]


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func test_nunca_repite_el_actual() -> void:
	var rotation := StyleRotation.new()
	var rng := _rng(1234)
	var current: String = "neon"
	for i in 500:
		var next: String = rotation.pick_next(current, IDS, rng)
		assert_true(next != current, "repetido en la vuelta %d" % i)
		assert_true(next in IDS, "id desconocido: " + next)
		current = next


func test_con_semilla_fija_salen_los_4_restantes() -> void:
	var rotation := StyleRotation.new()
	var rng := _rng(42)
	var seen: Dictionary = {}
	for i in 200:
		seen[rotation.pick_next("neon", IDS, rng)] = true
	var expected: Array = ["jelly", "pastel", "pixel", "wood"]
	var found: Array = seen.keys()
	found.sort()
	assert_eq(found, expected, "con 200 intentos salen exactamente los otros 4")


func test_misma_semilla_mismo_resultado() -> void:
	var rotation := StyleRotation.new()
	var a := _rng(7)
	var b := _rng(7)
	for i in 20:
		assert_eq(rotation.pick_next("wood", IDS, a), rotation.pick_next("wood", IDS, b))


func test_reparto_aproximadamente_uniforme() -> void:
	var rotation := StyleRotation.new()
	var rng := _rng(99)
	var counts: Dictionary = {}
	for i in 4000:
		var id: String = rotation.pick_next("pixel", IDS, rng)
		counts[id] = counts.get(id, 0) + 1
	for id in ["neon", "pastel", "wood", "jelly"]:
		assert_true(counts[id] > 800 and counts[id] < 1200, "%s salió %d veces" % [id, counts[id]])


func test_unlock_devuelve_true_solo_la_primera_vez() -> void:
	var rotation := StyleRotation.new()
	assert_true(rotation.unlock("wood"), "primera vez")
	assert_false(rotation.unlock("wood"), "segunda vez")
	assert_true(rotation.is_unlocked("wood"))
	assert_false(rotation.is_unlocked("jelly"))


func test_desbloqueados_iniciales() -> void:
	var rotation := StyleRotation.new(["neon"] as Array[String])
	assert_true(rotation.is_unlocked("neon"))
	assert_false(rotation.unlock("neon"), "ya estaba desbloqueado")
	assert_eq(rotation.unlocked.size(), 1)
