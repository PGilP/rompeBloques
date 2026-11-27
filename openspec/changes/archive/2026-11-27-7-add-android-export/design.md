# Design

## Context

El proyecto usa el renderizador Compatibility, orientación `portrait` y un `MarginContainer` raíz (`1-bootstrap-godot-project`). La navegación menú, partida y pausa existe desde `5-add-art-styles` y el guardado al salir desde `6-add-persistence`. En el equipo no hay herramientas de Android instaladas.

## Goals / Non-Goals

**Goals:**
- Un APK de depuración que el autor pueda instalar en su móvil con un clic desde el editor.
- Que el juego se comporte como una app Android nativa (atrás, pantalla completa, notch).

**Non-Goals:**
- Publicación en Google Play: firma de release, AAB y ficha de tienda.
- iOS.

## Decisions

### Cadena de herramientas
1. Plantillas de exportación de Godot: Editor > Manage Export Templates > Download (misma versión que el editor).
2. JDK 17 (OpenJDK, por ejemplo Eclipse Temurin).
3. Android SDK con las herramientas de línea de comandos, o Android Studio si se prefiere un instalador guiado.
4. Rutas en Editor > Editor Settings > Export > Android (Java SDK Path y Android SDK Path).
5. Preset Android en Project > Export. Godot genera automáticamente el keystore de depuración.

Instalación en el móvil con "Remote Deploy" (icono de Android en la barra del editor), con la depuración USB activada en el móvil.

Alternativa: compilar con Gradle ("Use Gradle Build"). Solo hace falta para plugins nativos, que este proyecto no usa.

### Icono generado por código
`tools/make_icon.gd` es un `@tool` / `EditorScript` que dibuja unos bloques con el pintor de Neón sobre una `Image` y guarda `icons/icon_192.png`, `icons/adaptive_fg_432.png` y `icons/adaptive_bg_432.png`. Se ejecuta desde el editor de scripts (File > Run). Así se cumple la regla de no usar assets externos y el icono coincide con el juego.

### Pantalla completa
Activar `Screen > Immersive Mode` en el preset de Android. La orientación ya está en `portrait` en `project.godot` y el preset la respeta.

### Botón atrás
Desactivar `application/config/quit_on_go_back` para que Godot no cierre la app automáticamente. `main.gd` atiende `NOTIFICATION_WM_GO_BACK_REQUEST` y lo envía a la pantalla activa con un método `handle_back() -> bool`. Si la pantalla no lo gestiona (el menú), se llama a `get_tree().quit()`. Antes de salir se ejecuta el guardado normal de `SaveService` (que ya escucha el cierre).

### Zona segura
En `main.gd`, al arrancar y al cambiar el tamaño de la ventana, se lee `DisplayServer.get_display_safe_area()`, se convierte de píxeles de pantalla a coordenadas del viewport y se aplica como márgenes del `MarginContainer` raíz. El fondo sigue ocupando toda la pantalla (va fuera del contenedor).

## Risks / Trade-offs

- [Instalar JDK y SDK es lo más propenso a errores para un principiante] → Tareas paso a paso con una comprobación tras cada herramienta (`java -version`, `sdkmanager --list`).
- [El móvil no aparece en Remote Deploy] → El README incluye la lista de comprobación: depuración USB activa, autorizar el PC en el móvil y `adb devices`.
- [Algún fabricante devuelve una zona segura incorrecta] → Margen mínimo fijo de 16 px en la parte superior como respaldo.
