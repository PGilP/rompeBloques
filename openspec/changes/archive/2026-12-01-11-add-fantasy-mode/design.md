# Design

## Context

- **Tablero** (`board_model.gd`): `cells: Array[int]` con 64 valores, donde 0 es vacía y 1..7 la familia de color. Una celda no puede guardar nada más que su color.
- **Bandeja** (`game_state.gd`): `tray: Array[String]` con 3 ids de pieza. El giro (change 10) cambia el id por el de la pieza girada (`PieceCatalog.rotated_id`).
- **Turno**: `place_from_tray()` coloca la pieza, elimina las líneas, puntúa, repone la bandeja y comprueba el fin de partida, en ese orden. Las vistas se enteran por señales (`placed`, `lines_cleared`, `tray_changed`...).
- **Modos y récords**: `GameState.rotation_enabled`. El perfil guarda `best` y `best_rotation`, y `SaveService.best_for(rotation)` devuelve el récord del modo.
- **Dibujo**: `BlockPainter` pinta los bloques según el `painter` de cada `ArtStyle` (5 estilos).

La motivación y el alcance están en `proposal.md`.

## Goals / Non-Goals

**Goals:**
- Fijar las reglas de juego del modo fantasía con números concretos, para que se puedan especificar y testear.
- Añadir la fantasía como una **capa encima** de lo que ya existe, sin cambiar el comportamiento de los modos sin fantasía.
- Que toda la lógica (criaturas, hechizos, runas, cadenas y rampa) se pueda testear sin escenas y con azar controlable.

**Non-Goals:**
- Niveles, oleadas u objetivos. La partida sigue siendo infinita y por récord.
- Que las criaturas aparezcan con aviso o que las traigan las piezas. Se descartó.
- Más de un hechizo guardado a la vez.

## Decisions

### Reglas de juego

#### Aparición de criaturas: de golpe y al azar
Cuando toca, la criatura aparece en una celda vacía elegida al azar, sin aviso. Si no hay ninguna celda vacía, no aparece.
- *Alternativas descartadas*: marcar la celda un turno antes (más justo, pero se prefirió la sorpresa) o que la criatura venga dentro de una pieza (se pierde la sensación de amenaza).

#### Rampa por colocaciones
El nivel de amenaza sube cada **15 colocaciones**:

| Nivel | Colocaciones | Sale una criatura cada... | Criaturas posibles |
|---|---|---|---|
| 1 | 0–14 | 6 colocaciones | Golem, Cofre |
| 2 | 15–29 | 5 | + Limo |
| 3 | 30–44 | 4 | + Reloj |
| 4 | 45–59 | 3 | todas |
| 5+ | 60… | 3, y a veces 2 a la vez | todas, Relojes con menos cuenta |

- Al menos **1 de cada 4 criaturas es un Cofre**, para que siempre lleguen hechizos.
- Cuenta como colocación cualquier jugada que use un hueco: una pieza o un hechizo. Girar no cuenta.
- *Alternativas descartadas*: medir el avance por puntos (castiga jugar bien, porque los combos aceleran la amenaza) o por tiempo (el juego no tiene reloj).

#### Las criaturas ocupan celdas, y solo tus jugadas eliminan líneas
- Una criatura **cuenta como celda ocupada**: ayuda a completar líneas, y completar su línea la golpea. Así se vencen jugando normal.
- Las líneas completas **solo se buscan después de una colocación tuya**. Si el Limo o el Reloj dejan una fila llena, no se elimina hasta tu siguiente jugada, y entonces cuenta junto con las líneas que completes tú.
- *Alternativa descartada*: que las criaturas bloqueen las líneas. Sin hechizos, una fila con criatura quedaría bloqueada para siempre.

#### Criaturas
- **Golem**: aguanta 2 golpes. El primero lo agrieta, el segundo lo rompe.
- **Limo**: **cada mancha** (celdas de limo pegadas por un lado) gana 1 celda vacía vecina al azar **cada 3 colocaciones**. Una línea elimina solo las celdas de limo que caen en ella; lo demás sigue creciendo.
  - *Alternativas descartadas*: que crezca cada celda por su cuenta (crecimiento exponencial, se come el tablero) o que crezca solo 1 celda en total, haya las manchas que haya (demasiado suave).
