## Lógica pura de la rotación de estilos: elegir el siguiente al azar y
## llevar la cuenta de cuáles están desbloqueados.
##
## No sabe nada de colores ni de nodos: solo maneja identificadores de estilo
## (texto como "neon" o "wood"). Así se puede probar sin abrir ninguna escena.
class_name StyleRotation
extends RefCounted

## Ids de los estilos desbloqueados, en el orden en que se desbloquearon.
var unlocked: Array[String] = []


## Se puede indicar qué estilos están desbloqueados desde el principio.
func _init(initially_unlocked: Array[String] = []) -> void:
	for id in initially_unlocked:
		unlock(id)


## Elige al azar un estilo distinto de "current_id" entre "all_ids".
## Todos los demás tienen la misma probabilidad, estén desbloqueados o no.
## "rng" es el generador de azar; los tests le dan una semilla fija para que
## el resultado sea repetible.
func pick_next(current_id: String, all_ids: Array[String], rng: RandomNumberGenerator) -> String:
	var candidates: Array[String] = []
	for id in all_ids:
		if id != current_id:
			candidates.append(id)
	if candidates.is_empty():
		return current_id
	return candidates[rng.randi_range(0, candidates.size() - 1)]


## Marca un estilo como desbloqueado. Devuelve true solo si es nuevo
## (la primera vez), para que el juego muestre el aviso una única vez.
func unlock(id: String) -> bool:
	if id in unlocked:
		return false
	unlocked.append(id)
	return true


func is_unlocked(id: String) -> bool:
	return id in unlocked
