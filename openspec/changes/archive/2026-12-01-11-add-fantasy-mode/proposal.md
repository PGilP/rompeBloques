# Proposal

## Why

Las partidas de RompeBloques son siempre iguales en lo esencial: colocar piezas y eliminar líneas. El jugador quiere un modo con más reto y variedad, en el que aparezcan bloques que hacen cosas especiales: amenazas que hay que vencer y herramientas mágicas para hacerlo. Debe ser un reto, pero sin llegar a ser imposible.

## What Changes

- Nuevo interruptor **"Modo fantasía"** en el menú principal, junto a "Girar piezas". Los dos se combinan libremente: clásico, con giro, fantasía y fantasía con giro. Se recuerda entre sesiones.
- **Récord separado para cada una de las 4 combinaciones**. El menú, el marcador y el fin de partida muestran el de la combinación correspondiente.
- En el modo fantasía la magia llega por tres vías:
  - **Criaturas** que aparecen de golpe en el tablero y ponen la presión. Cuentan como celdas ocupadas, y completar su línea las golpea:
    - **Golem de piedra**: hay que eliminar su línea 2 veces.
    - **Limo**: cada mancha se extiende a una celda vacía vecina cada pocos turnos.
    - **Reloj maldito**: tiene una cuenta atrás visible; si llega a 0, petrifica su fila y convierte sus celdas ocupadas en **piedra**, un bloque duro de 2 golpes.
    - **Cofre**: al vencerlo da un hechizo. Algunos son **mímicos**, que se distinguen por un detalle sutil y al abrirlos muerden la bandeja (le quitan una pieza).
  - **Hechizos**: piezas especiales de una celda que actúan al colocarlas. Se guardan en un **hueco mágico propio** (un 4.º hueco con sitio para uno) y se usan cuando quieras.
    - **Bomba**: destruye el 3x3 de alrededor.
    - **Rayo**: elimina una fila o una columna entera; tocarlo cambia la dirección.
    - **Escarcha**: congela las criaturas unos turnos.
    - **Purificar**: convierte una criatura en un bloque normal.
    - Se consiguen venciendo Cofres y, de vez en cuando, al azar.
    - Bomba, Rayo y Escarcha se pueden colocar en cualquier celda, vacía u ocupada. Purificar solo sobre una criatura.
  - **Runas** en algunas celdas de piezas normales, que actúan cuando se elimina su celda. Pueden provocar **reacciones en cadena**:
    - **Oro**: los puntos de esa eliminación valen el doble.
    - **Cruz**: también se elimina la línea perpendicular.
    - **Fuego**: destruye además las 4 celdas vecinas.
    - **Tiempo**: suma 2 turnos a la cuenta atrás de los Relojes.
- La primera vez que aparece cada criatura, hechizo o runa, una **tarjeta breve** explica qué hace.
- Una **leyenda** con todas las casillas especiales y lo que hace cada una, que se abre desde el menú principal y desde la pausa de las partidas de fantasía.
- **Rampa de dificultad continua**: la partida sigue siendo infinita y por récord, y las criaturas aparecen cada vez más a menudo y más fuertes.
- **Cada uno de los 5 estilos artísticos dibuja a su manera** las 4 criaturas, los 4 hechizos y las 4 runas, todo por código.
- La partida guardada y el perfil guardan los datos nuevos: el estado de las criaturas, las runas y los hechizos, el interruptor, los 4 récords y las tarjetas ya vistas. Los datos guardados antes de este cambio se siguen leyendo.
- Los modos sin fantasía no cambian.

## Capabilities

### New Capabilities
- `fantasy-mode`: qué es el modo fantasía, cómo se combina con el giro, la rampa de dificultad, el orden en que se resuelve cada jugada y las tarjetas de la primera vez.
- `fantasy-creatures`: las 4 criaturas y la piedra, cómo aparecen, qué hacen cada turno y cómo se vencen.
- `fantasy-spells`: los 4 hechizos, el hueco mágico, cómo se consiguen, dónde se pueden colocar y qué hacen.
- `fantasy-runes`: las runas en las piezas, cuándo aparecen, qué hace cada una al eliminarse su celda y las reacciones en cadena.

### Modified Capabilities
- `main-menu`: interruptor "Modo fantasía" y récord de la combinación de modos elegida.
- `scoring`: un récord por cada una de las 4 combinaciones, y los puntos de las runas y de vencer criaturas.
- `persistence`: guardar el estado de fantasía de la partida, el interruptor, los 4 récords y las tarjetas ya vistas, de forma compatible con los datos anteriores.
- `board`: colocación de hechizos sobre celdas ocupadas, y eliminaciones que no afectan solo a líneas completas (Golem, Cruz, Fuego, Bomba, Rayo).
- `game-session`: fin de partida teniendo en cuenta el hechizo del hueco mágico.
- `piece-tray`: hueco mágico para un hechizo, tocar el Rayo para cambiar su dirección, runas que giran con su pieza y el mordisco del mímico.
- `placement-feedback`: sombra y atenuado de los hechizos (Purificar sin criaturas), y efectos visuales de criaturas, hechizos y runas.
- `art-styles`: cada estilo define el aspecto de criaturas, hechizos y runas.

## Impact

- `scripts/logic/`: hace falta guardar en cada celda algo más que su color (criatura, golpes, cuenta atrás, runa). Según `design.md`, eso va en una capa aparte (`FantasyState`) para no tocar los modos sin fantasía. La bandeja necesita el hueco mágico y piezas con runas. También cambian el estado de la partida y la puntuación, todo testeable sin escenas.
- `scripts/style/block_painter.gd` y los 5 estilos: 60 dibujos nuevos hechos por código.
- `scripts/ui/`: bandeja con el hueco mágico, tablero, efectos (cadenas animadas paso a paso), tarjetas de la primera vez y menú con el interruptor nuevo.
- `scripts/save/save_service.gd`: 4 récords (mejor guardados por combinación de modos que como campos sueltos), interruptor de fantasía y migración de los perfiles con `best` / `best_rotation`.
- Tests headless nuevos para cada criatura, hechizo y runa, la rampa y el guardado.
- Se apoya en el change `10-add-piece-rotation` (ya archivado): usa su interruptor de giro y sus récords por modo.
- Es el cambio más grande del proyecto. `tasks.md` se organizará por secciones para poder probar por partes.
- Las reglas concretas (rampa, criaturas, puntos, hechizos, runas y cadenas) están en `design.md`.
