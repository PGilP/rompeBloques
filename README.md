# RompeBloques

Puzzle de bloques para móvil hecho con Godot: una cuadrícula de 8x8 donde se colocan piezas y se eliminan las filas y columnas completas.

- Diseño inicial: [`DISENO.md`](DISENO.md)
- Especificación y plan de trabajo (OpenSpec): [`openspec/`](openspec/). Los changes en `openspec/changes/` llevan delante un número que indica el orden en que se aplican.

## Requisitos

- **Godot 4.7.2 estable, edición estándar** (no la ".NET"), descomprimido en `C:\Godot`. Contiene dos ejecutables:
  - `Godot_v4.7.2-stable_win64.exe`: el editor, para trabajar normalmente.
  - `Godot_v4.7.2-stable_win64_console.exe`: lo mismo, pero muestra mensajes en la terminal. Se usa para los tests.

## Abrir el proyecto

1. Abre `C:\Godot\Godot_v4.7.2-stable_win64.exe`. Aparece el **Administrador de proyectos**.
2. Pulsa **Importar**, selecciona el archivo `project.godot` de esta carpeta y confirma.
3. Haz doble clic en "RompeBloques" en la lista para abrir el editor.

La primera vez Godot crea la carpeta `.godot/`, una caché que se regenera sola y no hay que tocar ni subir a git.

## Ejecutar el juego

- **F5** (o el botón ▶ arriba a la derecha) ejecuta la escena principal, `scenes/main.tscn`, que abre el menú principal.
- **F6** ejecuta solo la escena que tengas abierta, útil para probar piezas sueltas. Por ejemplo, `scenes/debug/style_gallery.tscn` es un muestrario con los 5 estilos, las 7 familias de piezas y todo lo del modo fantasía.
- En el PC el ratón funciona como un dedo: hacer clic y arrastrar equivale a tocar y deslizar.
- La ventana se puede redimensionar para ver cómo queda en móviles más alargados o más anchos.

## Tests

La lógica del juego se prueba con tests propios que se ejecutan sin abrir ninguna ventana (modo *headless*). En PowerShell, desde la carpeta del proyecto:

```powershell
C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd
```

Muestra `OK` o `FALLO` por cada test y un resumen final. Termina con código de salida 0 si todo pasa y 1 si algo falla (en PowerShell se ve con `$LASTEXITCODE`).

Si creas un script nuevo con `class_name` y no has abierto el editor desde entonces, actualiza antes la caché de Godot para que reconozca la clase:

```powershell
C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

### Escribir un test

Crea `tests/test_<algo>.gd`:

```gdscript
extends "res://tests/base_test_case.gd"

func test_algo_concreto() -> void:
	assert_eq(2 + 2, 4)
