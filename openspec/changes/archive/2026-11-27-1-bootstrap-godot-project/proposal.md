# Proposal

## Why

La carpeta del proyecto está vacía y el autor nunca ha usado Godot. Antes de programar reglas de juego hace falta un proyecto Godot que se abra, se ejecute en vertical y tenga la estructura de pantalla y de carpetas en la que encajarán los siguientes changes.

## What Changes

- Crear el proyecto Godot 4 (GDScript) "RompeBloques" con renderizador compatible con móviles.
- Configurar la ventana en vertical con una resolución base y escalado a cualquier tamaño de pantalla.
- Crear la escena principal con tres zonas: marcador (arriba), cuadrícula 8x8 vacía (centro) y bandeja de piezas (abajo, vacía por ahora).
- Activar la emulación de toque con el ratón para poder probar en el PC.
- Crear la estructura de carpetas (`scenes/`, `scripts/logic/`, `scripts/ui/`, `tests/`) y un ejecutor de tests headless con un test de ejemplo.
- Añadir un README con los pasos para abrir y ejecutar el proyecto.

## Capabilities

### New Capabilities
- `app-shell`: arranque de la aplicación, orientación vertical, adaptación a distintos tamaños de pantalla y distribución de las zonas de la pantalla de juego.

### Modified Capabilities

## Impact

- Archivos nuevos: `project.godot`, `scenes/main.tscn`, scripts de UI, `tests/run_tests.gd`, `README.md`.
- Requiere instalar Godot 4.x estable (edición estándar) en el equipo.
- Todos los demás changes dependen de este.
