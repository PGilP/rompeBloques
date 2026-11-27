# Design

## Context

Proyecto vacío. Ver proposal.md (Why). El autor es principiante, así que la configuración debe ser mínima y explicada.

## Goals / Non-Goals

**Goals:**
- Un proyecto que se abre en el editor y se ejecuta con F5 mostrando la cuadrícula vacía.
- Una estructura de carpetas y un sistema de tests que sirvan a todos los changes siguientes.

**Non-Goals:**
- Lógica de juego, piezas o puntuación.
- Exportación a Android (change `7-add-android-export`).

## Decisions

### Renderizador "Compatibility"
Usa OpenGL ES 3 / WebGL 2 y funciona en casi cualquier Android, también en gama baja. El juego es 2D sencillo y no necesita las funciones de "Mobile" o "Forward+".
Alternativa: "Mobile" (Vulkan): más funciones, pero menos compatible y sin ventaja para este juego.

### Resolución base 720x1280 con stretch `canvas_items` y aspecto `expand`
Se diseña en 720x1280 y Godot escala al tamaño real. Con `expand`, en pantallas más alargadas aparece espacio extra en lugar de bandas negras; el layout con contenedores (`VBoxContainer`) lo reparte entre las zonas.
Orientación `portrait` en Project Settings > Display > Window > Handheld.
Alternativa: aspecto `keep`: más sencillo, pero deja bandas negras en móviles 20:9.

### Layout con nodos Control
Escena `main.tscn`: un `Control` a pantalla completa → `MarginContainer` → `VBoxContainer` con `HudArea` (arriba), `BoardArea` (centro, con `AspectRatioContainer` 1:1 para que sea cuadrada) y `TrayArea` (abajo).
La cuadrícula vacía se dibuja por código con `_draw()` en `scripts/ui/board_view.gd`. Así no hacen falta imágenes, y los estilos visuales de un change posterior podrán cambiar cómo se dibuja.

### Emulación de toque
Activar `input_devices/pointing/emulate_touch_from_mouse`. Todo el juego escuchará eventos táctiles (`InputEventScreenTouch` / `InputEventScreenDrag`) y en el PC funcionará igual con el ratón.

### Tests headless sin plugins
`tests/run_tests.gd` extiende `SceneTree`, busca los archivos `tests/test_*.gd`, ejecuta sus métodos `test_*` y devuelve código de salida 1 si algo falla. Se lanza con:
`godot --headless --script res://tests/run_tests.gd` (en Windows, con el ejecutable `*_console.exe` para ver la salida).
Alternativa: el plugin GUT es más completo, pero añade una dependencia y conceptos extra para un principiante.

## Risks / Trade-offs

- [El autor no sabe dónde está cada opción del editor] → Las tareas indican la ruta exacta del menú y el README resume los pasos.
- [Ejecutable de Godot sin añadir al PATH] → El README explica cómo lanzar los tests con la ruta completa del `*_console.exe`.