```

El ejecutor encuentra solo los archivos `tests/test_*.gd` y, dentro de ellos, las funciones `test_*`. Las comprobaciones disponibles están en `tests/base_test_case.gd`. Si un test provoca un error de ejecución (por ejemplo, usar algo nulo), también cuenta como fallo.

## Android: exportar e instalar en el móvil

Solo APK de depuración para uso personal (publicar en Google Play queda fuera de alcance). Nombre de la app: **RompeBloques**; paquete: `com.rompebloques.game`.

### 1. Instalar las herramientas (una sola vez)

1. **Plantillas de exportación de Godot**: en el editor, menú **Editor > Administrar plantillas de exportación** y pulsa **Descargar e instalar**. Debe aparecer instalada la misma versión que el editor (4.7.2).
2. **JDK** (Java): se necesita un JDK reciente (el plan decía 17; con el JDK 21 de JetBrains Runtime la exportación también funciona). Comprueba en PowerShell: `& "$env:JAVA_HOME\bin\java" -version`.
3. **Android SDK**: hacen falta *platform-tools* (incluye `adb`), *build-tools* y una *platform*. Se instalan con Android Studio (**More Actions > SDK Manager**) o con las herramientas de línea de comandos. Comprueba: `adb version` (si no está en el PATH, usa la ruta completa `...\Sdk\platform-tools\adb.exe`).
4. **Rutas en Godot**: **Editor > Configuración del editor > Export > Android**. Rellena *Java SDK Path* (carpeta del JDK) y *Android SDK Path* (carpeta del SDK). El *Debug Keystore* se genera automáticamente.
5. Abre **Proyecto > Exportar**. El preset **Android** ya existe y no debe mostrar errores en rojo abajo. (Si dice que falta la compresión ETC2/ASTC: ya está activada en `project.godot`, vuelve a abrir el proyecto.)

### 2. Exportar el APK

- Desde el editor: **Proyecto > Exportar > Android > Exportar proyecto...** (con *Exportar con depuración* activado) y guarda en `build/android/rompebloques.apk`.
- Desde la terminal (la carpeta `build/` no se sube a git):

```powershell
New-Item -ItemType Directory -Force build\android
C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --export-debug "Android" build/android/rompebloques.apk
```

### 3. Instalar en el móvil

1. En el móvil activa las **Opciones de desarrollador** (Ajustes > Acerca del teléfono > toca 7 veces el *Número de compilación*) y dentro **Depuración por USB**.
2. Conéctalo por USB y acepta el aviso "¿Permitir depuración USB?".
3. Comprueba que aparece: `adb devices` debe listarlo como `device`.
4. En el editor, pulsa el **icono de Android** (arriba a la derecha, junto al ▶): es **Remote Deploy**, que exporta, instala y abre el juego. O por terminal: `adb install -r build/android/rompebloques.apk`.

**Si el móvil no aparece** (`adb devices` vacío o `unauthorized`):
- El cable debe ser de datos (no solo de carga) y el modo USB, "Transferencia de archivos".
- La depuración USB debe estar activa y el aviso de autorización aceptado en el móvil (revoca las autorizaciones en Opciones de desarrollador y vuelve a conectar si no sale).
- Prueba `adb kill-server` y luego `adb devices`.
- Si sale `offline`, desconecta y vuelve a conectar el cable.

### Qué hace el juego en Android

- **Icono**: se genera por código con `tools/make_icon.gd` (no hay imágenes externas). Para regenerarlo: `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/make_icon.gd`. Crea `icons/icon_192.png` y las dos capas del icono adaptativo.
- **Pantalla completa y vertical**: *Immersive Mode* está activo en el preset (sin barras del sistema) y la orientación vertical está en `project.godot`.
- **Botón atrás**: `application/config/quit_on_go_back` está desactivado para que Godot no cierre la app solo. `main.gd` recibe `NOTIFICATION_WM_GO_BACK_REQUEST` y se lo pasa a la pantalla activa (`handle_back()`): en partida abre la pausa, en la pausa la cierra, en fin de partida vuelve al menú y en el menú cierra la app (guardando antes). En el PC, **Esc** simula el botón atrás.
- **Zona segura (notch)**: `scripts/ui/safe_area.gd` calcula los márgenes con `DisplayServer.get_display_safe_area()` (mínimo 16 px arriba) y cada pantalla aparta su contenido; el fondo sigue a pantalla completa. En el PC, **F9** simula un notch para ver cómo baja el marcador.
- **Vibración**: al eliminar líneas el móvil vibra una vez (80 ms, `Haptics.DURATION_MS` en `scripts/ui/haptics.gd`), igual con una línea que con varias. Android exige declarar el permiso **Vibrate**, que está activado en el preset (`permissions/vibrate=true` en `export_presets.cfg`; en el editor: **Proyecto > Exportar > Android > Permisos > Vibrate**). Si lo desmarcas al reexportar, el móvil deja de vibrar sin dar ningún error. En Android se llama directamente al servicio `Vibrator` del sistema (con `JavaClassWrapper`) y con la categoría **MEDIA** (la de juegos y vídeo), en vez de `Input.vibrate_handheld`: esta última cuenta como "vibración al tocar" y Android la bloquea si el jugador tiene ese ajuste desactivado. Si algo falla, se usa `Input.vibrate_handheld`. Para ver qué hace el sistema con las vibraciones: `adb shell dumpsys vibrator_manager`. En el PC no vibra.
- La partida se guarda al pasar a segundo plano, así que al volver sigue donde estaba.

### Consumo de batería

- **Solo se redibuja cuando algo cambia**: `application/run/low_processor_mode=true` en `project.godot` (en el editor: **Proyecto > Configuración del proyecto**, activa **Configuración avanzada** y ve a **Aplicación > Ejecutar > Low Processor Mode**). Sin esta opción, Godot pinta la pantalla entera en cada fotograma (60–120 veces por segundo) aunque no cambie nada. Con ella, solo pinta cuando hay un toque, una animación o un repintado pedido por el código; el resto del tiempo el juego espera sin gastar. Medido en el PC: una partida quieta pasa de unos 360 fotogramas en 3 s a 0.
- **Animaciones que no paran nunca** y por eso siguen obligando a redibujar mientras se ven: la lluvia de bloques del menú (`block_rain.gd`), la "respiración" del botón Jugar (`menu_controller.gd`), el latido de la muestra seleccionada (`style_swatch.gd`) y el aura del hueco mágico cuando guarda un hechizo (`tray_view.gd`). El ahorro se nota sobre todo en la partida sin hechizo guardado.
- **Al añadir animaciones**: todo lo que se dibuje en un `_draw` y cambie con el tiempo tiene que llamar a `queue_redraw()` (desde `_process`, desde el setter de la propiedad que anima un `Tween`, etc.). Lo que se anime cambiando `position`, `scale` o `modulate` se repinta solo. Un shader que use `TIME` se vería **parado** con esta opción, porque Godot no sabe que tiene que repintarlo.

## Estructura

```
project.godot        Configuración del proyecto (pantalla vertical, escalado, renderizador...)
scenes/              Escenas (.tscn): árboles de nodos que forman cada pantalla
  effects/           Efectos reutilizables (celda eliminada, texto flotante)
  debug/             Escenas solo para desarrollo (style_gallery.tscn: muestrario de estilos, con todo lo del modo fantasía)
  main.tscn          Contenedor: al arrancar carga lo guardado, muestra el menú y cambia entre menú y partida
  menu.tscn          Menú principal: logo de bloques, lluvia de bloques de fondo, corona con el récord, botones Continuar (solo con partida guardada) y Jugar, y selector de estilo
  game.tscn          Pantalla de juego: cabecera (TopBar), puntuación (Hud), tablero (BoardArea), bandeja (TrayArea) y las tarjetas de pausa y fin de partida
