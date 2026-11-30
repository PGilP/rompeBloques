# Design

## Context

- **Catálogo** (`scripts/logic/piece_catalog.gd`): las 37 piezas están escritas a mano y cada orientación es una pieza distinta con su propio id. Todos los grupos son cerrados bajo un giro de 90°: las líneas, el cuadrado y el rectángulo 3x2/2x3 en sí mismos o en su pareja; la esquina, la L de 5, la T y la S/Z en sus 4 orientaciones; y la L de 4 en dos ciclos de 4, el normal y el reflejado. Por tanto **girar una pieza es cambiar su id por el de otra pieza que ya existe**.
- **Partida** (`scripts/logic/game_state.gd`): la bandeja es `tray: Array[String]` con ids. `check_game_over()` usa `board.fits_anywhere(piece)`. `to_dict()` / `from_dict()` guardan la bandeja por ids, con `SAVE_VERSION = 1`.
- **Bandeja** (`scripts/ui/tray_view.gd`): el arrastre empieza en cuanto se toca la pieza (`_try_start_drag` al pulsar). Al soltar, `_end_drag` intenta colocar y, si no puede, la pieza vuelve animada. `refresh()` atenúa con `state.board.fits_anywhere(piece)`.
- **Récord**: vive en `SaveService.best` (perfil), `Main.best_score`, `GameController.initial_best` y `ScoreModel.best`. El perfil es `{"version": 1, "best", "unlocked", "selected_start"}`.
- **Menú** (`scenes/menu.tscn` + `menu_controller.gd`): VBox con logo, récord, Continuar, Jugar, título "Estilo inicial" y rejilla de estilos.

## Goals / Non-Goals

**Goals:**
- Un modo con giro elegido en el menú, con la lógica testeable sin escenas.
- No tocar nada del modo clásico salvo lo imprescindible.
- Leer sin problemas los perfiles y partidas guardados antes de este cambio.

**Non-Goals:**
- Girar en sentido antihorario, girar mientras se arrastra o con un segundo dedo.
- Cambiar el generador de piezas o la puntuación según el modo.
- Cambiar de modo a mitad de partida.

## Decisions

### El giro, precalculado en el catálogo
`PieceCatalog` construye al arrancar un diccionario `id -> id girado` a partir de las formas: gira las celdas 90° en sentido horario con `(x, y) -> (alto - 1 - y, x)`, las ordena y busca la pieza con esa misma forma, usando la misma clave que ya usa el test de formas repetidas. Funciones nuevas:
- `PieceCatalog.rotated_id(id) -> String`
- `PieceCatalog.orientations(id) -> Array[PieceShape]`: la pieza y sus giros, sin repetir (1, 2 o 4 piezas).

Si una forma girada no estuviera en el catálogo, sería un error del catálogo. Un test comprueba que no pasa con ninguna pieza y que 4 giros vuelven al principio.

Alternativa: girar las celdas en tiempo de juego y crear piezas nuevas sin id. Rompería el guardado por ids, las familias de color y el agrupado del generador. Con ids existentes, todo lo demás funciona sin cambios.

### El modo vive en `GameState`
- `var rotation_enabled: bool = false`. Se fija antes de `new_game()` y se restaura en `from_dict()`.
- `rotate_tray_piece(slot) -> bool`: si el modo con giro está activo, la partida no ha terminado y el hueco tiene pieza, cambia el id por `rotated_id`, emite `tray_changed` y `turn_finished` (para que se guarde) y devuelve true. No toca la puntuación.
- `piece_fits(piece) -> bool`: en el modo clásico es `board.fits_anywhere(piece)`; con giro, lo mismo para cualquiera de `orientations(piece.id)`. La usan `check_game_over()` y el atenuado de la bandeja, para que las dos reglas coincidan siempre.
- `to_dict()` añade `"rotation": rotation_enabled`. `from_dict()` lo lee como opcional (si falta, `false`) y rechaza la partida si existe pero no es un booleano.

`SAVE_VERSION` sigue en 1: el campo es opcional, así que las partidas antiguas siguen siendo válidas y se cargan en el modo clásico. Subir la versión las descartaría, que es justo lo que no queremos.

