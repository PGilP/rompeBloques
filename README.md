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
- **F6** ejecuta solo la escena que tengas abierta, útil para probar piezas sueltas. Por ejemplo, `scenes/debug/style_gallery.tscn` es un muestrario con los 5 estilos y las 7 familias de piezas.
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

## Estructura

```
project.godot        Configuración del proyecto (pantalla vertical, escalado, renderizador...)
scenes/              Escenas (.tscn): árboles de nodos que forman cada pantalla
  effects/           Efectos reutilizables (celda eliminada, texto flotante)
  debug/             Escenas solo para desarrollo (style_gallery.tscn: muestrario de estilos)
  main.tscn          Contenedor: al arrancar carga lo guardado, muestra el menú y cambia entre menú y partida
  menu.tscn          Menú principal: logo de bloques, lluvia de bloques de fondo, récord, botones Continuar (solo con partida guardada) y Jugar, y selector de estilo
  game.tscn          Pantalla de juego: marcador (HudArea), tablero (BoardArea), bandeja (TrayArea), pausa y fin de partida
styles/              Un recurso .tres por estilo artístico (colores editables desde el Inspector)
scripts/style/       Estilos: ArtStyle (datos), BlockPainter (dibujo por estilo) y StyleManager (autoload)
  art_style.gd       Recurso con los colores y el tipo de pintor de un estilo
  block_painter.gd   Dibuja fondo, tablero, celdas y bloques según el estilo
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
  style_rotation.gd  Elige el siguiente estilo al azar (sin repetir) y lleva los desbloqueos
scripts/ui/          Scripts de los nodos que dibujan y reciben toques
  main.gd            Contenedor: instancia y cambia entre el menú y la partida
  safe_area.gd      Calcula los márgenes de la zona segura (notch) a partir de la pantalla
  menu_controller.gd Menú principal: récord, Continuar, Jugar, interruptor "Girar piezas", selector de estilo y animaciones (entrada, botón que respira)
  menu_logo.gd       Logo del menú: una letra dentro de cada bloque, en el estilo seleccionado
  block_rain.gd      Fondo animado del menú: dibuja los bloques que caen
  rain_field.gd      Posiciones y movimiento de los bloques que caen (sin dibujar; se prueba con tests)
  style_swatch.gd    Casilla del selector (muestra del estilo o candado; la seleccionada late)
  game_controller.gd Conecta GameState con las vistas, la pausa y el cambio de estilo (va en el nodo raíz de game.tscn)
  hud_view.gd        Marcador: récord, puntuación y racha
  board_view.gd      Dibuja la cuadrícula y las celdas ocupadas
  tray_view.gd       Bandeja de 3 piezas, arrastrar/soltar y tocar para girar (modo con giro)
  piece_view.gd      Dibuja una pieza
  effects_layer.gd   Lanza las animaciones al colocar (celdas que desaparecen, textos)
  cleared_cell.gd    Celda que se encoge y suelta partículas al eliminarse
  floating_text.gd   Texto que sube y se desvanece (puntos, combo, tablero limpio)
  style_background.gd Fondo de pantalla que se pinta con el estilo actual
  styled_label.gd, styled_panel.gd, styled_button.gd, styled_switch.gd  Textos, paneles, botones e interruptores que toman sus colores del estilo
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
      - `HudArea`: zona del marcador, 160 px de alto.
      - `BoardArea` (AspectRatioContainer): se queda con el espacio sobrante y obliga a su hijo a ser cuadrado.
        - `BoardView`: dibuja la cuadrícula (`scripts/ui/board_view.gd`).
      - `TrayArea`: zona de la bandeja de piezas, 260 px de alto.
  - `TransitionLayer`: capa donde se desvanece la foto al cambiar de estilo.
  - `EffectsLayer`: animaciones y textos flotantes.
  - `GameOverLayer` y `PauseLayer`: pantallas de fin de partida y de pausa (la de pausa funciona aunque el juego esté parado).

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

### Guardado (persistence)

- **SaveService** es el segundo *autoload* (va después de StyleManager en `[autoload]`). Guarda dos archivos JSON en `user://`, la carpeta de datos privada de la app (la única donde se puede escribir en el móvil):
  - `profile.json`: récord del modo clásico (`best`), récord del modo con giro (`best_rotation`), posición del interruptor "Girar piezas" (`rotation_enabled`), estilos desbloqueados y estilo inicial elegido. Se escribe cada vez que cambia alguno. `best_rotation` y `rotation_enabled` son opcionales: un perfil guardado antes del modo con giro se lee con su récord como el del clásico, 0 en el modo con giro y el interruptor apagado.
  - `current_game.json`: la partida a medias (modo `rotation`, tablero, bandeja con la orientación actual de cada pieza, puntos, racha y estilo). Se escribe tras cada colocación, tras cada giro, al salir al menú y cuando la app pasa a segundo plano o se cierra (`NOTIFICATION_APPLICATION_PAUSED` en Android, `NOTIFICATION_WM_CLOSE_REQUEST` al cerrar la ventana en el PC). Se borra al terminar la partida y al pulsar "Jugar".
- Para no dejar un archivo a medias si la app muere mientras escribe, primero se escribe en `<archivo>.tmp` y luego se renombra.
- El menú muestra **Continuar** solo si hay una partida guardada válida; "Jugar" empieza una nueva y descarta la guardada. "Continuar" reanuda la partida en el modo en que se empezó, aunque el interruptor esté en el otro. Una partida guardada sin `rotation` (anterior al modo con giro) se continúa en el modo clásico.
- Si un archivo está dañado, la app arranca igualmente: sin `current_game.json` válido no hay "Continuar"; sin `profile.json` válido los dos récords son 0, el interruptor de giro está apagado y solo Neón está desbloqueado. Cada archivo falla por separado.
- **Dónde están los archivos**: en Windows, `%APPDATA%\Godotpp_userdata\RompeBloques\` (también desde el editor: Proyecto > Abrir carpeta de datos del proyecto). En la versión web Godot los guarda en el almacenamiento del navegador (IndexedDB).
- **Empezar de cero**: cierra el juego y borra `profile.json` y `current_game.json` de esa carpeta (o la carpeta entera). Al abrirlo otra vez tendrás récord 0 y solo Neón.
- Los tests nunca tocan esos archivos: `tests/run_tests.gd` apunta SaveService a `user://_tests/` (una carpeta aparte que vacía antes de cada test y borra al terminar).
