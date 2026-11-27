# Tasks

## 1. Vibración en la partida

- [x] 1.1 Crear `scripts/ui/haptics.gd` (`class_name Haptics`) con `DURATION_MS = 40`, `vibrate_fn` (por defecto `Input.vibrate_handheld(DURATION_MS)`) y `on_lines_cleared(rows, cols)`, comentado en español. Verificar con `tests/test_haptics.gd`, sustituyendo `vibrate_fn` por un contador, que cada llamada pide exactamente una vibración y que `DURATION_MS` es como máximo 100
- [x] 1.2 En `game_controller.gd`, crear un `Haptics` y conectar `state.lines_cleared` a `on_lines_cleared`. Verificar con tests headless sobre `game.tscn` con el contador inyectado: una fila, dos filas y una columna a la vez, y tablero limpio dan 1 vibración; colocar sin líneas da 0; soltar en posición inválida da 0
- [x] 1.3 Comprobar con F5 en el PC que al eliminar líneas no aparece ningún error en el panel **Salida** (abajo en el editor) y que la animación y los textos se ven igual que antes. Ejecutar los tests headless y verificar que pasan todos

## 2. Android

- [x] 2.1 Activar el permiso de vibración: en el editor, **Proyecto > Exportar...**, elegir el preset **Android**, abrir la sección **Permisos** (Permissions) y marcar **Vibrate**. Cerrar la ventana y comprobar que `export_presets.cfg` contiene `permissions/vibrate=true`. Añadir a `tests/test_android_app.gd` un test que lo compruebe
- [x] 2.2 Añadir a `README.md` una línea sobre la vibración al eliminar líneas y el permiso Vibrate del preset de Android. Comprobar leyendo la sección de Android
- [x] 2.3 Exportar la APK, instalarla en el móvil y comprobar con el móvil en la mano: vibra una vez al eliminar una línea, una sola vez al eliminar varias a la vez y no vibra al colocar sin líneas ni al soltar fuera del tablero. Si 40 ms se nota poco, subir `DURATION_MS` sin pasar de 100 y volver a probar

## 3. Vibración en Android sin depender de la "vibración al tocar"

- [x] 3.1 En `haptics.gd`, hacer que en Android `_vibrate_device` use el servicio `Vibrator` de Android con `JavaClassWrapper` y el singleton `AndroidRuntime`, sin categoría `TOUCH`, y recurra a `Input.vibrate_handheld` si falla o en otras plataformas. Comentarlo en español para un principiante. Verificar con tests headless que en el PC se usa el respaldo sin errores, que los tests de 1.1 y 1.2 siguen pasando y que la exportación Android no da errores
- [x] 3.2 Instalar la APK y, después de que el jugador elimine alguna línea en el móvil, comprobar con `adb shell dumpsys vibrator_manager` (solo lectura) que las vibraciones de `com.rompebloques.game` ya no aparecen como `ignored_for_settings` ni con `usage: TOUCH`, y que el jugador nota la vibración con la "vibración al tocar" desactivada

## Workflow follow-up

- Volver a exportar la versión web para que incluya la vibración.
- Archivar este change cuando vibre bien en el móvil.