styles/              Un recurso .tres por estilo artístico (colores editables desde el Inspector)
scripts/style/       Estilos: ArtStyle (datos), los pintores (dibujo por estilo) y StyleManager (autoload)
  art_style.gd       Recurso con los colores y el tipo de pintor de un estilo
  block_painter.gd   Dibuja fondo, tablero, celdas y bloques según el estilo
  fantasy_painter.gd Dibuja criaturas, piedra, hechizos y runas del modo fantasía, a la manera de cada estilo
  icon_painter.gd    Dibuja los iconos de la interfaz (corona, pausa, play, libro, casa y flecha circular), a la manera de cada estilo
  stroke_painter.gd  Trazos (líneas, aros, puntos y discos) a la manera de cada estilo; los usan los otros dos pintores
  style_manager.gd   Autoload: estilo actual, estilo elegido en el menú, desbloqueos y cambio al azar
scripts/save/        Guardado en disco
  save_service.gd    Autoload SaveService: lee y escribe profile.json y current_game.json, y autoguarda la partida
scripts/logic/       Reglas del juego, sin nodos ni gráficos (se prueban con los tests)
  piece_shape.gd     Una pieza: forma, familia de color y grupo
  piece_catalog.gd   Las 37 piezas, dibujadas con texto, y la tabla de giros (calculada a partir de las formas)
  board_model.gd     Tablero 8x8: colocar piezas y eliminar filas/columnas
  piece_generator.gd Elige piezas al azar con pesos según lo lleno que está el tablero
  score_model.gd     Puntos, racha (combo) y récord (también to_dict/from_dict para guardar)
  game_state.gd      La partida: tablero + bandeja + puntos + fin de partida, avisa con señales
  fantasy_state.gd   Capa del modo fantasía: criaturas, piedra, runas, hueco mágico, rampa y cómo se resuelve cada jugada
  style_rotation.gd  Elige el siguiente estilo al azar (sin repetir) y lleva los desbloqueos