- **Reloj maldito**: muestra una cuenta atrás. Empieza en 5, o en 4 a partir del nivel 5, y baja 1 en cada colocación. Al llegar a 0 **petrifica su fila**: las celdas ocupadas de esa fila, incluida la del Reloj, se vuelven **piedra**. Los huecos siguen vacíos.
  - *Alternativa descartada*: "llenar de piedra su fila". Con la regla de arriba, la fila quedaría completa y se eliminaría en la jugada siguiente, así que el castigo se convertiría en un premio.
- **Piedra**: bloque duro de 2 golpes. No crece, no da hechizo y no cuenta como criatura.
- **Cofre**: al vencerlo da un hechizo.
- **Mímico**: **1 de cada 5 cofres**. Se distingue por un **detalle sutil** en su dibujo. Al vencerlo **muerde la bandeja**: vacía un hueco con pieza elegido al azar y no da hechizo. Si la bandeja se queda vacía, llega una tanda nueva, y después se comprueba el fin de partida como siempre.

#### Puntos de fantasía
Se suman aparte de los puntos de líneas, **sin multiplicador de racha**, igual que el premio por tablero vacío:

| Qué | Puntos |
|---|---|
| Agrietar un Golem | +50 |
| Romper un Golem | +150 |
| Limo, por celda eliminada | +20 |
| Reloj | +100, más 20 por cada turno que le quedaba |
| Cofre | +50 (y el hechizo) |
| Mímico | 0 |
| Piedra, por golpe | +10 |
| Hechizo ganado con el hueco mágico ocupado | +100 |

- Las celdas de criaturas y de piedra que se eliminan cuentan como celdas eliminadas en la fórmula de puntos de líneas, igual que cualquier otra.
- *Alternativa descartada*: que la racha multiplique estos puntos. El récord se dispararía y sería difícil de equilibrar.

#### Hechizos: hueco mágico propio
- La bandeja del modo fantasía tiene un **4.º hueco** que solo guarda **un hechizo**. Se usa cuando quieras, arrastrándolo como una pieza de una celda.
- Si ganas un hechizo con el hueco ocupado, el nuevo se convierte en **+100 puntos**.
- **Hechizo al azar**: aproximadamente **1 de cada 10 tandas** trae uno al hueco, si está libre.
- Dónde se pueden soltar: **Bomba, Rayo y Escarcha** en cualquier celda, vacía u ocupada. **Purificar** solo sobre una criatura, y se ve atenuado si no hay ninguna.
- **Bomba**: elimina el 3x3 alrededor de la celda. A un Golem o a la piedra le cuenta como 1 golpe.
- **Rayo**: elimina una fila o una columna entera. **Tocarlo en su hueco alterna la dirección** (horizontal o vertical), con una flecha visible. Es el mismo gesto que girar una pieza, y funciona aunque el giro esté apagado.
- **Escarcha**: congela todas las criaturas durante **3 colocaciones**: el Limo no crece, los Relojes no bajan y no aparecen criaturas nuevas.
- **Purificar**: convierte la criatura de esa celda en un bloque normal de **color neutro** (las criaturas no tienen familia de color). Ese bloque se comporta como cualquier otro: cuenta como ocupado y desaparece al eliminar su línea.
- Fin de partida: la partida **no termina mientras el hueco mágico tenga un hechizo que se pueda usar**. Purificar sin criaturas no cuenta.
- *Alternativas descartadas*: que el hechizo sustituya a una pieza de la siguiente tanda (tarda y le quita sitio a una pieza) o que entre en un hueco libre de la bandeja (no se puede guardar para el momento crítico).