### Toque y arrastre en la bandeja
Hasta ahora la pieza se levantaba en cuanto el dedo tocaba la pantalla. Con el giro eso se ve mal: en cada toque la pieza salta a tamaño de tablero por encima del dedo y vuelve a su hueco. Por eso, en los dos modos, la pieza solo se levanta cuando el dedo se mueve:
- Al pulsar sobre una pieza no se levanta nada: solo se guardan el hueco, el dedo y la posición donde empezó el toque.
- Si el dedo se aleja más de `TAP_MAX_DISTANCE` de ese punto, la pieza se levanta y desde ahí es un arrastre normal (sombra, soltar, vuelta animada…), igual que antes.
- Si el dedo se levanta sin haberse alejado tanto, el toque cuenta como **tap**: en el modo con giro la pieza gira en su hueco; en el modo clásico no pasa nada. En ningún caso se intenta colocar.
- `TAP_MAX_DISTANCE` es una constante en píxeles relativa a la celda, en torno a 0,3 celdas del tablero, para que sea igual en cualquier pantalla.

Alternativa: levantar la pieza al pulsar y decidir al soltar si era un tap (fue el primer diseño). No retrasa el arrastre, pero con cada toque la pieza salta y vuelve, que es justo lo que no queremos al girar. También se descarta hacerlo solo en el modo con giro: tocar y arrastrar se sentirían distinto en cada modo.

### Animación del giro
`PieceView` es un `Node2D` con el origen en la esquina superior izquierda, y girarlo así haría que la pieza girara alrededor de esa esquina. Para que gire sobre su centro, se le añade `draw_offset: Vector2`. La vista se coloca en el centro del hueco, dibuja las celdas desplazadas `-pixel_size() / 2` y se anima `rotation` de `-90°` a `0°` en `ROTATE_TIME = 0.12` s. Así se ve la forma nueva entrando desde la orientación anterior.

Para no complicar el resto de la bandeja, esto se aplica solo a las vistas de los huecos: la pieza arrastrada sigue usando la esquina superior izquierda, con el offset a cero.

Si se toca la pieza mientras gira, la animación se corta y la pieza queda en su posición final antes de empezar el nuevo toque, igual que con la vuelta animada.

### Récord por modo
- `SaveService`: `best` pasa a ser el récord del modo clásico (mismo nombre en el JSON, así los perfiles antiguos ya están bien). Se añaden `best_rotation` (JSON `"best_rotation"`) y `rotation_enabled` (JSON `"rotation_enabled"`), los dos opcionales al leer. Funciones nuevas: `best_for(rotation: bool)` y `update_best(value, rotation)`.
- `Main`: deja de tener su propio `best_score` y pide `SaveService.best_for(...)` al crear el menú y la partida, para no tener tres copias del récord.
- `GameController`: recibe el modo (`rotation_enabled`) y fija `state.score.best` con el récord de ese modo. Al continuar una partida, el modo sale de la partida guardada, así que el récord se fija después de cargarla.
- `ScoreModel` no cambia: lleva el récord de la partida en curso, sin saber de modos.

### Interruptor en el menú
Un `CheckButton` de Godot (el control con forma de interruptor), con el texto "Girar piezas", va entre "Jugar" y "Estilo inicial". Para que se vea con el estilo actual, igual que los botones, se le da el mismo trato que a `styled_button.gd`: colores del estilo, y mayúsculas en Píxel, como hace `styled_label`.
- Al abrirse el menú lee `SaveService.rotation_enabled`.
- Al cambiarlo: actualiza `SaveService.rotation_enabled`, guarda el perfil y cambia el texto del récord.
- `play_pressed` no cambia. `Main.show_game(false)` lee el modo de `SaveService.rotation_enabled`.

## Risks / Trade-offs

- **[Trade-off] El arrastre empieza un poco más tarde.** La pieza no se levanta hasta que el dedo se ha movido `TAP_MAX_DISTANCE` (unas 0,3 celdas). En cuanto se levanta, se coloca ya sobre el dedo, así que no queda rezagada. → `TAP_MAX_DISTANCE` queda como constante para ajustarla al probar en el móvil.
- **[Riesgo] Tests que dan por hecho que la pieza se levanta al pulsar** (por ejemplo, el del segundo dedo). → Se ajustan para mover el dedo antes de comprobar el arrastre.
- **[Riesgo] Un perfil antiguo con `"rotation_enabled"` o `"best_rotation"` de un tipo raro.** → Un valor inválido en un campo opcional invalida el perfil entero, igual que hoy con el resto de campos. Así cumple "Datos dañados" y no se aplica a medias.
- **[Trade-off] Con giro, el fin de partida mira hasta 4 orientaciones por pieza.** → Son como mucho 12 comprobaciones de `fits_anywhere` en un tablero de 8x8 tras cada colocación. Es despreciable.
- **[Trade-off] El atenuado del modo con giro no dice qué orientación cabe.** → Es lo que se pidió: atenuar solo si no cabe de ninguna forma. El jugador gira la pieza para encontrarla.
