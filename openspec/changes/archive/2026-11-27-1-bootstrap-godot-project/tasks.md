# Tasks

## 1. Instalación y proyecto

- [x] 1.1 Descargar Godot 4.x estable (edición estándar, no .NET) de godotengine.org, descomprimirlo en `C:\Godot` y comprobar que el editor abre
- [x] 1.2 Crear el proyecto "RompeBloques" en esta carpeta con el renderizador "Compatibility" y comprobar que aparece `project.godot`
- [x] 1.3 Crear las carpetas `scenes/`, `scripts/logic/`, `scripts/ui/` y `tests/` y comprobar que se ven en el panel "Sistema de archivos" del editor

## 2. Configuración de pantalla

- [x] 2.1 En Project > Project Settings > Display > Window: tamaño 720x1280, stretch mode `canvas_items`, aspect `expand`, orientación `portrait`. Comprobar con F5 que la ventana sale en vertical
- [x] 2.2 Activar Input Devices > Pointing > Emulate Touch From Mouse y comprobar que la opción queda guardada en `project.godot`

## 3. Pantalla de juego

- [x] 3.1 Crear `scenes/main.tscn` con las zonas `HudArea`, `BoardArea` (cuadrada) y `TrayArea`, marcarla como escena principal y comprobar con F5 que aparecen las tres zonas en orden
- [x] 3.2 Crear `scripts/ui/board_view.gd`, que dibuja con `_draw()` la cuadrícula de 8x8 celdas vacías, y comprobar con F5 que se ve una cuadrícula cuadrada
- [x] 3.3 Redimensionar la ventana en ejecución a proporciones 9:16 y 9:20 y comprobar que la cuadrícula sigue cuadrada y las tres zonas caben en pantalla

## 4. Tests y documentación

- [x] 4.1 Crear `tests/run_tests.gd` (ejecutor headless) y `tests/test_smoke.gd` con un test trivial; comprobar que `godot --headless --script res://tests/run_tests.gd` lo ejecuta y termina con código 0
- [x] 4.2 Añadir a `tests/test_smoke.gd` un test que falle a propósito, comprobar que el ejecutor devuelve código 1 y después quitarlo
- [x] 4.3 Escribir `README.md` con cómo abrir el proyecto, ejecutarlo (F5) y lanzar los tests; comprobar que los comandos funcionan tal como están escritos

## Workflow follow-up

- Archivar este change antes de aplicar `2-add-core-gameplay`.
