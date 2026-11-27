# Design

## Context

- **`scenes/menu.tscn`:**
  - Un `StyleBackground` a pantalla completa.
  - Un `CenterContainer` > `VBoxContainer` (`Box`) con, de arriba abajo: `Title` (Label), `BestLabel`, `ContinueButton`, `PlayButton` (`StyledButton`), `StyleCaption` y `StyleGrid` (casillas `StyleSwatch`).
- **`scripts/ui/main.gd`:** crea un menú nuevo en cada `show_menu()` y libera la pantalla anterior en `_switch_to()`. Por tanto, el menú no existe mientras se juega.
- **`BlockPainter.draw_family_block(canvas, rect, familia, estilo, alpha)`:** ya dibuja un bloque de cualquier familia en los 5 estilos, con transparencia.
- **`StyleManager.style_changed`:** avisa cuando cambia el estilo visible.
- **Sin assets externos:** la única fuente es `ThemeDB.fallback_font`, la que ya usan las casillas.

## Goals / Non-Goals

**Goals:**
- Que todo lo nuevo se dibuje con `BlockPainter` y se vea bien en los 5 estilos.
- Animaciones solo visuales: no cambian la disposición de los nodos ni bloquean toques.
- Poder comprobar con tests headless:
  - qué animación toca;
  - su duración;
  - que no bloquean;
  - que el fondo recicla los bloques.

**Non-Goals:**
- Cambiar la navegación, el guardado o la lógica del selector.
- Fuentes, sonidos o imágenes externas.
- Animar otras pantallas (partida, pausa, fin de partida).

## Decisions

### Logo: `MenuLogo` dibuja los bloques y las letras
Nuevo `scripts/ui/menu_logo.gd` (`class_name MenuLogo`, un `Control`), que sustituye al Label `Title` en `Box`:
- Dibuja dos filas: "ROMPE" (5 bloques) y "BLOQUES" (7), centradas. Cada bloque es de una familia distinta, en un orden fijo, y lleva su letra encima.
- El tamaño del bloque se calcula a partir del ancho disponible (unos 80 px en 720 px de ancho).
- Expone `text` ("RompeBloques"), para que los tests comprueben el nombre.

Legibilidad de las letras:
- Se usa `ThemeDB.fallback_font` con `draw_string_outline` + `draw_string`.
- El relleno de la letra es claro u oscuro según la luminancia del relleno del bloque, como ya hace `StyledButton` con el botón.
- El contorno es del tono contrario a la letra (negro translúcido bajo letras blancas y blanco translúcido bajo letras oscuras). Al probarlo se vio que `style.outline_color` no contrasta con todas las letras: en Neón y Pixel es negro.
- Como en Neón el relleno del bloque es oscuro y el color de la familia está en el borde, se añade `BlockPainter.block_fill_color(color, style)`, que devuelve el color que domina el bloque en cada pintor.

Cada letra tiene un desplazamiento vertical y una escala propios, que anima la entrada. Se repinta con `StyleManager.style_changed`.

Alternativa: un Label con una fuente decorativa. Va contra "sin assets externos" y no usaría los estilos.

### Lluvia de bloques: `BlockRain` + `RainField`
- **`scripts/ui/rain_field.gd`** (`class_name RainField`, `RefCounted`): estado puro de la lluvia, testeable sin escenas.
  - Mantiene 12 bloques con posición, tamaño (40–90 px), velocidad (30–80 px/s), familia y una rotación lenta.
  - `step(delta, area)` los mueve. El que sale por abajo vuelve a entrar por arriba, con una posición horizontal nueva.
  - Usa un `RandomNumberGenerator` con semilla configurable, para tests deterministas.
- **`scripts/ui/block_rain.gd`** (`class_name BlockRain`, `Control` a pantalla completa, entre `Background` y `Center`):
  - En `_process` llama a `step` y `queue_redraw()`.
  - En `_draw` pinta cada bloque con `draw_family_block(..., alpha)`. El alpha base es 0,18 y se puede ajustar por estilo si las pruebas visuales lo piden.
  - `mouse_filter = IGNORE`, para no interceptar toques.