scripts/ui/          Scripts de los nodos que dibujan y reciben toques
  main.gd            Contenedor: instancia y cambia entre el menú y la partida
  safe_area.gd      Calcula los márgenes de la zona segura (notch) a partir de la pantalla
  menu_controller.gd Menú principal: récord, Continuar, Jugar, interruptores "Girar piezas" y "Modo fantasía", selector de estilo y animaciones (entrada, botón que respira)
  menu_logo.gd       Logo del menú: una letra dentro de cada bloque, en el estilo seleccionado
  block_rain.gd      Fondo animado del menú: dibuja los bloques que caen
  rain_field.gd      Posiciones y movimiento de los bloques que caen (sin dibujar; se prueba con tests)
  style_swatch.gd    Casilla del selector (muestra del estilo o candado; la seleccionada late)
  game_controller.gd Conecta GameState con las vistas, la pausa y el cambio de estilo (va en el nodo raíz de game.tscn)
  hud_view.gd        Marcador: récord con la corona, puntuación (cuenta y salta al sumar) y racha; corona junto a la puntuación al batir el récord
  icon_view.gd       Un icono de la interfaz (nodo Control) que se repinta al cambiar de estilo
  board_view.gd      Dibuja la cuadrícula y las celdas ocupadas
  tray_view.gd       Bandeja de 3 piezas (y hueco mágico en fantasía), arrastrar/soltar y tocar para girar
  piece_view.gd      Dibuja una pieza
  spell_view.gd      Dibuja un hechizo (en el hueco mágico o mientras se arrastra)
  effects_layer.gd   Lanza las animaciones al colocar (celdas que desaparecen, textos; en fantasía, por oleadas)
  pulse_ring.gd      Anillo que destella sobre una celda (runas, hechizos, apariciones)
  first_time_layer.gd Tarjetas de la primera vez del modo fantasía
  cleared_cell.gd    Celda que se encoge y suelta partículas al eliminarse
  floating_text.gd   Texto que sube y se desvanece (puntos, combo, tablero limpio)
  style_background.gd Fondo de pantalla que se pinta con el estilo actual
  styled_label.gd, styled_panel.gd, styled_button.gd, styled_switch.gd  Textos, paneles, botones (con icono opcional, `icon_id`) e interruptores que toman sus colores del estilo
  style_transition.gd Foto de la pantalla que se desvanece al cambiar de estilo
  style_gallery.gd   Muestrario de desarrollo con todos los estilos
