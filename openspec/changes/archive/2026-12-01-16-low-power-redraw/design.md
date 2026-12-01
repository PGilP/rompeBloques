# Design

## Context

Por defecto Godot ejecuta el bucle principal y vuelve a pintar la ventana en cada fotograma, sincronizado con la pantalla, aunque nada haya cambiado. El proyecto usa el renderizador `gl_compatibility` y es todo 2D.

Repaso de cómo se anima cada cosa:
- **Dibujo a mano (`_draw`):** el tablero, la bandeja, la lluvia, las muestras, el logo y el aura llaman a `queue_redraw()` cuando cambian, ya sea desde un `_process`, desde el setter de una propiedad que anima un `Tween` (por ejemplo `aura_pulse`) o al recibir una señal.
- **Propiedades de nodos:** lo que se anima con `Tween` sobre `position`, `scale` o `modulate` (texto flotante, tarjetas, la respiración de "Jugar") hace que Godot repinte solo.
- **Shaders:** no hay ninguno, y por tanto nada que dependa de `TIME`.

## Goals / Non-Goals

**Goals:**
- No redibujar cuando la pantalla está quieta.
- Ninguna diferencia visible ni en la fluidez.

**Non-Goals:**
- Parar las animaciones que no acaban nunca (lluvia, respiración, latido de la muestra, aura). Quedan para otro cambio.
- Limitar los fps.

## Decisions

### 1. `application/run/low_processor_mode = true`
Con esta opción, Godot solo pinta un fotograma cuando algún `CanvasItem` ha pedido repintarse o ha cambiado de propiedad. Si no, el bucle duerme `low_processor_mode_sleep_usec` microsegundos y vuelve a mirar. Se deja el valor por defecto, 6900 µs: un toque nuevo se atiende en menos de 7 ms, que no se nota.

Como todas las animaciones del juego ya avisan a Godot (ver Context), se siguen viendo igual. Es la misma opción que usa el editor de Godot para no gastar en reposo, y funciona igual en Android.

Alternativa descartada: activarlo y desactivarlo por código (`OS.low_processor_usage_mode`) según la pantalla. Es más complejo y no aporta nada, porque la opción ya redibuja sola cuando hace falta.

### 2. Cómo se mide
- **En el PC:** un script temporal, fuera del proyecto, abre el juego en ventana y cuenta los fotogramas pintados (`Engine.get_frames_drawn()`) durante 3 s en cada uno de estos casos:
  - el menú;
  - una partida quieta sin hechizo;
  - una partida con hechizo guardado.

  Se mide antes y después. Lo esperado es que el menú y la partida con hechizo no cambien (siguen animándose) y que la partida quieta pase de unos 180 fotogramas a casi 0.
- **En el móvil:** una partida a mano para comprobar la fluidez. La medida de fotogramas del PC vale para el móvil, porque la opción del motor es la misma.

Resultado, en el PC con una pantalla de 120 Hz (fotogramas pintados en 3 s):

| Caso | Antes | Después |
|---|---|---|
| Menú | 359 | 361 |
| Partida sin hechizo | 361 | 0 |
| Partida con hechizo | 361 | 359 |

### 3. Tests
`tests/test_app_shell.gd` comprueba que `ProjectSettings.get_setting("application/run/low_processor_mode")` es `true`, para que nadie la quite sin darse cuenta. En modo headless no se pinta nada, así que el ahorro en sí se mide como en el punto 2.

## Risks / Trade-offs

- [Algo animado que no avise a Godot y se quede congelado] → Ahora no hay ninguno (ver Context). Si en el futuro se añade un shader con `TIME` o un `_draw` que dependa del tiempo sin `queue_redraw()`, se vería parado. Se deja anotado en el README.
- [El ahorro no se nota en el menú ni con un hechizo guardado] → Es lo esperado, y se cubre en el cambio que pare las animaciones sin fin.
