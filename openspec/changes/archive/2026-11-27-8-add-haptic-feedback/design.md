# Design

## Context

`GameState` (`scripts/logic/game_state.gd`) ya avisa con señales de lo que pasa en la partida. La señal `lines_cleared(rows, cols)` se emite una sola vez por colocación y solo cuando se elimina al menos una fila o columna. Es justo el momento que pide la spec (ver `specs/placement-feedback/spec.md`). `game_controller.gd` conecta esas señales con las vistas: tablero, bandeja, marcador y efectos.

El preset de Android está en `export_presets.cfg` y ahora no declara ningún permiso.

## Goals / Non-Goals

**Goals:**
- Vibrar en el momento exacto de la eliminación, sin tocar la lógica del juego.
- Poder comprobar con tests headless cuándo se pide vibrar, sin un móvil.

**Non-Goals:**
- Interruptor de vibración ni ajustes de intensidad (ver proposal).
- Vibración en otros momentos: colocar sin líneas, fin de partida, botones.
- Patrones de vibración distintos por estilo o por combo.

## Decisions

### Engancharse a `lines_cleared` y no a `placed`
`placed` se emite en todas las colocaciones y habría que mirar si hubo líneas. `lines_cleared` ya cumple las dos reglas de la spec: solo se emite si hay líneas y solo una vez por colocación, por muchas líneas que se eliminen. Así la regla "una vibración por colocación" sale de la propia señal.

Alternativa: vibrar desde `effects_layer.play_placement`. Mezclaría la vibración con el dibujo de efectos, y la capa de efectos ya hace bastante.

### Un script pequeño `Haptics` en `scripts/ui/`
`scripts/ui/haptics.gd` (`class_name Haptics`, `RefCounted`) tendrá:
- `DURATION_MS`: 80 ms (empezó en 40, pero en el móvil se notaba poco). Se nota, pero no molesta, y queda por debajo del máximo de 0,1 s de la spec.
- `on_lines_cleared(rows, cols)`: pide una vibración.
- `vibrate_fn: Callable`: la función que vibra de verdad. Por defecto llama a `Input.vibrate_handheld(DURATION_MS)`. Los tests la sustituyen por una que solo cuenta las llamadas.

`game_controller.gd` crea un `Haptics` y conecta `state.lines_cleared` a `on_lines_cleared`.

Va en `scripts/ui/` y no en `scripts/logic/` porque habla con el dispositivo (`Input`): es presentación, igual que los efectos.

Alternativa: un autoload. No hace falta, porque solo la partida vibra y no hay estado que compartir entre pantallas.

### En Android, el vibrador del sistema directamente; en el resto, `Input.vibrate_handheld`
La primera versión usaba `Input.vibrate_handheld` en todas las plataformas. Al probarla en el móvil (HONOR, Android 16), el sistema recibía las peticiones pero las ignoraba (`ignored_for_settings` en `dumpsys vibrator_manager`). Motivo: Godot pide la vibración con la categoría `TOUCH` ("respuesta táctil"), que Android anula cuando el usuario tiene desactivada la "vibración al tocar". Así se incumplía la spec en un móvil que sí puede vibrar. El usuario decidió que el juego vibre aunque ese ajuste esté desactivado.

Por eso, en Android `Haptics` habla directamente con el servicio `Vibrator` de Android desde GDScript con `JavaClassWrapper`:
- Obtiene el contexto de la app con el singleton `AndroidRuntime`.
- Obtiene el servicio `vibrator` y crea el efecto con `VibrationEffect.createOneShot(DURATION_MS, DEFAULT_AMPLITUDE)`.
- Lo lanza con la categoría **`MEDIA`** explícita (`VibrationAttributes.createForUsage(USAGE_MEDIA)`, Android 13+). No basta con lanzarlo sin categoría: se probó y Android 13+ convierte en `TOUCH` las vibraciones cortas sin categoría, así que seguían anuladas. Con `MEDIA`, el registro del sistema las muestra como `finished`. En Android 12 o anterior no existe `VibrationAttributes` y se vibra sin categoría.
- Si algo falla (singleton ausente, método no encontrado), recurre a `Input.vibrate_handheld`, sin errores visibles.

En el resto de plataformas se sigue usando `Input.vibrate_handheld`:
- **Web:** usa `navigator.vibrate` si el navegador lo admite.
- **Escritorio:** no hace nada, sin errores.

Los objetos Java (contexto, servicio) se obtienen una sola vez y se reutilizan.

Alternativas descartadas:
- **Un plugin Android propio:** el proyecto no usa plugins.
- **Seguir con `Input.vibrate_handheld` y pedir al jugador que active la "vibración al tocar":** era la opción recomendada, pero el usuario prefirió que el juego vibre siempre.

### Permiso `VIBRATE` en el preset de Android
Android exige declarar el permiso de vibración en el manifiesto. Sin él, la app no vibra. En Godot se activa en **Proyecto > Exportar > Android > Permisos > Vibrate**, y queda en `export_presets.cfg` como `permissions/vibrate=true`. Es un permiso "normal": Android lo concede al instalar, sin preguntar al jugador.

## Risks / Trade-offs

- **[Riesgo] Al reexportar se olvida el permiso y el móvil deja de vibrar sin ningún error.** → Un test headless comprueba que `export_presets.cfg` contiene `permissions/vibrate=true`, como ya hace `test_android_app.gd` con otros ajustes.
- **[Trade-off] El juego vibra aunque el jugador haya desactivado la "vibración al tocar" del sistema.** → Decisión explícita del usuario. Otros modos del sistema (silencio total, "sin vibración", ahorro de batería) pueden seguir anulándola, y eso no se intenta saltar.
- **[Riesgo] La llamada con `JavaClassWrapper` no se puede probar en los tests headless (solo existe en Android) y puede romperse con una versión nueva de Godot o de Android.** → El camino de respaldo a `Input.vibrate_handheld` evita errores. La comprobación en el móvil usa `adb shell dumpsys vibrator_manager`, solo lectura, para ver que las vibraciones de `com.rompebloques.game` ya no salen como `ignored_for_settings`.
- **[Trade-off] Sin interruptor, quien no quiera vibración no puede quitarla dentro del juego.** → Decisión del usuario para este change. Si hace falta, el interruptor irá en otro change (perfil y menú).
- **[Riesgo] 40 ms puede notarse poco en algunos móviles.** → Es una constante: se ajusta al probar en el móvil (tarea de comprobación), siempre por debajo de 100 ms.