tests/               Tests headless
tools/serve_web.mjs  Servidor HTTPS para probar la versión web en el móvil
tools/make_icon.gd    Genera por código los iconos de Android (icons/)
icons/               Iconos de la app (generados)
export_presets.cfg   Presets de exportación (Web y Android)
openspec/            Especificaciones y changes
```

### Cómo está montada la pantalla de juego

`scenes/game.tscn` (ábrela en el editor y mira el panel **Escena**):

- `Game` (Control): ocupa toda la pantalla.
  - `Background` (Control con `style_background.gd`): dibuja el fondo del estilo actual.
  - `Margin` (MarginContainer): deja 24 px de margen alrededor.
    - `Layout` (VBoxContainer): apila a sus hijos de arriba abajo.
      - `TopBar`: cabecera sin panel, con la corona y el récord a la izquierda y el botón de pausa (solo icono) a la derecha.
      - `Hud` (`hud_view.gd`): la puntuación grande, justo encima del tablero, y la racha debajo. A su izquierda hay una corona que solo se ve tras batir el récord (y un hueco igual a la derecha para que el número quede centrado).
      - `BoardArea` (AspectRatioContainer): se queda con el espacio sobrante y obliga a su hijo a ser cuadrado.
        - `BoardView`: dibuja la cuadrícula (`scripts/ui/board_view.gd`).
      - `TrayArea`: zona de la bandeja de piezas, 260 px de alto, sin panel: `TrayView` dibuja una sombra bajo cada pieza y, en fantasía, el hueco mágico como un círculo con un aura que late si guarda un hechizo.
  - `TransitionLayer`: capa donde se desvanece la foto al cambiar de estilo.
  - `EffectsLayer`: animaciones y textos flotantes.
  - `GameOverLayer` y `PauseLayer`: fondo oscuro y una tarjeta (`GameOverCard`, `PauseCard`) que aparece con un fundido y un pequeño zoom. La pausa muestra la puntuación y funciona aunque el juego esté parado; el fin de partida cuenta la puntuación desde 0 y, con nuevo récord, la corona cae con un destello.
  - `FirstTimeLayer`: tarjetas de la primera vez del modo fantasía (su contenido lo crea `first_time_layer.gd`).

La resolución de diseño es 720x1280 y Godot la escala a la pantalla real. En pantallas más alargadas, el espacio extra va al `BoardArea` y el tablero se queda centrado.

### Estilos artísticos y menú

- **main.tscn** ya no es la pantalla de juego: es un contenedor que muestra `menu.tscn` al arrancar y cambia a `game.tscn` al pulsar Jugar (y de vuelta al menú desde la pausa o el fin de partida). Al arrancar pide a SaveService que cargue el perfil y la partida guardada.
- **StyleManager** es un *autoload*: un script que Godot crea al arrancar y que se puede usar desde cualquier escena escribiendo su nombre (`StyleManager.current`). Está registrado en `project.godot`, sección `[autoload]` (también en Project > Project Settings > Globals > Autoload). Guarda el estilo visible, el elegido en el menú y los desbloqueados, y emite `style_changed` para que las vistas se repinten.
- Los 5 estilos (Neón, Minimalista pastel, Pixel art retro, Madera y Gominolas) son archivos `styles/*.tres`: ábrelos en el editor y cambia los colores desde el Inspector. La forma de dibujar cada uno está en `scripts/style/block_painter.gd`.
- Al vaciar el tablero el estilo cambia al azar (nunca el mismo), con una transición de 0,6 s, y queda desbloqueado. Solo Neón lo está al principio.
- **El menú tiene vida** y todo se dibuja con `BlockPainter`, así que cambia con el estilo seleccionado:
  - El nombre es un logo de bloques (`menu_logo.gd`).
  - Por detrás caen despacio 12 bloques tenues (`block_rain.gd` + `rain_field.gd`).
  - "Jugar" crece y decrece suavemente.
  - La casilla del estilo seleccionado tiene un borde que late.
- **La entrada completa solo se ve al abrir la app.** Las letras del logo caen una tras otra con rebote, en menos de 1 s. `main.gd` pone `intro = true` solo en el primer menú; al volver de una partida el menú aparece con un fundido breve. Las animaciones se hacen con `Tween` y solo cambian cómo se ve (transparencia, escala, caída), así que los botones se pueden pulsar desde el primer momento.

### Modo con giro

- En el menú, el interruptor **"Girar piezas"** (debajo de "Jugar") elige el modo de las partidas nuevas. Su posición se recuerda entre sesiones.
- **Modo clásico** (interruptor apagado): las piezas se colocan tal como salen, igual que siempre.
- **Modo con giro** (interruptor encendido): **tocar** una pieza de la bandeja sin arrastrarla la gira 90° en sentido horario, con una animación de 0,12 s (`TrayView.ROTATE_TIME`). Arrastrar la coloca como siempre, sin girarla. Girar no cuenta como jugada: no da puntos ni cambia la racha.
- En los dos modos, tocar una pieza no la levanta: solo se levanta (y pasa a seguir al dedo) cuando el dedo se aleja más de `TrayView.TAP_MAX_DISTANCE` (0,3 celdas del tablero). Si se suelta antes, es un toque y la pieza no sale de su hueco. En el PC, un clic sin mover el ratón.
- En el modo con giro, una pieza solo se ve atenuada si no cabe en ninguna de sus orientaciones, y la partida solo termina si ninguna pieza cabe de ninguna forma. Las dos reglas usan la misma función, `GameState.piece_fits`.
- Girar una pieza es cambiarla por otra del catálogo: la T hacia abajo pasa a ser la T hacia la izquierda, la línea vertical pasa a ser la horizontal… `PieceCatalog` calcula al arrancar qué pieza sale al girar cada una (`rotated_id`), así que el guardado, los colores y el generador de piezas funcionan igual en los dos modos.
- **Cada modo tiene su récord.** El menú muestra el del modo marcado, y el marcador y el fin de partida el de la partida en curso.

### Modo fantasía

- En el menú, el interruptor **"Modo fantasía"** (debajo de "Girar piezas") activa un modo de reto con criaturas, hechizos y runas. Se combina libremente con el giro: hay **4 récords**, uno por combinación (clásico, giro, fantasía y fantasía con giro).
- **Criaturas**: aparecen de golpe en una celda vacía al azar y ocupan su celda (cuentan para completar líneas, y completar su línea las golpea).
  - **Golem**: aguanta 2 golpes (+50 al agrietarlo, +150 al romperlo).
  - **Limo**: cada mancha crece una celda vecina cada 3 jugadas (+20 por celda).
  - **Reloj maldito**: cuenta atrás de 5 (4 desde el nivel 5); si llega a 0, las celdas ocupadas de su fila se vuelven **piedra** (2 golpes, +10 por golpe). Vencerlo da +100 y +20 por turno que le quedaba.
  - **Cofre**: al abrirlo da +50 y un hechizo. Uno de cada 5 es un **mímico** (lleva unos dientecillos en el dibujo): al abrirlo te quita una pieza de la bandeja.
- **Rampa**: el nivel sube cada 15 jugadas y sale una criatura cada 6, 5, 4 y 3 jugadas. Primero solo Golem y Cofre, luego el Limo y desde el nivel 3 el Reloj. Al menos 1 de cada 4 criaturas es un Cofre, y desde el nivel 5 a veces salen dos. Todos los números son constantes en `scripts/logic/fantasy_state.gd`, para ajustar la dificultad.
- **Hechizos**: se guardan en el **hueco mágico** (el 4.º hueco de la bandeja, con sitio para uno) y se usan arrastrándolos al tablero. Mientras se arrastran, el tablero resalta su zona. **Bomba** (3x3), **Rayo** (una fila o columna; tócalo para cambiar la dirección), **Escarcha** (congela las criaturas: no crecen, no cuentan atrás ni aparecen nuevas) y **Purificar** (convierte una criatura en un bloque gris normal). Se consiguen abriendo Cofres y, en 1 de cada 10 tandas, al azar. Si ganas uno con el hueco ocupado, se convierte en +100. Con un hechizo usable no se pierde la partida.
- **Runas**: 1 de cada 6 piezas lleva una. Giran con su pieza y se activan cuando se elimina su celda: **Oro** (puntos de líneas x2), **Cruz** (también la línea perpendicular), **Fuego** (las 4 vecinas) y **Tiempo** (+2 a los Relojes). Pueden provocar **reacciones en cadena**, que se animan por oleadas.
- **La primera vez** que aparece cada criatura, hechizo o runa sale una tarjeta que explica qué hace. Se cierra con un toque.
- **Cómo está hecho**: toda la fantasía vive en una capa aparte (`FantasyState`) que `GameState` solo crea en las partidas de fantasía, así los otros modos no cambian. Las criaturas y la piedra tienen en el tablero el color neutro (`PieceCatalog.Family.NEUTRAL`), así `BoardModel` las ve como celdas ocupadas sin saber de fantasía. Cada jugada se resuelve en un orden fijo con una cola de eliminaciones (cada celda se golpea una sola vez por jugada) y deja una lista de pasos que `EffectsLayer` anima. El azar tiene su propia semilla, que se guarda con la partida.

### Guardado (persistence)

- **SaveService** es el segundo *autoload* (va después de StyleManager en `[autoload]`). Guarda dos archivos JSON en `user://`, la carpeta de datos privada de la app (la única donde se puede escribir en el móvil):
  - `profile.json`: los 4 récords (`bests`, con las claves `classic`, `rotation`, `fantasy` y `fantasy_rotation`), los interruptores "Girar piezas" (`rotation_enabled`) y "Modo fantasía" (`fantasy_enabled`), las tarjetas de fantasía ya vistas (`fantasy_seen`), los estilos desbloqueados y el estilo inicial elegido. Se escribe cada vez que cambia alguno. Los perfiles antiguos, con `best` y `best_rotation` sueltos, se convierten al leerlos (fantasía a 0); los demás campos son opcionales.
  - `current_game.json`: la partida a medias (modo `rotation`, tablero, bandeja con la orientación actual de cada pieza, puntos, racha y estilo). En las partidas de fantasía lleva además un objeto `"fantasy"` con criaturas, piedra, runas, hueco mágico, avance de la rampa y el estado del azar (la semilla va como texto para no perder precisión en JSON). Se escribe tras cada colocación, tras cada giro, al salir al menú y cuando la app pasa a segundo plano o se cierra (`NOTIFICATION_APPLICATION_PAUSED` en Android, `NOTIFICATION_WM_CLOSE_REQUEST` al cerrar la ventana en el PC). Se borra al terminar la partida y al pulsar "Jugar".
- Para no dejar un archivo a medias si la app muere mientras escribe, primero se escribe en `<archivo>.tmp` y luego se renombra.
- El menú muestra **Continuar** solo si hay una partida guardada válida; "Jugar" empieza una nueva y descarta la guardada. "Continuar" reanuda la partida en los modos en que se empezó, aunque los interruptores digan otra cosa. Una partida guardada sin `rotation` se continúa en el modo clásico, y una sin `"fantasy"`, sin fantasía.
- Si un archivo está dañado, la app arranca igualmente: sin `current_game.json` válido no hay "Continuar"; sin `profile.json` válido los 4 récords son 0, los dos interruptores están apagados, no hay tarjetas vistas y solo Neón está desbloqueado. Cada archivo falla por separado.
- **Dónde están los archivos**: en Windows, `%APPDATA%\Godotpp_userdata\RompeBloques\` (también desde el editor: Proyecto > Abrir carpeta de datos del proyecto). En la versión web Godot los guarda en el almacenamiento del navegador (IndexedDB).
- **Empezar de cero**: cierra el juego y borra `profile.json` y `current_game.json` de esa carpeta (o la carpeta entera). Al abrirlo otra vez tendrás récord 0 y solo Neón.
- Los tests nunca tocan esos archivos: `tests/run_tests.gd` apunta SaveService a `user://_tests/` (una carpeta aparte que vacía antes de cada test y borra al terminar).