#### Runas y reacciones en cadena
- **1 de cada 6 piezas** lleva una runa en una de sus celdas, elegida al azar. Como mucho hay una runa por pieza, y los 4 tipos son igual de probables. La runa **Tiempo** solo sale si hay algún Reloj en el tablero.
- La runa se queda en su celda al colocar la pieza. Al girar una pieza con runa, **la runa gira con ella**: se aplica a su posición el mismo giro que a las celdas.
- Una runa **se activa siempre que su celda se elimina**, por una línea, por otra runa o por un hechizo. Por eso puede haber **reacciones en cadena**:
  - **Oro**: los puntos de líneas de esa jugada se multiplican por 2. Varias runas de Oro se acumulan (dos dan x4).
  - **Cruz**: elimina también la línea perpendicular que pasa por la runa.
  - **Fuego**: elimina las 4 celdas vecinas de la runa.
  - **Tiempo**: suma 2 a la cuenta atrás de todos los Relojes.
- *Alternativa descartada*: que solo se activen con líneas completas. Es más predecible, pero se pierden los combos, que son lo más vistoso del modo.

#### Estilos y tarjetas de la primera vez
- Vaciar el tablero **cambia el estilo y desbloquea, como en los demás modos**. Las criaturas y la piedra cuentan como ocupadas, así que "vacío" significa vacío de verdad.
- La primera vez que aparece cada criatura, hechizo o runa se muestra una **tarjeta breve** con lo que hace, que se cierra con un toque. Lo ya visto se guarda en el perfil y no vuelve a salir.
- **Leyenda** (añadida al probar el modo): una pantalla con las 14 casillas especiales (4 criaturas, mímico, piedra, 4 hechizos y 4 runas), cada una con su dibujo, su nombre y su frase, agrupadas en criaturas, hechizos y runas. Siempre muestra todas, aunque no se hayan visto. Se abre con un botón "Leyenda" en el menú principal y en la pausa de las partidas de fantasía, y se cierra con un botón que vuelve a donde se estaba (la pausa sigue abierta debajo). Reutiliza los textos de las tarjetas y el mismo dibujo, para que digan lo mismo.
  - *Alternativa descartada*: un botón "?" fijo en la pantalla de juego. Ocupa sitio en el marcador y la pausa ya está a un toque.

### Enfoque técnico

#### La fantasía como capa aparte: `FantasyState`
Todo lo nuevo vive en una clase `FantasyState` (RefCounted, en `scripts/logic/`) que `GameState` solo crea si la fantasía está activa.
- `BoardModel` sigue guardando solo el color. `FantasyState` guarda aparte lo que tiene cada celda especial: criatura y su estado (golpes, cuenta atrás, si es mímico), piedra y sus golpes, y runa.
- También guarda el hueco mágico (hechizo y dirección del Rayo), el número de colocaciones, la Escarcha restante, el contador para el Cofre garantizado y los turnos hasta la siguiente criatura.
- Así los modos sin fantasía no cambian, y los tests que ya existen no se tocan.
- *Alternativa descartada*: cambiar `cells` por objetos con todos los datos. Habría que tocar todo el tablero y todo el guardado, también en los modos sin fantasía.

#### Bandeja con runas
`tray` sigue siendo de ids. En paralelo, `FantasyState` guarda la runa de cada hueco (tipo y celda de la pieza). `rotate_tray_piece` también gira la celda de la runa, con la misma transformación que usa el catálogo (`PieceCatalog.rotate_cells`).

#### Orden de una jugada
Una sola función resuelve cada jugada en este orden fijo, que es el que se testea:
1. Colocar la pieza, o aplicar el hechizo.
2. Buscar las líneas completas y las celdas que eliminan.
3. Resolver las eliminaciones con una **cola**. Cada celda eliminada que tenga runa añade sus efectos a la cola (más celdas, multiplicador u otros efectos). Las celdas con criatura o piedra reciben golpes en vez de vaciarse si aún les queda aguante. Cada celda se procesa una sola vez, así que la cadena siempre termina.
4. Calcular los puntos: líneas, multiplicadores de Oro y puntos de fantasía.
5. Turno de las criaturas, si no hay Escarcha: crecer el Limo, bajar los Relojes y petrificar los que llegan a 0.
6. Aparición de criaturas según la rampa.
7. Reponer la bandeja: runas en las piezas nuevas y, a veces, un hechizo al azar.
8. Comprobar el fin de partida.