La animación se detiene fuera del menú sin código extra: `main.gd` libera el menú al empezar una partida. Además, `BlockRain` desactiva su `_process` si deja de ser visible.

Alternativa: `GPUParticles2D` / `CPUParticles2D`. No dibujan con los pintores de `BlockPainter` sin crear texturas, y serían más difíciles de probar.

### Entrada solo al abrir la app
- **`MenuController`** gana `var intro: bool = false`, que `main.gd` fija antes de añadir el menú al árbol, igual que `best`. `main.gd` lleva un `_intro_played: bool`: el primer `show_menu()` pasa `intro = true` y los siguientes `false`.
- **Con `intro`:**
  - Un `Tween` hace caer cada letra desde arriba con `TRANS_BACK` / `EASE_OUT` (rebote), 0,35 s, y 0,05 s de retraso entre letras: 11 × 0,05 + 0,35 = 0,9 s.
  - En paralelo, el resto de `Box` pasa de `modulate.a = 0` a 1 en 0,3 s.
  - La duración total es una constante (`INTRO_DURATION`) que los tests comprueban que sea menor que 1 s.
- **Sin `intro`:** todo el menú hace un fundido de 0,2 s.

Los tweens solo tocan `modulate` y propiedades de dibujo del logo, nunca `disabled` ni `mouse_filter`. Un botón con `modulate.a = 0` sigue recibiendo toques, así que pulsar "Jugar" durante la entrada funciona (spec "Pulsar durante la entrada").

### Botón Jugar que respira
Un `Tween` en bucle (`set_loops()`) lleva la `scale` de `PlayButton` de 1,00 a 1,04 y vuelta, en 1,2 s por ciclo, con `pivot_offset` en el centro del botón. En Godot, la `scale` de un Control no afecta a la colocación que hace su contenedor, así que el resto del menú no se mueve (spec "Botón Jugar y selección destacados"). El pivot se recalcula con la señal `resized`.

### Brillo de la selección en `StyleSwatch`
Solo la casilla seleccionada procesa (`set_process(is_selected())`, que se actualiza al cambiar la selección). En `_process` hace avanzar un tiempo y repinta su muestra. El borde de selección (hoy un `draw_rect` de 6 px con `accent_color`) pasa a usar un alpha y un grosor que oscilan con un seno, con un periodo de 1 s. Las casillas no seleccionadas no gastan nada.

### Tests y verificación visual
- **Tests headless en `tests/test_main_menu.gd`:**
  - El logo existe y su `text` es "RompeBloques".
  - `intro` es `true` en el primer menú y `false` al volver de una partida.
  - `INTRO_DURATION` es menor que 1 s.
  - Pulsar "Jugar" en el primer frame emite `play_pressed`.
  - La posición de los nodos de `Box` no cambia con la escala del botón.
  - El brillo solo está activo en la casilla seleccionada.
- **Test nuevo `tests/test_rain_field.gd`:** el número de bloques es constante, todos se mueven hacia abajo, el que sale por abajo reaparece arriba y es determinista con semilla fija.
- **Prueba visual:** capturas sin modo headless del menú en los 5 estilos, a mitad de la entrada y en reposo.

## Risks / Trade-offs

- **[Riesgo] En los estilos claros (Pastel, Gominolas), los bloques del fondo restan legibilidad.** → Alpha base baja (0,18) y comprobación con capturas en los 5 estilos. Si hace falta, se ajusta por estilo con un multiplicador en `BlockRain`.
- **[Riesgo] Letras del logo poco legibles sobre algunas familias o en Neón.** → Color de letra por luminancia del relleno real (`block_fill_color`) y contorno con `outline_color`. Se revisa en las capturas.
- **[Riesgo] Animar todo el rato gasta batería.** → Solo 12 bloques, sin sombras costosas. La animación solo corre con el menú en pantalla y el menú se libera al jugar.
- **[Trade-off] El logo deja de ser un Label.** → `test_main_menu.gd` se actualiza para comprobar `MenuLogo.text`. El nombre sigue siendo comprobable.
- **[Riesgo] En pantallas estrechas, "BLOQUES" (7 bloques) no cabe.** → El tamaño del bloque se calcula a partir del ancho disponible, con un máximo de 80 px.
