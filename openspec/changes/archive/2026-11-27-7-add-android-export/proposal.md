# Proposal

## Why

El juego está pensado para el móvil, pero hasta aquí solo se ha probado en el PC con el ratón. Hace falta instalarlo en un Android real y ajustar lo que solo existe allí: el botón atrás del sistema, el notch, las barras del sistema y el icono.

## What Changes

- Configurar la exportación a Android (plantillas de exportación, JDK, SDK y preset) y generar un APK de depuración instalable.
- Nombre "RompeBloques" e icono propio generado por código.
- Orientación vertical bloqueada y pantalla completa (sin barras del sistema).
- Botón atrás de Android: abre la pausa en partida, la cierra si ya está abierta y sale de la app desde el menú.
- Respetar la zona segura (notch y esquinas redondeadas) para que nada quede tapado.
- Documentar en el README cómo exportar e instalar.

## Capabilities

### New Capabilities
- `android-app`: comportamiento específico de la app instalada en Android (instalación, icono, orientación, botón atrás y zona segura).

### Modified Capabilities

## Impact

- `export_presets.cfg` y ajustes de `project.godot`.
- Script para generar el icono (`tools/make_icon.gd`) y los PNG resultantes en `icons/`.
- Ajustes en la escena raíz (zona segura) y en la navegación (botón atrás).
- Requiere instalar JDK 17 y el Android SDK, y un móvil con depuración USB activada.
- Solo APK de depuración para uso personal. Firmar para Google Play queda fuera de alcance.
- Requiere `6-add-persistence` archivado (salir con el botón atrás debe guardar la partida).
