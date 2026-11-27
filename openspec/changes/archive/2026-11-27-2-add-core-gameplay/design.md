# Design

## Context

Existe la escena `main.tscn` con las zonas `HudArea`, `BoardArea` y `TrayArea`, y `board_view.gd` dibuja la cuadrícula vacía (change `1-bootstrap-godot-project`). Los requisitos están en `specs/`. Aquí se decide cómo organizar el código para que un principiante lo entienda y los changes siguientes (puntuación, efectos, estilos, guardado) se enganchen sin reescribirlo.

## Goals / Non-Goals

**Goals:**
- Toda la lógica testeable sin abrir escenas.
- Que las vistas solo dibujen y reenvíen la entrada del jugador, sin contener reglas.
- Que el estado de la partida sea serializable a datos simples (para el guardado posterior).

**Non-Goals:**
- Puntuación, animaciones, sombra de previsualización y estilos (changes posteriores).

## Decisions

### Separación lógica / vista
```
scripts/logic/                      scripts/ui/
  piece_catalog.gd  (datos)           board_view.gd   (dibuja el tablero)
  board_model.gd    (reglas)          piece_view.gd   (dibuja una pieza)
  piece_generator.gd(azar)            tray_view.gd    (huecos + arrastre)
  game_state.gd     (partida) ──señales──▶ game_controller.gd (conecta todo)
```
- Los scripts de lógica extienden `RefCounted` y no usan nodos, así que los tests los crean directamente.
- `game_state.gd` es el único punto de entrada para jugar: `place_from_tray(slot, origin) -> bool`. Emite señales (`board_changed`, `lines_cleared(rows, cols)`, `tray_changed`, `game_over`) que las vistas escuchan. Los changes siguientes se enganchan a estas señales.

Alternativa: poner las reglas dentro de los nodos de la escena. Es más rápido al principio, pero imposible de testear en headless y mezcla conceptos.

### Representación de datos
- Pieza: `id: String` (p. ej. `"L4_a"`), `family: String`, `cells: Array[Vector2i]` normalizadas para que la mínima x e y sean 0. Las 35 se definen a mano en `piece_catalog.gd`, sin generar rotaciones por código, para que se lean y se puedan retocar.
- Tablero: `Array[int]` de 64 posiciones (índice `y * 8 + x`). `0` es vacía y `1..7` es el índice de la familia (color). Un array plano es fácil de copiar, comparar en tests y guardar en JSON.
- Bandeja: `Array` de 3 elementos, cada uno el `id` de la pieza o `""` si está vacío.

### Eliminación de líneas
1. Colocar la pieza.
2. Recorrer las 8 filas y 8 columnas y anotar las completas.
3. Vaciar todas las celdas anotadas a la vez.

Las filas y columnas se detectan antes de vaciar nada: así, una celda en un cruce no impide detectar la otra línea y se cuenta una sola vez.

### Generador con pesos
`peso(pieza) = peso_familia / n_orientaciones_familia × factor(tamaño, llenado)`, con `llenado = ocupadas / 64`:
- tamaño ≤ 3: `factor = 1 + 2·llenado`
- tamaño = 4: `factor = 1`
- tamaño ≥ 5: `factor = max(0.15, 1 − 1.2·llenado)`

Dividir entre el número de orientaciones equilibra las familias. Las constantes van juntas al principio del script para ajustarlas jugando. El generador recibe un `RandomNumberGenerator` para que los tests usen una semilla fija.

### Comprobación de fin de partida
Para cada pieza que queda en la bandeja, probar las 64 posiciones con `can_place`. Como máximo son 3 × 64 comprobaciones de hasta 9 celdas, despreciable. Se ejecuta en `game_state` tras eliminar líneas y reponer la bandeja.

### Arrastrar y soltar
- `tray_view.gd` detecta el toque (`InputEventScreenTouch`) dentro de un hueco, guarda el índice del dedo y crea una copia de la pieza a tamaño de tablero. Ignora otros dedos hasta soltar.
- Durante el arrastre la pieza se dibuja desplazada `1,5 × tamaño de celda` hacia arriba respecto al dedo.
- Al soltar, la celda de origen se calcula redondeando (posición de la esquina superior izquierda de la pieza − posición del tablero) / tamaño de celda. Redondear en lugar de truncar perdona soltar medio desplazado.
- `game_controller.gd` llama a `game_state.place_from_tray(...)`. Si devuelve `false`, la pieza vuelve a su hueco.

### Colores provisionales
Una paleta fija de 7 colores por familia en `board_view.gd`. El change `5-add-art-styles` la sustituirá por la paleta de cada estilo.

## Risks / Trade-offs

- [Pesos mal ajustados hacen el juego demasiado fácil o difícil] → Constantes agrupadas y un test estadístico que solo comprueba la tendencia, no valores exactos.
- [Errores al escribir a mano las 35 formas] → Tests de inventario: 35 ids únicos, formas sin duplicar, celdas conectadas y número de celdas esperado por familia.
- [Tests estadísticos inestables] → Semilla fija y márgenes amplios.