Mientras resuelve, la función va anotando una **lista de pasos** (por ejemplo "eliminar estas celdas", "runa Cruz en (3,4)", "Golem agrietado", "mordisco al hueco 1"). Las vistas la recorren para **animar la cadena paso a paso**. La lógica no espera a las animaciones.

#### Azar controlable
Todas las decisiones al azar (dónde aparece una criatura, qué tipo, si es mímico, runas, hacia dónde crece el Limo, hechizo al azar) usan un `RandomNumberGenerator` propio de `FantasyState`, al que se le puede dar una semilla. Los tests usan una semilla fija o fuerzan el estado directamente.

#### Récords y guardado
- **Récords por combinación de modos**: el perfil pasa a tener `bests: {"classic", "rotation", "fantasy", "fantasy_rotation"}`. Al leer un perfil antiguo, `best` y `best_rotation` se convierten en `classic` y `rotation`. `SaveService.best_for(rotation, fantasy)` sustituye a `best_for(rotation)`.
- El perfil también guarda `fantasy_enabled` (el interruptor) y `fantasy_seen` (las tarjetas ya vistas). Son opcionales al leer.
- La partida guardada añade un objeto opcional `"fantasy"` con todo `FantasyState`, incluida la semilla, para que al continuar el azar siga igual. `SAVE_VERSION` sigue en 1: una partida sin `"fantasy"` es de un modo sin fantasía.

#### Dibujo
`BlockPainter` añade funciones para pintar criaturas, piedra, hechizos y runas, y cada `painter` de estilo tiene su versión (5 estilos × 12 cosas, más la piedra). La piedra puede compartir dibujo con el Golem agrietado si queda bien. El mímico usa el dibujo del Cofre con un detalle sutil.

## Risks / Trade-offs

- **[Riesgo] Sin aviso, una criatura puede caer justo donde ibas a jugar.** → La rampa empieza suave, presenta las criaturas poco a poco y garantiza Cofres. Los números de la rampa son constantes, para ajustarlos al probar en el móvil.
- **[Riesgo] Las cadenas pueden ser difíciles de seguir.** → Se animan paso a paso desde la lista de pasos. Como cada celda se procesa una sola vez, una cadena nunca es infinita.
- **[Riesgo] El hueco mágico puede alargar demasiado la partida**, porque con un hechizo usable no hay fin de partida. → Solo cabe un hechizo, y los Cofres salen con la rampa. Si en las pruebas resulta demasiado fácil, se baja la frecuencia del hechizo al azar.
- **[Trade-off] 60 dibujos** por código son mucho trabajo. → `tasks.md` los agrupa por estilo, para poder jugar primero con Neón y completar los demás después.
- **[Trade-off] Es el cambio más grande del proyecto.** → La capa aparte (`FantasyState`) y la lista de pasos permiten testear cada regla sin escenas. Las tareas se ordenan para que el modo sea jugable lo antes posible.

## Migration Plan

- **Perfil**: al leer, si no hay `bests`, se construye a partir de `best` y `best_rotation`, con 0 en los dos de fantasía. Faltan `fantasy_enabled` y `fantasy_seen`, que se toman como `false` y lista vacía. Al guardar se escribe ya el formato nuevo.
- **Partida guardada**: las que no tienen `"fantasy"` se continúan en un modo sin fantasía, como ahora.
- No hay vuelta atrás: una versión anterior del juego no entendería `bests` y leería el récord clásico como 0. Para un proyecto personal es aceptable.

## Open Questions

- Los números exactos (15 colocaciones por nivel, frecuencias, cuenta del Reloj y puntos) se pueden retocar al probar en el móvil sin cambiar el diseño. Por eso serán constantes con nombre.
- Cada cuánto salen 2 criaturas a la vez en el nivel 5+. Se fijará al equilibrar.
